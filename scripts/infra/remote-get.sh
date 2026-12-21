#!/usr/bin/env bash
# Retrieve one file from the remote workspace into a local path.
# Usage: remote-get.sh <remote-relative-path> <local-file>
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/../lib/common.sh"

[ $# -eq 2 ] || die "usage: remote-get.sh <remote-relative-path> <local-file>"
src="$1"
dest="$2"
require_cmd ssh
case "$src" in
  /*|..|../*|*/../*|*/..) die "remote path must be relative and stay inside the workspace: $src" ;;
esac
ssh_batch "$KL_REMOTE_HOST" true >/dev/null 2>&1 || transport_fail "cannot reach $KL_REMOTE_HOST"
mkdir -p "$(dirname "$dest")"
ssh_batch "$KL_REMOTE_HOST" "cat $(shq "$KL_REMOTE_DIR/$src")" > "$dest"
info "downloaded $src -> $dest"
