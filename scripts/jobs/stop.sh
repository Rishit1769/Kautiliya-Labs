#!/usr/bin/env bash
# Stop only the specified project-owned job (exact tmux session kl-<job_id>).
# Usage: stop.sh <job_id>
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ $# -eq 1 ] || { echo "usage: stop.sh <job_id>" >&2; exit 2; }
exec "$SCRIPT_DIR/../infra/remote-exec.sh" -- bash scripts/jobs/_remote_jobs.sh stop "$1"
