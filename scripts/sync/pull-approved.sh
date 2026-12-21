#!/usr/bin/env bash
# Approved GB10 -> MacBook synchronization (rsync over SSH, no --delete).
# Usage: pull-approved.sh [--source REMOTE_DIR] [--dest LOCAL_DIR] [--only REL]
#                         [--log-dir DIR] [--yes]
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_sync_lib.sh
. "$SCRIPT_DIR/_sync_lib.sh"
require_cmd rsync
require_cmd ssh

SYNC_SRC="$KL_REMOTE_DIR"
SYNC_DEST="$REPO_ROOT"
LOG_DIR="$REPO_ROOT/logs/sync"
ONLY=""
APPROVED="no"
while [ $# -gt 0 ]; do
  case "$1" in
    --source) [ $# -ge 2 ] || die "--source requires a value"; SYNC_SRC="$2"; shift 2 ;;
    --source=*) SYNC_SRC="${1#*=}"; shift ;;
    --dest) [ $# -ge 2 ] || die "--dest requires a value"; SYNC_DEST="$2"; shift 2 ;;
    --dest=*) SYNC_DEST="${1#*=}"; shift ;;
    --only) [ $# -ge 2 ] || die "--only requires a value"; ONLY="$2"; shift 2 ;;
    --only=*) ONLY="${1#*=}"; shift ;;
    --log-dir) [ $# -ge 2 ] || die "--log-dir requires a value"; LOG_DIR="$2"; shift 2 ;;
    --log-dir=*) LOG_DIR="${1#*=}"; shift ;;
    --yes) APPROVED="yes"; shift ;;
    -h|--help) echo "Usage: pull-approved.sh [--source REMOTE_DIR] [--dest LOCAL_DIR] [--only REL] [--log-dir DIR] [--yes]"; exit 0 ;;
    *) die "unknown option: $1" ;;
  esac
done
[ -n "$ONLY" ] && sync_apply_only "$ONLY"
sync_require_dest

ssh_batch "$KL_REMOTE_HOST" true >/dev/null 2>&1 || transport_fail "cannot reach $KL_REMOTE_HOST; run ./scripts/infra/connect.sh"

set +e
raw="$(sync_preview_raw 2>&1)"
rc=$?
set -e
if [ "$rc" -ne 0 ]; then
  printf '%s\n' "$raw" >&2
  die "rsync preview failed (exit $rc); nothing transferred"
fi

preview="$(printf '%s\n' "$raw" | sync_filter_preview)"
if [ -z "$preview" ]; then
  info "No changes to synchronize."
  exit 0
fi

info "Proposed changes (dry-run):"
printf '%s\n' "$preview"

conflicts="$(sync_find_conflicts "$preview")"
if [ -n "$conflicts" ]; then
  printf 'Refusing to synchronize: local conflicts detected (nothing was modified):\n' >&2
  printf '%s\n' "$conflicts" >&2
  printf 'Resolve or commit local changes before retrying. Existing local files were not overwritten.\n' >&2
  exit 3
fi

if [ "$APPROVED" != "yes" ]; then
  [ -t 0 ] || die "approval required: re-run interactively or pass --yes"
  printf 'Type APPROVE to apply these changes: '
  IFS= read -r answer
  if [ "$answer" != "APPROVE" ]; then
    die "synchronization not approved; nothing transferred"
  fi
fi

mkdir -p "$LOG_DIR"
ts="$(date -u +%Y%m%dT%H%M%SZ)"
run_id="sync-${ts}-$$"
log_file="$LOG_DIR/$run_id.log"
manifest="$LOG_DIR/$run_id.sha256"
: > "$manifest"

{
  printf 'sync_id=%s\n' "$run_id"
  printf 'timestamp_utc=%s\n' "$ts"
  printf 'source=%s:%s/\n' "$KL_REMOTE_HOST" "${SYNC_SRC%/}"
  printf 'dest=%s\n' "$SYNC_DEST"
  printf 'approved=yes\n'
  printf '%s\n' '--- preview ---'
  printf '%s\n' "$preview"
} > "$log_file"

set +e
rsync -ac --exclude-from="$SYNC_EXCLUDES" -e "$SYNC_RSH" \
  "${KL_REMOTE_HOST}:${SYNC_SRC%/}/" "${SYNC_DEST%/}/"
rc=$?
set -e

if [ "$rc" -ne 0 ]; then
  printf 'status=FAILED\nexit_code=%s\n' "$rc" >> "$log_file"
  die "rsync transfer failed (exit $rc); see $log_file"
fi

changed="$(printf '%s\n' "$preview" | sync_changed_files)"
if [ -n "$changed" ]; then
  printf '%s\n' "$changed" | ssh_batch "$KL_REMOTE_HOST" \
    "cd $(shq "${SYNC_SRC%/}") && xargs -d '\n' -r sha256sum --" > "$manifest"
fi
{
  printf 'status=COMPLETED\n'
  printf 'exit_code=0\n'
  printf 'manifest=%s\n' "$manifest"
  printf 'changed_files=%s\n' "$(printf '%s\n' "$changed" | grep -c . || true)"
} >> "$log_file"

info "Synchronization complete. Log: $log_file"
info "Checksum manifest: $manifest"
