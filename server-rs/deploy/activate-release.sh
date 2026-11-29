#!/usr/bin/env bash
set -euo pipefail

sha=$1
run=$2
[[ $sha =~ ^[0-9a-f]{40}$ && $run =~ ^[0-9]+-[0-9]+$ ]]
cd /home/ubuntu/worshiplog-rs
previous=$(readlink current || true)
release="releases/$sha"
incoming="incoming/$run"

chmod 755 "$incoming/worshiplog-server"
if [[ ! -d $release ]]; then
  mv -T "$incoming" "$release"
else
  if [[ $previous != "$release" ]]; then
    mv -Tf -- "$incoming/worshiplog-server" "$release/worshiplog-server"
  fi
  rm -rf -- "$incoming"
fi

switch_release() {
  local link=".current-$run"
  ln -sfn -- "$1" "$link"
  mv -Tf -- "$link" current
}

switch_release "$release"
if ! sudo -n /usr/bin/systemctl restart worshiplog-rs ||
   ! curl -fsS --retry 5 --retry-all-errors --retry-delay 2 --max-time 5 \
      http://127.0.0.1:3100/api/health; then
  echo "Rust release failed its health check." >&2
  if [[ -n $previous ]]; then
    switch_release "$previous"
    sudo -n /usr/bin/systemctl restart worshiplog-rs
  else
    rm -f -- current
  fi
  exit 1
fi

if [[ -n $previous && -d $previous ]]; then touch -- "$previous"; fi
touch -- "$release"
find releases -mindepth 1 -maxdepth 1 -type d -printf '%T@ %p\n' |
  sort -nr | tail -n +4 | cut -d ' ' -f 2- |
  while IFS= read -r old; do
    [[ $old == "$release" ]] || rm -rf -- "$old"
  done
