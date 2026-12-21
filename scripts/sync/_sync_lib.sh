#!/usr/bin/env bash
# Shared helpers for the GB10 -> MacBook synchronization pipeline.

SYNC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SYNC_DIR/../.." && pwd)"
# shellcheck source=../lib/common.sh
. "$SYNC_DIR/../lib/common.sh"

SYNC_RSH="ssh -o BatchMode=yes -o ForwardAgent=no -o ConnectTimeout=15"
SYNC_EXCLUDES="$SYNC_DIR/exclude.txt"

sync_validate_rel() {
  local rel="$1" label="$2"
  case "$rel" in
    ""|/*|..|../*|*/../*|*/..|.)
      die "$label must be a non-empty relative path inside the tree: '$rel'" ;;
  esac
}

# Normalize --only on SRC and DEST by reference via nameref-free globals.
sync_apply_only() {
  local rel="$1"
  sync_validate_rel "$rel" "--only"
  SYNC_SRC="${SYNC_SRC%/}/$rel"
  SYNC_DEST="${SYNC_DEST%/}/$rel"
}

sync_require_dest() {
  [ -d "$SYNC_DEST" ] || die "local destination does not exist: $SYNC_DEST"
}

sync_preview_raw() {
  # --checksum compares file content (not mtimes) so Git-synced files with
  # different timestamps are not reported as changes.
  rsync -ainc --itemize-changes \
    --exclude-from="$SYNC_EXCLUDES" \
    -e "$SYNC_RSH" \
    "${KL_REMOTE_HOST}:${SYNC_SRC%/}/" "${SYNC_DEST%/}/"
}

# Keep only lines that represent actual transfers/creations (drop time-only
# metadata lines such as ".f..t...." / ".d..t....").
sync_filter_preview() {
  awk '/^(>f|cL|cd)/ { print }'
}

# Extract unique relative paths of files that would be transferred.
sync_changed_files() {
  awk '/^>f/ { sub(/^[^ ]+[ ]+/, ""); print }' | awk '!seen[$0]++'
}

# Returns list of conflicted paths (one per line); empty means safe to apply.
sync_find_conflicts() {
  local preview="$1"
  local is_git=0 path local_file state
  if git -C "$SYNC_DEST" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    is_git=1
  fi
  printf '%s\n' "$preview" | sync_changed_files | while IFS= read -r path; do
    [ -n "$path" ] || continue
    local_file="$SYNC_DEST/$path"
    if [ -e "$local_file" ]; then
      if [ "$is_git" -eq 1 ]; then
        state="$(git -C "$SYNC_DEST" status --porcelain -- "$path" 2>/dev/null || true)"
        if [ -n "$state" ]; then
          printf '%s (uncommitted local change)\n' "$path"
        fi
      else
        printf '%s (existing local file differs; non-git destination)\n' "$path"
      fi
    fi
  done
}
