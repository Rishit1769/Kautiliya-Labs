#!/usr/bin/env bash
# KL-P00.06 — execute a command on the GB10 through the persistent SSH pipeline.
# Usage: remote-exec.sh [--cwd DIR] [--source FILE] -- COMMAND [ARGS...]
# DIR may be relative to the remote workspace root or absolute.
# FILE (env activation script) may be relative to the remote workspace root or absolute.
# Remote exit status is propagated. SSH transport failure exits 255 before execution.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "$SCRIPT_DIR/../lib/common.sh"

usage() {
  cat <<'EOF'
Usage: remote-exec.sh [--cwd DIR] [--source FILE] -- COMMAND [ARGS...]

Runs COMMAND with ARGS on the GB10 from the remote project root (or --cwd).
  --cwd DIR      Remote working directory (relative to workspace or absolute)
  --source FILE  Remote shell file to source before execution (e.g. .venv/bin/activate)
  -h, --help     Show this help

The command and every argument are quoted individually; shell operators must be
invoked explicitly via: -- bash -c '...'
EOF
}

CWD=""
SOURCE_FILE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --cwd)
      [ $# -ge 2 ] || die "--cwd requires a value"
      CWD="$2"
      shift 2
      ;;
    --cwd=*)
      CWD="${1#*=}"
      shift
      ;;
    --source)
      [ $# -ge 2 ] || die "--source requires a value"
      SOURCE_FILE="$2"
      shift 2
      ;;
    --source=*)
      SOURCE_FILE="${1#*=}"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    -*)
      die "unknown option: $1 (use -- before the remote command)"
      ;;
    *)
      break
      ;;
  esac
done

[ $# -gt 0 ] || die "no remote command provided (see --help)"
require_cmd ssh

# Preflight: confirm the SSH transport works before running anything remotely.
# This separates transport failures from remote execution failures.
if ! ssh_batch "$KL_REMOTE_HOST" true >/dev/null 2>&1; then
  transport_fail "cannot reach $KL_REMOTE_HOST (no active session or network failure). Run ./scripts/infra/connect.sh in an interactive terminal."
fi

if [ -n "$CWD" ]; then
  case "$CWD" in
    /*) target_dir="$CWD" ;;
    *) target_dir="$KL_REMOTE_DIR/$CWD" ;;
  esac
else
  target_dir="$KL_REMOTE_DIR"
fi

remote_cmd="cd $(shq "$target_dir") || { printf 'remote-exec: remote directory not found: %s\\n' $(shq "$target_dir") >&2; exit 200; }"

if [ -n "$SOURCE_FILE" ]; then
  case "$SOURCE_FILE" in
    /*) source_path="$SOURCE_FILE" ;;
    *) source_path="$KL_REMOTE_DIR/$SOURCE_FILE" ;;
  esac
  remote_cmd="$remote_cmd && . $(shq "$source_path")"
fi

remote_cmd="$remote_cmd && exec"
for arg in "$@"; do
  remote_cmd="$remote_cmd $(shq "$arg")"
done

set +e
ssh_batch "$KL_REMOTE_HOST" "$remote_cmd"
rc=$?
set -e
exit "$rc"
