#!/usr/bin/env bash
# KL-P00.08 verification — synchronization pipeline tests in isolated temp trees.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
. "$REPO_ROOT/scripts/lib/common.sh"

PASS=0; FAIL=0
ok() { PASS=$((PASS + 1)); printf 'PASS %s\n' "$*"; }
no() { FAIL=$((FAIL + 1)); printf 'FAIL %s\n' "$*"; }

SYNC="$REPO_ROOT/scripts/sync"
EXEC="$REPO_ROOT/scripts/infra/remote-exec.sh"
RID=""
DEST=""
LOGDIR=""
cleanup() {
  if [ -n "$RID" ]; then "$EXEC" -- rm -rf "$RID" >/dev/null 2>&1 || true; fi
  [ -n "$DEST" ] && rm -rf "$DEST"
  [ -n "$LOGDIR" ] && rm -rf "$LOGDIR"
}
trap cleanup EXIT

RID="$("$EXEC" -- mktemp -d runs/sync-test.XXXXXX)" || { echo "cannot create remote temp dir"; exit 1; }
RSRC="$KL_REMOTE_DIR/$RID"
DEST="$(mktemp -d)"
LOGDIR="$(mktemp -d)"

# Isolated remote source tree with allowed and excluded artifacts.
"$EXEC" -- bash -c '
set -e
root="$1"
mkdir -p "$root"/src "$root"/docs "$root"/datasets/manifests "$root"/datasets/raw "$root"/datasets/processed \
  "$root"/models/base "$root"/models/checkpoints "$root"/models/exports "$root"/reports "$root"/.git \
  "$root"/.venv "$root"/.ssh "$root"/__pycache__ "$root"/runs/job "$root"/logs "$root"/experiments/exp1 "$root"/nested/.ssh
printf "print(\"allowed\")\n" > "$root/src/app.py"
printf "# Guide\n" > "$root/docs/guide.md"
printf "{\"dataset\":\"manifest\"}\n" > "$root/datasets/manifests/ds.json"
printf "# Benchmark\n" > "$root/reports/bench.md"
printf "REMOTE_GIT_SECRET_MARKER\n" > "$root/.git/config"
printf "SECRET_ENV=1\n" > "$root/.env"
printf "SECRET_ENV_LOCAL=1\n" > "$root/.env.local"
printf "PRIVATE KEY\n" > "$root/secrets.pem"
printf "SSH KEY\n" > "$root/id_ed25519"
printf "SSH KEY\n" > "$root/id_rsa"
printf "VENV\n" > "$root/.venv/pyvenv.cfg"
printf "WEIGHTS\n" > "$root/models/base/model.safetensors"
printf "CKPT\n" > "$root/models/checkpoints/ckpt.pt"
printf "GGUF\n" > "$root/models/exports/model.gguf"
printf "RAW\n" > "$root/datasets/raw/train.csv"
printf "PROCESSED\n" > "$root/datasets/processed/clean.csv"
printf "RUN\n" > "$root/runs/job/log.txt"
printf "LOG\n" > "$root/logs/run.log"
printf "PYC\n" > "$root/__pycache__/x.pyc"
printf "METRICS\n" > "$root/experiments/exp1/metrics.json"
printf "SSH\n" > "$root/nested/.ssh/config"
' _ "$RSRC" || { echo "failed to create remote test tree"; exit 1; }

git -C "$DEST" init -q
git -C "$DEST" config user.name "Kautiliya Test"
git -C "$DEST" config user.email "test@example.invalid"
git -C "$DEST" commit -q --allow-empty -m "baseline"

# 1. Dry-run preview does not modify local files and respects exclusions.
preview="$("$SYNC/preview.sh" --source "$RSRC" --dest "$DEST" 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && ok "preview dry-run succeeds" || no "preview failed: $preview"
if printf '%s\n' "$preview" | grep -q "src/app.py"; then ok "preview lists allowed file"; else no "preview missing allowed file"; fi
leaked_preview="$(printf '%s\n' "$preview" | grep -E '(\.env|secrets\.pem|id_ed25519|model\.safetensors|train\.csv|__pycache__|metrics\.json|\.venv|/\.git)' || true)"
[ -z "$leaked_preview" ] && ok "preview excludes credentials, datasets, models, caches, .git and .venv" || no "preview leaked excluded paths: $leaked_preview"
local_files_before="$(find "$DEST" -path "$DEST/.git" -prune -o -type f -print | wc -l | tr -d ' ')"
[ "$local_files_before" -eq 0 ] && ok "dry-run did not modify local destination" || no "dry-run modified local destination"

# 2. Approved transfer (explicit --yes) copies allowed files only.
if "$SYNC/pull-approved.sh" --source "$RSRC" --dest "$DEST" --log-dir "$LOGDIR" --yes >/dev/null 2>"$LOGDIR/err1"; then
  ok "approved synchronization succeeds"
else
  no "approved synchronization failed: $(cat "$LOGDIR/err1")"
