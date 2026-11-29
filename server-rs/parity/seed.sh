#!/usr/bin/env bash
set -euo pipefail
pg=$1
redis=$2

for _ in {1..60}; do
  if docker exec "$pg" pg_isready -h 127.0.0.1 -U postgres -q; then break; fi
  sleep 1
done
docker exec "$pg" pg_isready -h 127.0.0.1 -U postgres -q
hash=$(node -e 'console.log(require("./server/node_modules/bcrypt").hashSync("Parity!2026",10))')
for db in nest rust; do
  docker exec -e PGPASSWORD=local_parity "$pg" createdb -h 127.0.0.1 -U postgres "$db"
  docker exec -i -e PGPASSWORD=local_parity "$pg" psql -h 127.0.0.1 -U postgres -d "$db" \
    -v ON_ERROR_STOP=1 -v "hash=$hash" -v "marker=$PARITY_FIXTURE_MARKER" -1 >/dev/null \
    < <(cat server/prisma/bootstrap.sql server-rs/parity/fixtures.sql)
done
verification=$(printf '%064d' 0 | tr 0 1)
for db in 0 1; do
  docker exec "$redis" redis-cli -n "$db" set "email_verify:$verification" 36f3a5d5-9d94-4708-b7c3-b115150a49fa >/dev/null
done
