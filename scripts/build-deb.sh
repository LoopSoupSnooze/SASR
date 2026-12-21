#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
[[ $# == 1 ]] || { echo "usage: build-deb.sh OUTPUT_DIRECTORY" >&2; exit 2; }
mkdir -p -- "$1"
out=$(realpath -e -- "$1")
artifact="$out/sasr-recovery_0.1.1~dev1_all.deb"
[[ ! -e $artifact && ! -L $artifact ]] || { echo "Refusing to overwrite $artifact" >&2; exit 2; }
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
bash "$root/scripts/stage-files.sh" package "$stage"
install -D -m 0644 "$root/packaging/debian/control" "$stage/DEBIAN/control"
for hook in preinst postinst prerm postrm; do
    install -m 0755 "$root/packaging/debian/$hook" "$stage/DEBIAN/$hook"
done
dpkg-deb --root-owner-group --build "$stage" "$artifact"
