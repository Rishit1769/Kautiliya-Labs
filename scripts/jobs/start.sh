#!/usr/bin/env bash
# Start a persistent CPU job on GB10 in a detached tmux session.
# Usage: start.sh --name NAME [--cwd REL] -- COMMAND [ARGS...]
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$SCRIPT_DIR/../infra/remote-exec.sh" -- bash scripts/jobs/_remote_jobs.sh start "$@"
