#!/usr/bin/env bash
# KL-P00.07 verification — persistent job execution tests.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
. "$REPO_ROOT/scripts/lib/common.sh"

PASS=0; FAIL=0
ok() { PASS=$((PASS + 1)); printf 'PASS %s\n' "$*"; }
no() { FAIL=$((FAIL + 1)); printf 'FAIL %s\n' "$*"; }

JOBS="$REPO_ROOT/scripts/jobs"
EXEC="$REPO_ROOT/scripts/infra/remote-exec.sh"
JOB_IDS=""

cleanup() {
  for id in $JOB_IDS; do
    "$EXEC" -- rm -rf "runs/jobs/$id" >/dev/null 2>&1 || true
  done
}
trap cleanup EXIT

extract_id() { sed -n 's/^JOB_ID=//p' | head -n 1; }

wait_finished() {
  id="$1"; limit="${2:-20}"; n=0
  while [ "$n" -lt "$limit" ]; do
    st="$("$JOBS/status.sh" "$id" 2>/dev/null | sed -n 's/^STATUS=//p')"
    case "$st" in
      COMPLETED|FAILED|STOPPED) return 0 ;;
    esac
    sleep 1; n=$((n + 1))
  done
  return 1
}

# 1. Successful job that outlives the initiating SSH command.
start_out="$("$JOBS/start.sh" --name verify-ok -- bash -c 'echo JOB_STARTED; sleep 4; echo JOB_FINISHED' 2>&1)"
id1="$(printf '%s\n' "$start_out" | extract_id)"
JOB_IDS="$JOB_IDS $id1"
if [[ "$id1" =~ ^job-[0-9]{8}T[0-9]{6}Z-[0-9a-f]{6}$ ]]; then ok "job started: $id1"; else no "job did not start: $start_out"; fi
st="$("$JOBS/status.sh" "$id1" 2>/dev/null)"
if printf '%s\n' "$st" | grep -q '^STATUS=RUNNING$' && printf '%s\n' "$st" | grep -q '^SESSION_ACTIVE=yes$'; then
  ok "job is RUNNING in a detached tmux session after SSH command returned"
else
  no "job not running after start: $st"
fi
printf '%s\n' "$st" | grep -q '^GIT_COMMIT=[0-9a-f]\{7,\}' && ok "job metadata records Git commit" || no "job metadata missing Git commit"
if wait_finished "$id1" 20; then ok "job completed after SSH disconnected"; else no "job did not complete in time"; fi
st="$("$JOBS/status.sh" "$id1" 2>/dev/null)"
printf '%s\n' "$st" | grep -q '^STATUS=COMPLETED$' && ok "success status recorded" || no "wrong final status: $st"
printf '%s\n' "$st" | grep -q '^EXIT_CODE=0$' && ok "exit code 0 recorded" || no "wrong final exit code"
printf '%s\n' "$st" | grep -q '^END_TIME=.\+' && ok "end time recorded" || no "end time missing"
logs="$("$JOBS/logs.sh" "$id1" 2>&1)"
case "$logs" in
  *JOB_STARTED*JOB_FINISHED*) ok "job logs retrievable and complete" ;;
  *) no "job logs incomplete: $logs" ;;
esac
"$JOBS/list.sh" 2>/dev/null | grep -q "$id1" && ok "job appears in project job list" || no "job missing from list"

# 2. Failing job records nonzero exit code and stderr.
start_out="$("$JOBS/start.sh" --name verify-fail -- bash -c 'echo FAIL_STDOUT; echo FAIL_STDERR >&2; sleep 1; exit 9' 2>&1)"
id2="$(printf '%s\n' "$start_out" | extract_id)"
JOB_IDS="$JOB_IDS $id2"
wait_finished "$id2" 20
st="$("$JOBS/status.sh" "$id2" 2>/dev/null)"
printf '%s\n' "$st" | grep -q '^STATUS=FAILED$' && ok "failed job status recorded" || no "failed job status wrong: $st"
printf '%s\n' "$st" | grep -q '^EXIT_CODE=9$' && ok "failed job exit code 9 recorded" || no "failed job exit code wrong"
"$JOBS/logs.sh" "$id2" 2>/dev/null | grep -q FAIL_STDOUT && ok "failed job stdout retrievable" || no "failed job stdout missing"
"$JOBS/logs.sh" "$id2" --stderr 2>/dev/null | grep -q FAIL_STDERR && ok "failed job stderr retrievable" || no "failed job stderr missing"

# 3. Command metadata sanitization.
start_out="$("$JOBS/start.sh" --name verify-sanitize -- env API_TOKEN=supersecret-token-value-123 true 2>&1)"
id3="$(printf '%s\n' "$start_out" | extract_id)"
JOB_IDS="$JOB_IDS $id3"
wait_finished "$id3" 20
meta="$("$JOBS/status.sh" "$id3" 2>/dev/null)"
case "$meta" in
  *supersecret-token-value-123*) no "secret leaked into job metadata" ;;
  *\[REDACTED\]*) ok "secret redacted in job metadata" ;;
  *) no "redaction marker missing from metadata: $meta" ;;
esac

# 4. Stop only the selected project-owned job; another project job survives.
start_a="$("$JOBS/start.sh" --name verify-stop -- bash -c 'echo BEFORE_STOP; sleep 60' 2>&1)"
ida="$(printf '%s\n' "$start_a" | extract_id)"; JOB_IDS="$JOB_IDS $ida"
start_b="$("$JOBS/start.sh" --name verify-keep -- bash -c 'sleep 5; echo KEPT_ALIVE' 2>&1)"
idb="$(printf '%s\n' "$start_b" | extract_id)"; JOB_IDS="$JOB_IDS $idb"
sleep 1
"$JOBS/stop.sh" "$ida" >/dev/null 2>&1 || no "stop.sh failed"
st="$("$JOBS/status.sh" "$ida" 2>/dev/null)"
printf '%s\n' "$st" | grep -q '^STATUS=STOPPED$' && ok "selected job marked STOPPED" || no "selected job not stopped: $st"
printf '%s\n' "$st" | grep -q '^SESSION_ACTIVE=no$' && ok "stopped job session is gone" || no "stopped job session still active"
wait_finished "$idb" 20
stb="$("$JOBS/status.sh" "$idb" 2>/dev/null)"
printf '%s\n' "$stb" | grep -q '^STATUS=COMPLETED$' && ok "unselected project job unaffected" || no "unselected job impacted: $stb"
"$JOBS/logs.sh" "$idb" 2>/dev/null | grep -q KEPT_ALIVE && ok "unselected job produced its log" || no "unselected job output missing"

# 5. Invalid / unknown job identifiers are rejected.
if "$JOBS/status.sh" "not-a-job" >/dev/null 2>&1; then no "invalid job id accepted"; else ok "invalid job identifier rejected"; fi
if "$JOBS/stop.sh" "job-20260101T000000Z-ffffff" >/dev/null 2>&1; then no "unknown job id accepted"; else ok "unknown job identifier rejected"; fi
if "$JOBS/stop.sh" "job-20260101T000000Z-abcdef;touch /tmp/kl-pwned" >/dev/null 2>&1; then no "injection-style job id accepted"; else ok "injection-style job id rejected"; fi
if "$JOBS/status.sh" "" >/dev/null 2>&1; then no "empty job id accepted"; else ok "empty job identifier rejected"; fi

printf '\njob execution verification: %d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
