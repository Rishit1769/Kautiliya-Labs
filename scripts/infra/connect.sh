#!/usr/bin/env bash
# KL-P00.03 — establish persistent SSH ControlMaster sessions to staging and GB10.
# Interactive: the owner enters SSH passwords at the prompts. Nothing is stored.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "$SCRIPT_DIR/../lib/common.sh"

require_cmd ssh

[ -t 0 ] || die "connect.sh requires an interactive terminal for SSH authentication"

ensure_master() {
  host="$1"
  if ssh -O check "$host" >/dev/null 2>&1; then
    info "master session already active: $host"
    return 0
  fi
  info "Authenticating to $host (interactive)..."
  ssh -fN -o ConnectTimeout=20 -o ForwardAgent=no "$host" || die "failed to establish master session for $host"
  if ! ssh -O check "$host" >/dev/null 2>&1; then
    die "master session did not start for $host"
  fi
  info "master session established: $host"
}

ensure_master "$KL_STAGING_ALIAS"
ensure_master "$KL_REMOTE_HOST"

info "--- verification ---"
ssh_batch "$KL_REMOTE_HOST" 'printf "hostname=%s\nuser=%s\n" "$(hostname)" "$(whoami)"' \
  || die "connected master exists but remote command failed"
info "connection ready. Non-interactive scripts may now be used."
