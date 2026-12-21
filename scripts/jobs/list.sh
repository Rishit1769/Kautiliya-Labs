#!/usr/bin/env bash
# List project-owned jobs on GB10.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$SCRIPT_DIR/../infra/remote-exec.sh" -- bash scripts/jobs/_remote_jobs.sh list
