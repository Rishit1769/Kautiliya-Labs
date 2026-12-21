#!/usr/bin/env bash
# KL-P00.06 verification — remote execution capability tests.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
# shellcheck source=../../scripts/lib/common.sh
. "$REPO_ROOT/scripts/lib/common.sh"

PASS=0; FAIL=0
ok() { PASS=$((PASS + 1)); printf 'PASS %s\n' "$*"; }
no() { FAIL=$((FAIL + 1)); printf 'FAIL %s\n' "$*"; }
check_eq() { if [ "$2" = "$3" ]; then ok "$1"; else no "$1 (expected '$3', got '$2')"; fi; }

EXEC="$REPO_ROOT/scripts/infra/remote-exec.sh"
TMP="$(mktemp -d)"
RID=""
cleanup() {
  rm -rf "$TMP"
  if [ -n "$RID" ]; then
    "$EXEC" -- rm -rf "$RID" >/dev/null 2>&1 || true
  fi
}
trap cleanup EXIT

if RID="$("$EXEC" -- mktemp -d runs/remote-exec-test.XXXXXX 2>"$TMP/init.err")"; then
  ok "remote temp directory created: $RID"
else
  no "could not create remote temp directory: $(cat "$TMP/init.err")"; exit 1
fi

# 1. Create a file remotely and read it back.
"$EXEC" -- bash -c 'printf "alpha\n" > "$1"' _ "$RID/note.txt" || no "create remote file failed"
content="$("$EXEC" -- cat "$RID/note.txt" 2>/dev/null)"
check_eq "remote file created and read" "$content" "alpha"

# 2. Edit the file remotely.
"$EXEC" -- bash -c 'printf "beta\n" >> "$1"' _ "$RID/note.txt" || no "edit remote file failed"
content="$("$EXEC" -- cat "$RID/note.txt" 2>/dev/null)"
check_eq "remote file edited" "$content" "$(printf 'alpha\nbeta')"

# 3. Execute a remote script: stdout, stderr, exit code preservation.
"$EXEC" -- bash -c 'printf "#!/usr/bin/env bash\necho SCRIPT_STDOUT\necho SCRIPT_STDERR >&2\nexit 7\n" > "$1"; chmod +x "$1"' _ "$RID/test.sh" || no "create remote test script failed"
out="$("$EXEC" -- "$KL_REMOTE_DIR/$RID/test.sh" 2>"$TMP/script.err")"; rc=$?
check_eq "remote script exit code preserved" "$rc" "7"
check_eq "remote script stdout captured" "$out" "SCRIPT_STDOUT"
check_eq "remote script stderr captured" "$(cat "$TMP/script.err")" "SCRIPT_STDERR"

# 4. Deliberately failing command (invalid command -> 127).
out="$("$EXEC" -- kautiliya-definitely-not-a-command 2>"$TMP/invalid.err")"; rc=$?
if [ "$rc" -ne 0 ]; then ok "invalid remote command returns nonzero ($rc)"; else no "invalid remote command returned 0"; fi
if grep -qi "not found" "$TMP/invalid.err"; then ok "invalid remote command reported on stderr"; else no "invalid remote command stderr missing"; fi

# 5. Missing remote directory.
"$EXEC" --cwd "$RID/does-not-exist" -- pwd >/dev/null 2>"$TMP/missing.err"; rc=$?
if [ "$rc" -ne 0 ] && grep -q "remote directory not found" "$TMP/missing.err"; then
  ok "missing remote directory reported clearly (exit $rc)"
else
  no "missing remote directory not reported clearly (exit $rc)"
fi

# 6. Transport failure detected separately (exit 255) before any remote execution.
KAUTILIYA_REMOTE_HOST=kautiliya-does-not-exist "$EXEC" -- true >/dev/null 2>"$TMP/transport.err"; rc=$?
if [ "$rc" -eq 255 ] && grep -q "SSH transport failure" "$TMP/transport.err"; then
  ok "SSH transport failure detected (exit 255)"
else
  no "transport failure handling incorrect (exit $rc: $(cat "$TMP/transport.err"))"
fi

# 7. Remote environment activation via --source.
venv="$("$EXEC" --source .venv/bin/activate -- bash -c 'printf "%s" "${VIRTUAL_ENV:-}"' 2>"$TMP/venv.err")"
case "$venv" in
  */kautiliya-labs/.venv) ok "remote venv activation works ($venv)" ;;
  *) no "remote venv activation failed: '$venv' $(cat "$TMP/venv.err")" ;;
esac

# 8. Individual file transfer with spaces in names.
printf 'payload-from-macbook\n' > "$TMP/local file.txt"
if "$REPO_ROOT/scripts/infra/remote-put.sh" "$TMP/local file.txt" "$RID/put file.txt" >/dev/null 2>"$TMP/put.err"; then
  ct="$("$EXEC" -- cat "$RID/put file.txt" 2>/dev/null)"
  check_eq "remote-put transfers file" "$ct" "payload-from-macbook"
else
  no "remote-put failed: $(cat "$TMP/put.err")"
fi
"$EXEC" -- bash -c 'printf "edited-remotely\n" > "$1"' _ "$RID/put file.txt"
if "$REPO_ROOT/scripts/infra/remote-get.sh" "$RID/put file.txt" "$TMP/got.txt" >/dev/null 2>"$TMP/get.err"; then
  check_eq "remote-get retrieves edited file" "$(cat "$TMP/got.txt")" "edited-remotely"
else
  no "remote-get failed: $(cat "$TMP/get.err")"
fi

# 9. Safety: remote-put rejects path traversal.
if "$REPO_ROOT/scripts/infra/remote-put.sh" "$TMP/local file.txt" "../escape.txt" >/dev/null 2>&1; then
  no "remote-put accepted path traversal"
else
  ok "remote-put rejects path traversal"
fi

printf '\nremote-exec verification: %d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
