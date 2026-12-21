#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
# Assemble files into an EMPTY staging directory. Never operates on /.
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
[[ $# == 2 ]] || { echo "usage: stage-files.sh manual|package EMPTY_DIRECTORY" >&2; exit 2; }
kind=$1
dest=$(realpath -e -- "$2")
[[ $dest != / && -d $dest && -z $(ls -A -- "$dest") ]] || { echo "Staging directory must exist and be empty" >&2; exit 2; }
case $kind in
 manual) prefix=/usr/local; units=/etc/systemd/system ;;
 package) prefix=/usr; units=/usr/lib/systemd/system ;;
 *) exit 2 ;;
esac
install -D -m 0755 "$root/scripts/sasr" "$dest$prefix/bin/sasr"
install -D -m 0755 "$root/scripts/sasr-cifs-recovery" "$dest$prefix/lib/sasr/sasr-cifs-recovery"
install -D -m 0644 "$root/systemd/sasr-managed.timer" "$dest$units/sasr-managed.timer"
install -D -m 0644 "$root/systemd/sasr-managed.service" "$dest$units/sasr-managed.service"
sed -i "s|/usr/lib/sasr/|$prefix/lib/sasr/|" "$dest$units/sasr-managed.service"
install -D -m 0644 "$root/LICENSE" "$dest$prefix/share/doc/sasr/LICENSE"