fi
for f in src/app.py docs/guide.md datasets/manifests/ds.json reports/bench.md; do
  [ -f "$DEST/$f" ] && ok "transferred: $f" || no "missing transferred file: $f"
done
for f in .env .env.local secrets.pem id_ed25519 id_rsa .venv/pyvenv.cfg models/base/model.safetensors \
         models/checkpoints/ckpt.pt models/exports/model.gguf datasets/raw/train.csv \
         datasets/processed/clean.csv runs/job/log.txt logs/run.log __pycache__/x.pyc \
         experiments/exp1/metrics.json nested/.ssh/config; do
  [ ! -e "$DEST/$f" ] || no "excluded file was transferred: $f"
done
ok "excluded artifacts were not transferred"
grep -q "REMOTE_GIT_SECRET_MARKER" "$DEST/.git/config" 2>/dev/null && no "remote .git content leaked" || ok "remote .git directory not synchronized"
[ -f "$DEST/.git/HEAD" ] && ok "local .git directory preserved" || no "local .git was damaged"

# 3. Manifest and checksum verification.
manifest="$(ls -t "$LOGDIR"/sync-*.sha256 | head -n 1)"
if "$SYNC/verify.sh" --manifest "$manifest" --dest "$DEST" >/dev/null 2>&1; then ok "checksum manifest verifies all transferred files"; else no "checksum verification failed"; fi
cp "$DEST/docs/guide.md" "$LOGDIR/guide.backup"
printf "TAMPERED\n" > "$DEST/docs/guide.md"
if "$SYNC/verify.sh" --manifest "$manifest" --dest "$DEST" >/dev/null 2>&1; then
  no "checksum verification did not detect tampering"
else
  ok "checksum verification detects tampered file"
fi
cp "$LOGDIR/guide.backup" "$DEST/docs/guide.md"
grep -q '^status=COMPLETED$' "$LOGDIR"/sync-*.log && ok "transfer log records completion" || no "transfer log missing completion status"

# 4. Baseline commit; local extra file is never deleted.
git -C "$DEST" add -A
git -C "$DEST" commit -q -m "baseline synced files"
printf "LOCAL EXTRA\n" > "$DEST/src/local_extra.py"

# 5. Local conflict detection: refuse to overwrite uncommitted local changes.
printf "LOCAL UNCOMMITTED CHANGE\n" > "$DEST/src/app.py"
"$EXEC" -- bash -c 'printf "REMOTE UPDATE\n" > "$1"' _ "$RSRC/src/app.py"
out="$("$SYNC/pull-approved.sh" --source "$RSRC" --dest "$DEST" --log-dir "$LOGDIR" --yes 2>&1)"; rc=$?
[ "$rc" -eq 3 ] && ok "conflict detected with exit 3" || no "expected conflict exit 3, got $rc: $out"
printf '%s\n' "$out" | grep -q "local conflicts detected" && ok "conflict message shown" || no "conflict message missing"
[ "$(cat "$DEST/src/app.py")" = "LOCAL UNCOMMITTED CHANGE" ] && ok "local uncommitted change was not overwritten" || no "local change overwritten"

# 6. After local change is discarded, clean update applies and local extra survives.
git -C "$DEST" checkout -- src/app.py
if "$SYNC/pull-approved.sh" --source "$RSRC" --dest "$DEST" --log-dir "$LOGDIR" --yes >/dev/null 2>&1; then
  ok "clean update applied"
else
  no "clean update failed"
fi
[ "$(cat "$DEST/src/app.py")" = "REMOTE UPDATE" ] && ok "remote update received" || no "remote update missing"
[ -f "$DEST/src/local_extra.py" ] && ok "local-only file not deleted (no --delete)" || no "local-only file was deleted"
manifest2="$(ls -t "$LOGDIR"/sync-*.sha256 | head -n 1)"
if "$SYNC/verify.sh" --manifest "$manifest2" --dest "$DEST" >/dev/null 2>&1; then ok "updated file checksum verifies"; else no "updated checksum verification failed"; fi

# 7. Failure handling: unreachable host and missing remote directory.
KAUTILIYA_REMOTE_HOST=kautiliya-does-not-exist "$SYNC/preview.sh" --source "$RSRC" --dest "$DEST" >/dev/null 2>"$LOGDIR/transport.err"; rc=$?
[ "$rc" -eq 255 ] && grep -q "SSH transport failure" "$LOGDIR/transport.err" && ok "sync transport failure detected (exit 255)" || no "sync transport failure handling wrong (exit $rc)"
if "$SYNC/pull-approved.sh" --source "/nonexistent-kl-src" --dest "$DEST" --log-dir "$LOGDIR" --yes >/dev/null 2>"$LOGDIR/missing.err"; then
  no "missing remote directory unexpectedly succeeded"
else
  ok "failed synchronization reports error (missing remote directory)"
fi
grep -qiE "failed|change directory|No such file" "$LOGDIR/missing.err" && ok "failure message is meaningful" || no "failure message unclear: $(cat "$LOGDIR/missing.err")"

printf '\nsync verification: %d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
