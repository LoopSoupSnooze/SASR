#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
for script in scripts/* tests/test-installation.sh; do bash -n "$script"; done
for hook in packaging/debian/{preinst,postinst,prerm,postrm}; do sh -n "$hook"; done
mkdir "$tmp/manual" "$tmp/pkg"
bash scripts/stage-files.sh manual "$tmp/manual"
bash scripts/stage-files.sh package "$tmp/pkg"
for mode in manual pkg; do
    [[ ! -e "$tmp/$mode/etc/sasr" ]]
done
[[ -x "$tmp/manual/usr/local/bin/sasr" && -x "$tmp/pkg/usr/bin/sasr" ]]
grep -Fx 'ExecStart=/usr/local/lib/sasr/sasr-cifs-recovery' "$tmp/manual/etc/systemd/system/sasr-managed.service"
grep -Fx 'ExecStart=/usr/lib/sasr/sasr-cifs-recovery' "$tmp/pkg/usr/lib/systemd/system/sasr-managed.service"
cmp scripts/sasr-cifs-recovery "$tmp/pkg/usr/lib/sasr/sasr-cifs-recovery"
cmp scripts/sasr-cifs-recovery "$tmp/manual/usr/local/lib/sasr/sasr-cifs-recovery"
if bash scripts/stage-files.sh manual "$tmp/manual"; then exit 1; fi
bash scripts/sasr version | grep -Fx 'SASR 0.1.1-dev'
if bash scripts/sasr invalid-command >/dev/null 2>&1; then exit 1; fi
echo "PASS: syntax, CLI smoke checks, manual and package staging"
if command -v dpkg-deb >/dev/null; then
    bash scripts/build-deb.sh "$tmp/out"
    deb="$tmp/out/sasr-recovery_0.1.1~dev1_all.deb"
    [[ $(dpkg-deb -f "$deb" Package) == sasr-recovery ]]
    [[ $(dpkg-deb -f "$deb" Architecture) == all ]]
    [[ $(dpkg-deb -f "$deb" Version) == 0.1.1~dev1 ]]
    dpkg-deb -x "$deb" "$tmp/extracted"
    dpkg-deb -e "$deb" "$tmp/control"
    cmp scripts/sasr "$tmp/extracted/usr/bin/sasr"
    for hook in preinst postinst prerm postrm; do
        [[ -x "$tmp/control/$hook" ]]
        cmp "packaging/debian/$hook" "$tmp/control/$hook"
    done
    cmp scripts/sasr-cifs-recovery "$tmp/extracted/usr/lib/sasr/sasr-cifs-recovery"
    grep -Fx 'ExecStart=/usr/lib/sasr/sasr-cifs-recovery' "$tmp/extracted/usr/lib/systemd/system/sasr-managed.service"
    [[ -x "$tmp/extracted/usr/bin/sasr" && -x "$tmp/extracted/usr/lib/sasr/sasr-cifs-recovery" ]]
    [[ ! -e "$tmp/extracted/etc/sasr" ]]
    if bash scripts/build-deb.sh "$tmp/out"; then exit 1; fi
    echo "PASS: Debian archive build, extraction, hooks and overwrite guard"
else
    echo "SKIP: dpkg-deb not installed"
fi
