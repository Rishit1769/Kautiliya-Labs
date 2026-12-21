#!/usr/bin/env bash
# KL-P00.09 verification — Git workflow, ancestry, divergence, ignore rules.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
. "$REPO_ROOT/scripts/lib/common.sh"

MAIN_WS="$KL_REMOTE_DIR"
PASS=0; FAIL=0
ok() { PASS=$((PASS + 1)); printf 'PASS %s\n' "$*"; }
no() { FAIL=$((FAIL + 1)); printf 'FAIL %s\n' "$*"; }

GIT_SCRIPTS="$REPO_ROOT/scripts/git"
EXEC="$REPO_ROOT/scripts/infra/remote-exec.sh"
LTMP="$(mktemp -d)"
RID=""
cleanup() {
  rm -rf "$LTMP"
  if [ -n "$RID" ]; then "$EXEC" -- rm -rf "$RID" >/dev/null 2>&1 || true; fi
}
trap cleanup EXIT

# --- Local isolated repo seeded from the shared main history ---
LREPO="$LTMP/local-repo"
git init -q "$LREPO"
git -C "$LREPO" config user.name "Kautiliya Test"
git -C "$LREPO" config user.email "test@example.invalid"
git -C "$LREPO" fetch -q "$REPO_ROOT" refs/heads/main:refs/remotes/seed/main
git -C "$LREPO" checkout -q -b main refs/remotes/seed/main
git -C "$LREPO" update-ref -d refs/remotes/seed/main
base_commit="$(git -C "$LREPO" rev-parse main)"

# --- Remote isolated repo seeded from the same history ---
RID="$("$EXEC" -- mktemp -d runs/git-test.XXXXXX)" || { echo "cannot create remote temp dir"; exit 1; }
RREPO="$MAIN_WS/$RID/repo"
"$EXEC" -- bash -c '
set -e
repo="$1"
main_src="$2"
git init -q "$repo"
git -C "$repo" config user.name "Kautiliya Test"
git -C "$repo" config user.email "test@example.invalid"
git -C "$repo" fetch -q "$main_src" refs/heads/main:refs/remotes/seed/main
git -C "$repo" checkout -q -b main refs/remotes/seed/main
git -C "$repo" update-ref -d refs/remotes/seed/main
git -C "$repo" checkout -q -b p00-test
printf "isolated remote test commit\n" > "$repo/transfer_test.txt"
git -C "$repo" add transfer_test.txt
git -C "$repo" commit -q -m "test: isolated remote commit for history transfer"
' _ "$RREPO" "$MAIN_WS" || { echo "failed to prepare remote test repo"; exit 1; }
remote_commit="$("$EXEC" -- git -C "$RREPO" rev-parse p00-test)"

g_fetch() { KAUTILIYA_LOCAL_REPO="$LREPO" KAUTILIYA_REMOTE_DIR="$RREPO" "$GIT_SCRIPTS/fetch-remote.sh" "$@"; }
g_review() { KAUTILIYA_LOCAL_REPO="$LREPO" KAUTILIYA_REMOTE_DIR="$RREPO" "$GIT_SCRIPTS/review-remote.sh" "$@"; }
g_integrate() { KAUTILIYA_LOCAL_REPO="$LREPO" KAUTILIYA_REMOTE_DIR="$RREPO" "$GIT_SCRIPTS/integrate-remote.sh" "$@"; }

# 1. Transfer remote commit via bundle.
out="$(g_fetch p00-test 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && ok "remote commit bundle fetched" || no "fetch-remote failed ($rc): $out"
[ "$(git -C "$LREPO" rev-parse refs/remotes/gb10/p00-test 2>/dev/null)" = "$remote_commit" ] \
  && ok "transferred commit matches remote commit" || no "fetched ref does not match remote commit"
[ "$(git -C "$LREPO" merge-base main refs/remotes/gb10/p00-test)" = "$base_commit" ] \
  && ok "shared ancestry preserved (merge-base = $base_commit)" || no "shared ancestry not preserved"

