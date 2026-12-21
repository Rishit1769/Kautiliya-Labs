#!/usr/bin/env bash
# Retrieve logs for a project job.
# Usage: logs.sh <job_id> [--stderr] [--lines N|all]
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ $# -ge 1 ] || { echo "usage: logs.sh <job_id> [--stderr] [--lines N|all]" >&2; exit 2; }
exec "$SCRIPT_DIR/../infra/remote-exec.sh" -- bash scripts/jobs/_remote_jobs.sh logs "$@"
