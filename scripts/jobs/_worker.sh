#!/usr/bin/env bash
# Executed inside the detached tmux session on GB10.
set -euo pipefail
[ $# -eq 1 ] || { echo "usage: _worker.sh <job_id>" >&2; exit 2; }
id="$1"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
JOBS_DIR="${KAUTILIYA_JOBS_DIR:-$ROOT/runs/jobs}"
dir="$JOBS_DIR/$id"
[ -f "$dir/metadata" ] || { echo "unknown job: $id" >&2; exit 1; }

meta_set() {
  local key="$1" val="$2" tmp="$dir/.metadata.tmp"
  val="$(printf '%s' "$val" | tr '\n' ' ')"
  grep -v "^${key}=" "$dir/metadata" > "$tmp" || true
  printf '%s=%s\n' "$key" "$val" >> "$tmp"
  chmod 600 "$tmp"
  mv "$tmp" "$dir/metadata"
}

set +e
bash "$dir/run.sh" > "$dir/stdout.log" 2> "$dir/stderr.log"
rc=$?
set -e

if [ "$rc" -eq 0 ]; then
  status="COMPLETED"
else
  status="FAILED"
fi

meta_set END_TIME "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
meta_set STATUS "$status"
meta_set EXIT_CODE "$rc"
printf '%s\n' "$rc" > "$dir/exit_code"
printf '%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$dir/finished"