# 2. Create matching local branch and fetch again: fast-forward available.
git -C "$LREPO" checkout -q -b p00-test main
out="$(g_fetch p00-test 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q "FAST_FORWARD_AVAILABLE" \
  && ok "fast-forward integration detected" || no "fast-forward detection failed: $out"
review="$(g_review p00-test 2>&1)"
printf '%s\n' "$review" | grep -q "isolated remote commit for history transfer" \
  && ok "transferred commit reviewable" || no "review missing commit: $review"
printf '%s\n' "$review" | grep -q "transfer_test.txt" \
  && ok "review shows changed files" || no "review missing diffstat"

# 3. Integration requires explicit --yes.
if g_integrate p00-test >/dev/null 2>&1; then
  no "integration proceeded without --yes"
else
  ok "integration without --yes refused"
fi
if g_integrate p00-test --yes >/dev/null 2>&1 \
   && [ -f "$LREPO/transfer_test.txt" ]; then
  ok "clean fast-forward integration succeeded with --yes"
else
  no "clean integration failed"
fi

# 4. Divergence detection: local commit + new remote commit.
printf "local divergent\n" > "$LREPO/local_only.txt"
git -C "$LREPO" add local_only.txt
git -C "$LREPO" commit -q -m "local: divergent local commit"
"$EXEC" -- bash -c '
set -e
repo="$1"
printf "remote second commit\n" >> "$repo/transfer_test.txt"
git -C "$repo" add transfer_test.txt
git -C "$repo" commit -q -m "test: second remote commit"
' _ "$RREPO" || no "could not add remote divergent commit"
out="$(g_fetch p00-test 2>&1)"; rc=$?
[ "$rc" -eq 3 ] && printf '%s\n' "$out" | grep -q "DIVERGED" \
  && ok "divergent histories detected (exit 3)" || no "divergence not detected (rc=$rc): $out"
if g_integrate p00-test --yes >/dev/null 2>&1; then
  no "integration proceeded on divergent branch"
else
  ok "divergent integration refused"
fi

# 5. Ignore rules on the real remote workspace (checked on GB10): excluded artifacts untracked.
ignored_paths="models/base/test.safetensors models/checkpoints/c.pt models/exports/m.gguf datasets/raw/x.csv datasets/processed/y.csv .env .env.prod id_ed25519 .venv/lib/x runs/job/log logs/run.log experiments/e1/metrics.json __pycache__/x.pyc test.log"
missing_ignore="$("$EXEC" -- bash -c 'missing=""; for p in $1; do git check-ignore -q --no-index "$p" || missing="$missing $p"; done; printf "%s" "$missing"' _ "$ignored_paths" 2>/dev/null)"
[ -z "$missing_ignore" ] && ok "all excluded artifact paths are ignored on GB10" || no "not ignored on GB10:$missing_ignore"
tracked_ignored="$("$EXEC" -- bash -c 'bad=""; for p in $1; do git check-ignore -q --no-index "$p" && bad="$bad $p"; done; printf "%s" "$bad"' _ "README.md scripts/infra/remote-exec.sh scripts/jobs/_remote_jobs.sh .gitignore" 2>/dev/null)"
[ -z "$tracked_ignored" ] && ok "source/script paths are not ignored" || no "tracked paths ignored on GB10:$tracked_ignored"

# 6. No GitHub remotes or pushes on GB10 or isolated test repos.
remote_remotes="$("$EXEC" -- git remote 2>/dev/null)"
[ -z "$remote_remotes" ] && ok "GB10 workspace has no GitHub remote configured" || no "GB10 workspace unexpectedly has a remote: $remote_remotes"
test_remote_remotes="$("$EXEC" -- git -C "$RREPO" remote 2>/dev/null)"
[ -z "$test_remote_remotes" ] && ok "isolated remote test repo has no remote" || no "isolated remote test repo has unexpected remote"
grep -R --line-number -E 'git[[:space:]]+push' "$REPO_ROOT/scripts" >/dev/null 2>&1 && no "found git push in scripts" || ok "no script executes git push"

printf '\ngit workflow verification: %d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
