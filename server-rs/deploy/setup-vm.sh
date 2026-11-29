#!/usr/bin/env bash
set -euo pipefail
umask 077
if [[ $EUID != 0 ]]; then
  echo "Run with sudo." >&2
  exit 1
fi

base=/home/ubuntu/worshiplog-rs
source_env=/home/ubuntu/WorshipLog/server/.env
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
test -f "$source_env"
install -d -m 0755 -o ubuntu -g ubuntu "$base" "$base/releases" "$base/incoming"
if [[ ! -d /home/ubuntu/uploads ]]; then
  install -d -m 0755 -o ubuntu -g ubuntu /home/ubuntu/uploads
fi

env_tmp=$(mktemp "$base/.env.XXXXXX")
sudoers_tmp=$(mktemp)
trap 'rm -f "$env_tmp" "$sudoers_tmp"' EXIT
if [[ -f $base/.env ]]; then source_env=$base/.env; fi
sed -E '/^[[:space:]]*(export[[:space:]]+)?PORT[[:space:]]*=/d' "$source_env" > "$env_tmp"
printf 'PORT=3100\n' >> "$env_tmp"
chown ubuntu:ubuntu "$env_tmp"
chmod 0600 "$env_tmp"
mv -Tf -- "$env_tmp" "$base/.env"

printf '%s\n' 'ubuntu ALL=(root) NOPASSWD: /usr/bin/systemctl restart worshiplog-rs' > "$sudoers_tmp"
visudo -cf "$sudoers_tmp"
install -m 0440 "$sudoers_tmp" /etc/sudoers.d/worshiplog-rs
install -m 0644 "$script_dir/worshiplog-rs.service" /etc/systemd/system/worshiplog-rs.service
systemctl daemon-reload
systemctl enable worshiplog-rs
