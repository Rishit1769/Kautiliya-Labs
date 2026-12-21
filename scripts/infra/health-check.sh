#!/usr/bin/env bash
# KL-P00.04/P00.06 — lightweight health check of the remote development workspace.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/../lib/common.sh"
exec "$SCRIPT_DIR/remote-exec.sh" -- bash scripts/infra/_remote_health.sh
