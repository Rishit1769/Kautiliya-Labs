#!/usr/bin/env bash
# Show metadata and session state for a project job.
# Usage: status.sh <job_id>
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ $# -eq 1 ] || { echo "usage: status.sh <job_id>" >&2; exit 2; }
exec "$SCRIPT_DIR/../infra/remote-exec.sh" -- bash scripts/jobs/_remote_jobs.sh status "$1"
