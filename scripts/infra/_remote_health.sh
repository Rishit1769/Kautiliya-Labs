#!/usr/bin/env bash
# Remote-side health check executed on the configured remote host.
# Expected user/hostname come from the ignored local configuration file.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=../lib/config.sh
. "$ROOT/scripts/lib/config.sh"
kl_load_local_config "$ROOT"

EXPECTED_USER="$KAUTILIYA_EXPECTED_REMOTE_USER"
EXPECTED_HOST="$KAUTILIYA_EXPECTED_REMOTE_HOSTNAME"

fail=0
pass() { printf 'OK   %s\n' "$*"; }
bad() { printf 'FAIL %s\n' "$*"; fail=1; }

[ "$(whoami)" = "$EXPECTED_USER" ] \
  && pass "user matches configured expectation" \
  || bad "user does not match configured expectation (actual: $(whoami))"
[ "$(hostname)" = "$EXPECTED_HOST" ] \
  && pass "hostname matches configured expectation" \
  || bad "hostname does not match configured expectation (actual: $(hostname))"
[ -d "$ROOT" ] && pass "workspace present" || bad "workspace missing"
[ -d "$ROOT/.venv" ] && pass "venv present" || bad "venv missing"
command -v tmux >/dev/null 2>&1 && pass "tmux=$(tmux -V)" || bad "tmux missing"
command -v rsync >/dev/null 2>&1 && pass "rsync present" || bad "rsync missing"
git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1 \
  && pass "git=$(git -C "$ROOT" rev-parse --short HEAD) branch=$(git -C "$ROOT" rev-parse --abbrev-ref HEAD)" \
  || bad "git repository unavailable"

if command -v nvidia-smi >/dev/null 2>&1; then
  gpu=$(nvidia-smi --query-gpu=name,driver_version,utilization.gpu,temperature.gpu,power.draw --format=csv,noheader,nounits 2>/dev/null | head -1)
  [ -n "$gpu" ] && pass "gpu=$gpu" || bad "nvidia-smi query failed"
else
  bad "nvidia-smi missing"
fi

avail=$(df -Pk "$ROOT" | awk 'NR==2 {print int($4/1048576) "GiB"}')
pass "disk_available=$avail"
mem=$(awk '/MemAvailable/ {printf "%dGiB", int($2/1048576)}' /proc/meminfo)
pass "mem_available=$mem"
exit "$fail"
