#!/usr/bin/env bash
# Shared helpers for Kautiliya Labs local orchestration scripts.
# Bash 3.2 compatible (macOS default).

KL_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KL_REPO_ROOT_DEFAULT="$(cd "$KL_LIB_DIR/../.." && pwd)"
# shellcheck source=config.sh
. "$KL_LIB_DIR/config.sh"
kl_load_local_config "$KL_REPO_ROOT_DEFAULT"

KL_REMOTE_HOST="$KAUTILIYA_REMOTE_HOST"
KL_REMOTE_DIR="$KAUTILIYA_REMOTE_DIR"
KL_STAGING_ALIAS="$KAUTILIYA_STAGING_ALIAS"

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

transport_fail() {
  printf 'error: SSH transport failure: %s\n' "$*" >&2
  exit 255
}

info() {
  printf '%s\n' "$*"
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "required command not found: $1"
}

# Single-quote a string for safe POSIX shell embedding.
shq() {
  printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"
}

# Resolve repo root from a script directory (scripts/<group>).
repo_root_from_script_dir() {
  (cd "$1/../.." && pwd)
}

ssh_batch() {
  # KL-SEC-001: SSH agent forwarding is permanently disabled for project connections.
  ssh -o BatchMode=yes -o ForwardAgent=no -o ConnectTimeout="${KAUTILIYA_CONNECT_TIMEOUT:-15}" "$@"
}
