#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
# Install files only. Operator configures and activates explicitly.
set -euo pipefail
PATH=/usr/sbin:/usr/bin:/sbin:/bin
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
[[ $# == 0 ]] || { echo "usage: sudo bash scripts/install.sh" >&2; exit 2; }
[[ $EUID == 0 ]] || { echo "Run with sudo after reviewing the source" >&2; exit 2; }
for cmd in docker findmnt timeout awk systemctl install; do command -v "$cmd" >/dev/null || { echo "Missing $cmd" >&2; exit 2; }; done
[[ -d /run/systemd/system ]] || { echo "A running systemd host is required" >&2; exit 2; }
paths=(/usr/local/bin/sasr /usr/local/lib/sasr /usr/local/share/doc/sasr /etc/systemd/system/sasr-managed.service /etc/systemd/system/sasr-managed.timer /usr/bin/sasr /usr/lib/sasr /usr/lib/systemd/system/sasr-managed.service /usr/lib/systemd/system/sasr-managed.timer)
for path in "${paths[@]}"; do [[ ! -e $path && ! -L $path ]] || { echo "Refusing to overwrite $path" >&2; exit 2; }; done
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
bash "$root/scripts/stage-files.sh" manual "$stage"
# Install into fixed paths; never overwrite an existing installation.
install -d -m 0755 /usr/local/bin /usr/local/lib /usr/local/share/doc
mkdir -m 0755 /usr/local/lib/sasr
mkdir -m 0755 /usr/local/share/doc/sasr
install -m 0755 "$stage/usr/local/bin/sasr" /usr/local/bin/sasr
install -m 0755 "$stage/usr/local/lib/sasr/sasr-cifs-recovery" /usr/local/lib/sasr/sasr-cifs-recovery
install -m 0644 "$stage/usr/local/share/doc/sasr/LICENSE" /usr/local/share/doc/sasr/LICENSE
for unit in sasr-managed.service sasr-managed.timer; do
  install -m 0644 "$stage/etc/systemd/system/$unit" "/etc/systemd/system/$unit"
done
printf 'SASR manual installation\n' > /usr/local/lib/sasr/.manual-install
systemctl daemon-reload
printf 'Installed, not activated. Configure if needed, then run sudo sasr doctor.\n'
