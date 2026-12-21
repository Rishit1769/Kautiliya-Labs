#!/usr/bin/env bash
# KL-P00.10 — end-to-end verification across all infrastructure components.
# Runs each isolated verification suite and summarises results. Does not push.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
. "$REPO_ROOT/scripts/lib/common.sh"

overall=0
suites="verify_remote_exec.sh verify_jobs.sh verify_sync.sh verify_git_workflow.sh verify_config_and_privacy.sh verify_kl_sec_001.sh"
for s in $suites; do
  printf '\n================ %s ================\n' "$s"
  if bash "$SCRIPT_DIR/$s"; then
    printf 'SUITE PASS: %s\n' "$s"
  else
    printf 'SUITE FAIL: %s\n' "$s"
    overall=1
  fi
done

printf '\n================ integration hygiene ================\n'
# Ensure no project tmux job sessions or remote test dirs remain after the suites.
leftover_sessions="$(ssh_batch "$KL_REMOTE_HOST" "tmux list-sessions -F '#{session_name}' 2>/dev/null | grep '^kl-' || true")"
if [ -z "$leftover_sessions" ]; then
  printf 'PASS no leftover Kautiliya job tmux sessions\n'
else
  printf 'FAIL leftover job sessions: %s\n' "$leftover_sessions"
  overall=1
fi
leftover_tmp="$(ssh_batch "$KL_REMOTE_HOST" "find $(shq "$KL_REMOTE_DIR/runs") -maxdepth 1 -type d \( -name 'remote-exec-test.*' -o -name 'sync-test.*' -o -name 'git-test.*' -o -name 'privacy-test.*' \) 2>/dev/null")"
if [ -z "$leftover_tmp" ]; then
  printf 'PASS no leftover remote test directories\n'
else
  printf 'FAIL leftover remote test directories: %s\n' "$leftover_tmp"
  overall=1
fi

printf '\nEND-TO-END RESULT: %s\n' "$([ "$overall" -eq 0 ] && echo PASS || echo FAIL)"
exit "$overall"
