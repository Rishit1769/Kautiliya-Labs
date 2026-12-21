#!/usr/bin/env bash
# Dry-run preview of GB10 -> MacBook synchronization. Never modifies local files.
# Usage: preview.sh [--source REMOTE_DIR] [--dest LOCAL_DIR] [--only REL]
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_sync_lib.sh
. "$SCRIPT_DIR/_sync_lib.sh"
require_cmd rsync
require_cmd ssh

SYNC_SRC="$KL_REMOTE_DIR"
SYNC_DEST="$REPO_ROOT"
ONLY=""
while [ $# -gt 0 ]; do
  case "$1" in
    --source) [ $# -ge 2 ] || die "--source requires a value"; SYNC_SRC="$2"; shift 2 ;;
    --source=*) SYNC_SRC="${1#*=}"; shift ;;
    --dest) [ $# -ge 2 ] || die "--dest requires a value"; SYNC_DEST="$2"; shift 2 ;;
    --dest=*) SYNC_DEST="${1#*=}"; shift ;;
    --only) [ $# -ge 2 ] || die "--only requires a value"; ONLY="$2"; shift 2 ;;
    --only=*) ONLY="${1#*=}"; shift ;;
    -h|--help) echo "Usage: preview.sh [--source REMOTE_DIR] [--dest LOCAL_DIR] [--only REL]"; exit 0 ;;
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
  die "rsync preview failed (exit $rc)"
fi
out="$(printf '%s\n' "$raw" | sync_filter_preview)"
if [ -z "$out" ]; then
  info "No changes: $KL_REMOTE_HOST:${SYNC_SRC%/}/ is already reflected in $SYNC_DEST"
else
  info "Sync preview (dry-run, no files modified):"
  printf '%s\n' "$out"
fi
