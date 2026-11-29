#!/usr/bin/env bash
set -euo pipefail
nest=$1
rust=$2
temp=$3

for _ in {1..20}; do
  if grep -q "^서버가 " "$temp/nest.log" && grep -q "^서버가 " "$temp/rust.log"; then break; fi
  if ! kill -0 "$nest" "$rust" 2>/dev/null; then break; fi
  sleep 1
done
if ! grep -q "^서버가 " "$temp/nest.log" || ! grep -q "^서버가 " "$temp/rust.log"; then
  cat "$temp/nest.log" "$temp/rust.log" >&2
  exit 1
fi
if ! curl -fsS --retry 15 --retry-connrefused --retry-delay 1 "$BASE_A/health" >/dev/null ||
   ! curl -fsS --retry 15 --retry-connrefused --retry-delay 1 "$BASE_B/health" >/dev/null; then
  cat "$temp/nest.log" "$temp/rust.log" >&2
  exit 1
fi
kill -0 "$nest" "$rust"
sizing() {
  while kill -0 "$nest" "$rust" 2>/dev/null; do
    ps -o rss= -p "$nest" >> "$temp/nest.rss"
    ps -o rss= -p "$rust" >> "$temp/rust.rss"
    sleep 0.1
  done
}
sizing &
sampler=$!
trap 'kill "$sampler" 2>/dev/null || true' EXIT
status=0
node server-rs/parity/run.mjs --local-fixtures || status=$?
for name in nest rust; do
  peak=$(sort -nr "$temp/$name.rss" | head -1)
  printf '%s peak RSS: %s KiB\n' "$name" "$peak"
done
if (( status != 0 )); then cat "$temp/nest.log" "$temp/rust.log" >&2; fi
exit "$status"
