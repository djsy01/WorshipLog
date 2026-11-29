#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
cd "$root"
temp=$(mktemp -d)
pg="worshiplog-parity-pg-$$"
redis="worshiplog-parity-redis-$$"
nest_pid=
rust_pid=
cleanup() {
  if [[ -n $nest_pid ]]; then kill "$nest_pid" 2>/dev/null || true; fi
  if [[ -n $rust_pid ]]; then kill "$rust_pid" 2>/dev/null || true; fi
  docker stop "$pg" "$redis" >/dev/null 2>&1 || true
  rm -rf -- "$temp"
}
trap cleanup EXIT
trap 'exit 130' INT TERM

(cd server && npm ci && DATABASE_URL=postgresql://fixture:fixture@127.0.0.1:1/fixture npx prisma generate && npm run build)
(cd server-rs && cargo build --release)
docker run --rm -d --name "$pg" -e POSTGRES_PASSWORD=local_parity -p 127.0.0.1::5432 postgres:16 >/dev/null
docker run --rm -d --name "$redis" -p 127.0.0.1::6379 redis:7 >/dev/null
export PARITY_FIXTURE_MARKER
PARITY_FIXTURE_MARKER=$(node -e 'console.log("worshiplog-fixture-"+require("node:crypto").randomUUID())')
bash server-rs/parity/seed.sh "$pg" "$redis"
pg_port=$(docker port "$pg" 5432 | cut -d : -f 2)
redis_port=$(docker port "$redis" 6379 | cut -d : -f 2)

export JWT_ACCESS_SECRET=parity-access-secret-of-at-least-thirty-two-bytes
export JWT_REFRESH_SECRET=parity-refresh-secret-of-at-least-thirty-two-bytes
export JWT_ACCESS_EXPIRES_IN=15m JWT_REFRESH_EXPIRES_IN=30d
export HOST=127.0.0.1 NODE_ENV=test TZ=UTC RESEND_API_KEY=re_dummy
export FIREBASE_PROJECT_ID=fake FIREBASE_CLIENT_EMAIL=fake@example.test FIREBASE_PRIVATE_KEY=dummy
export CLIENT_URL=http://localhost:3001 SPOTIFY_CLIENT_ID=dummy SPOTIFY_CLIENT_SECRET=dummy
base_a=${PARITY_PORT_A:-3000}
base_b=${PARITY_PORT_B:-3100}
start() {
  local db=$1 index=$2 port=$3
  shift 3
  if [[ $db == nest ]]; then cd "$root/server"; else cd "$root/server-rs"; fi
  exec env DATABASE_URL="postgresql://postgres:local_parity@127.0.0.1:$pg_port/$db" \
    REDIS_URL="redis://127.0.0.1:$redis_port/$index" PORT="$port" \
    UPLOAD_DIR="$temp/$db" PUBLIC_UPLOAD_URL="http://127.0.0.1:$port/uploads" "$@"
}
start nest 0 "$base_a" node "$root/server/dist/main" >"$temp/nest.log" 2>&1 & nest_pid=$!
start rust 1 "$base_b" "$root/server-rs/target/release/worshiplog-server" >"$temp/rust.log" 2>&1 & rust_pid=$!
BASE_A="http://127.0.0.1:$base_a/api" BASE_B="http://127.0.0.1:$base_b/api" \
  bash server-rs/parity/observe.sh "$nest_pid" "$rust_pid" "$temp"
