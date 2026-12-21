#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail
PATH=/usr/sbin:/usr/bin:/sbin:/bin
[[ $# == 0 && $EUID == 0 ]] || { echo "usage: sudo bash scripts/uninstall.sh" >&2; exit 2; }
[[ -f /usr/local/lib/sasr/.manual-install && ! -L /usr/local/lib/sasr/.manual-install && $(cat /usr/local/lib/sasr/.manual-install) == "SASR manual installation" ]] || { echo "No recognized manual SASR installation; use apt remove for a package" >&2; exit 2; }
systemctl disable --now sasr-managed.timer
systemctl stop sasr-managed.service
rm -f -- /etc/systemd/system/sasr-managed.service /etc/systemd/system/sasr-managed.timer /usr/local/bin/sasr /usr/local/lib/sasr/sasr-cifs-recovery /usr/local/lib/sasr/.manual-install /usr/local/share/doc/sasr/LICENSE
rmdir /usr/local/lib/sasr /usr/local/share/doc/sasr || true
systemctl daemon-reload
printf 'Removed supervisor; preserved /etc/sasr/managed.env and all Docker/NAS data.\n'
