#!/usr/bin/env bash
# Interactively attach to a running project job's tmux session (Ctrl-b d to detach).
# Usage: attach.sh <job_id>
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/../lib/common.sh"
[ $# -eq 1 ] || die "usage: attach.sh <job_id>"
id="$1"
[[ "$id" =~ ^job-[0-9]{8}T[0-9]{6}Z-[0-9a-f]{6}$ ]] || die "invalid job identifier: $id"
[ -t 0 ] && [ -t 1 ] || die "attach.sh requires an interactive terminal"
command -v tmux >/dev/null 2>&1 || true
if ! ssh_batch "$KL_REMOTE_HOST" "tmux has-session -t 'kl-$id'" >/dev/null 2>&1; then
  die "no active tmux session for $id"
fi
exec ssh -t -o BatchMode=yes -o ForwardAgent=no "$KL_REMOTE_HOST" "tmux attach-session -t 'kl-$id'"
