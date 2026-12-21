#!/usr/bin/env bash
# Transfer one local file into the remote workspace (path must be relative).
# Usage: remote-put.sh <local-file> <remote-relative-path>
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/../lib/common.sh"

[ $# -eq 2 ] || die "usage: remote-put.sh <local-file> <remote-relative-path>"
src="$1"
dest="$2"
require_cmd ssh
[ -f "$src" ] || die "local file not found: $src"
case "$dest" in
  /*|..|../*|*/../*|*/..) die "remote path must be relative and stay inside the workspace: $dest" ;;
esac
ssh_batch "$KL_REMOTE_HOST" true >/dev/null 2>&1 || transport_fail "cannot reach $KL_REMOTE_HOST"

remote_dir="$(dirname "$dest")"
if [ "$remote_dir" = "." ]; then remote_dir=""; fi
if [ -n "$remote_dir" ]; then
  ssh_batch "$KL_REMOTE_HOST" "mkdir -p $(shq "$KL_REMOTE_DIR/$remote_dir")" || exit $?
fi
src_size=$(wc -c < "$src" | tr -d ' ')
ssh_batch "$KL_REMOTE_HOST" "cat > $(shq "$KL_REMOTE_DIR/$dest")" < "$src"
remote_size=$(ssh_batch "$KL_REMOTE_HOST" "wc -c < $(shq "$KL_REMOTE_DIR/$dest")" | tr -d ' ')
[ "$src_size" = "$remote_size" ] || die "size mismatch after transfer ($src_size vs $remote_size)"
info "uploaded $src -> $dest ($remote_size bytes)"
