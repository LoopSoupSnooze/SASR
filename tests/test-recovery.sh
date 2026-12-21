#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export REAL_AWK=$(command -v awk)
export MOCK_LOG="$tmp/actions" MOCK_MOUNTINFO="$tmp/mountinfo"
export MOCK_PID=$$
mkdir "$tmp/bin"
cat > "$tmp/bin/docker" <<'EOF'
#!/usr/bin/env bash
case "$1" in
  inspect)
    [[ "$MOCK_STATE" != missing ]] || exit 1
    case "$3" in
      *State.Running*) printf '%s %s\n' "$MOCK_STATE" "$MOCK_PID" ;;
      *RestartPolicy*) printf '%s\n' "$MOCK_POLICY" ;;
      *Mounts*) [[ "$MOCK_BIND" != error ]] || exit 1; printf '%s\n' "$MOCK_BIND" ;;
      *State.Health*) printf '%s\n' "$MOCK_HEALTH" ;;
      *) exit 99 ;;
    esac ;;
  start|stop|restart) printf '%s\n' "$1" >> "$MOCK_LOG" ;;
  *) exit 99 ;;
esac
EOF
cat > "$tmp/bin/timeout" <<'EOF'
#!/usr/bin/env bash
exit "$MOCK_TIMEOUT"
EOF
cat > "$tmp/bin/findmnt" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$MOCK_HOST"
EOF
cat > "$tmp/bin/awk" <<'EOF'
#!/usr/bin/env bash
args=("$@")
last=$(($# - 1))
if [[ "$last" -ge 0 && "${args[$last]}" == /proc/*/mountinfo ]]; then
    args[$last]="$MOCK_MOUNTINFO"
fi
exec "$REAL_AWK" "${args[@]}"
EOF
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH"
export SASR_CONTAINER=jellyfin SASR_MOUNT=/data
export SASR_EXPECTED_SOURCE=//nas.example.invalid/media
export MOCK_STATE MOCK_POLICY MOCK_HEALTH MOCK_TIMEOUT MOCK_HOST MOCK_BIND
good='27 25 0:60 / /data rw,relatime - cifs //nas.example.invalid/media rw'
bad='27 25 0:60 / /data rw,relatime - ext4 /dev/example rw'
reset() {
  MOCK_STATE=false MOCK_POLICY=no MOCK_HEALTH=healthy MOCK_TIMEOUT=0 MOCK_BIND=match
  MOCK_HOST='//nas.example.invalid/media 0:60'
  SASR_EXPECTED_SOURCE=//nas.example.invalid/media
  printf '%s\n' "$good" > "$MOCK_MOUNTINFO"
  : > "$MOCK_LOG"
}
check() {
  local title=$1 expected_status=$2 expected_action=$3 expected_log=$4
  local actual_status=0 output action
  output=$(bash "$root/scripts/sasr-cifs-recovery") || actual_status=$?
  action=$(cat "$MOCK_LOG")
  if [[ "$actual_status" != "$expected_status" || "$action" != "$expected_action" || "$output" != *"$expected_log"* ]]; then
    printf 'FAIL: %s status=%s action=%s output=%s\n' "$title" "$actual_status" "$action" "$output" >&2
    exit 1
  fi
  printf 'PASS: %s\n' "$title"
}
reset; SASR_EXPECTED_SOURCE=''; check 'missing configuration' 2 '' 'Invalid or missing'
reset; MOCK_STATE=missing; check 'absent container' 0 '' 'does not exist'
reset; MOCK_POLICY=always; check 'unsafe restart policy' 2 '' 'restart policy must be no'
reset; MOCK_HOST=''; check 'missing CIFS mount' 0 '' 'not mounted'
reset; MOCK_HOST='//other.example.invalid/media 0:60'; check 'wrong CIFS source' 0 '' 'not mounted'
reset; MOCK_BIND=mismatch; check 'stopped container with wrong configured bind' 2 '' 'Incorrect configured'
reset; MOCK_BIND=''; check 'stopped container missing configured bind' 2 '' 'Incorrect configured'
reset; MOCK_BIND=$'match\nmatch'; check 'ambiguous configured bind' 2 '' 'Incorrect configured'
reset; MOCK_BIND=error; check 'configured bind inspection failed' 2 '' 'Cannot inspect'
reset; check 'start with expected CIFS' 0 start 'Storage ready'
reset; MOCK_STATE=true; printf '%s\n' "$bad" > "$MOCK_MOUNTINFO"; check 'wrong container mount' 0 stop 'Incorrect container'
reset; MOCK_STATE=true; MOCK_TIMEOUT=124; check 'NAS interruption' 0 '' 'NAS unavailable'
reset; MOCK_STATE=true; MOCK_HOST='//nas.example.invalid/media 0:61'; check 'mount device changed' 0 restart 'Storage mount changed'
reset; MOCK_STATE=true; MOCK_HOST='//nas.example.invalid/media 0:61'; MOCK_BIND=mismatch; check 'restart refused for wrong configured bind' 2 '' 'Incorrect configured'
reset; MOCK_STATE=true; check 'healthy running container' 0 '' ''
reset; MOCK_STATE=true; MOCK_HEALTH=unhealthy; check 'unhealthy advisory only' 0 '' 'reports unhealthy'
printf 'All 16 mocked checks passed.\n'
