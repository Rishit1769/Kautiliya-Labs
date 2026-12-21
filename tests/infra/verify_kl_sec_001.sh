#!/usr/bin/env bash
# KL-SEC-001 compliance verification.
# Permanent non-negotiable policy: no GitHub authentication/credentials on GB10;
# SSH agent forwarding disabled for project connections; GitHub auth/publication
# exclusively on the MacBook.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
# shellcheck source=../../scripts/lib/common.sh
. "$REPO_ROOT/scripts/lib/common.sh"

PASS=0; FAIL=0
ok() { PASS=$((PASS + 1)); printf 'PASS %s\n' "$*"; }
no() { FAIL=$((FAIL + 1)); printf 'FAIL %s\n' "$*"; }

# 1. Policy registered in AGENTS.md, DECISIONS.md and infrastructure documentation.
missing=""
for f in AGENTS.md docs/DECISIONS.md docs/infrastructure/SECURITY_POLICY.md \
         docs/infrastructure/SSH_SETUP.md docs/infrastructure/GIT_WORKFLOW.md \
         docs/infrastructure/STORAGE_POLICY.md docs/infrastructure/REMOTE_WORKFLOW.md \
         docs/infrastructure/TROUBLESHOOTING.md docs/ARCHITECTURE.md; do
  grep -q 'KL-SEC-001' "$REPO_ROOT/$f" || missing="$missing $f"
done
[ -z "$missing" ] && ok "KL-SEC-001 registered in AGENTS.md, DECISIONS.md and infrastructure docs" || no "KL-SEC-001 missing from:$missing"

# 2. Required policy clauses present in key registrations.
clauses="Never authenticate personal GitHub accounts|Never transfer|ForwardAgent no|exclusively on the|all current and future"
for f in AGENTS.md docs/DECISIONS.md docs/infrastructure/SECURITY_POLICY.md; do
  miss=""
  flat="$(tr '\n' ' ' < "$REPO_ROOT/$f")"
  IFS='|' read -ra arr <<< "$clauses"
  for c in "${arr[@]}"; do
    printf '%s' "$flat" | grep -Fq "$c" || miss="$miss [$c]"
  done
  if [ -z "$miss" ]; then ok "KL-SEC-001 clauses present in $f"; else no "$f missing policy clauses:$miss"; fi
done

# 3. Effective SSH configuration disables agent forwarding for both project aliases.
fa_bad=""
for alias in "$KL_STAGING_ALIAS" "$KL_REMOTE_HOST"; do
  fa="$(ssh -G "$alias" 2>/dev/null | awk '$1=="forwardagent"{print $2}' | head -n 1)"
  [ "$fa" = "no" ] || fa_bad="$fa_bad $alias=${fa:-unset}"
done
[ -z "$fa_bad" ] && ok "ssh -G reports forwardagent no for staging and remote project aliases" || no "agent forwarding not disabled:$fa_bad"

# 4. Project scripts explicitly pass ForwardAgent=no on direct SSH/SCP invocations.
script_missing=""
for f in scripts/lib/common.sh scripts/infra/connect.sh scripts/jobs/attach.sh scripts/sync/_sync_lib.sh scripts/git/fetch-remote.sh; do
  grep -q 'ForwardAgent=no' "$REPO_ROOT/$f" || script_missing="$script_missing $f"
done
[ -z "$script_missing" ] && ok "project SSH/SCP helpers explicitly pass -o ForwardAgent=no" || no "missing explicit ForwardAgent=no in:$script_missing"

# 5. Remote command environment receives no forwarded agent socket.
sock="$(ssh_batch "$KL_REMOTE_HOST" 'if [ -n "${SSH_AUTH_SOCK:-}" ]; then printf "set"; else printf "unset"; fi' 2>/dev/null)"
[ "$sock" = "unset" ] && ok "remote command environment has SSH_AUTH_SOCK unset" || no "remote SSH_AUTH_SOCK is not unset (got '$sock')"

# 6. Remote workspace has zero Git remotes (GitHub remotes exist only on MacBook).
remote_remotes="$(ssh_batch "$KL_REMOTE_HOST" "git -C $(shq "$KL_REMOTE_DIR") remote" 2>/dev/null)"
[ -z "$remote_remotes" ] && ok "remote workspace has zero Git remotes" || no "remote workspace has unexpected remotes"

# 7. Remote workspace has no GitHub CLI credential store, Git credential store or token env.
remote_check="$(ssh_batch "$KL_REMOTE_HOST" "cd $(shq "$KL_REMOTE_DIR") && bad=0; for p in \"\$HOME/.config/gh/hosts.yml\" \"\$HOME/.git-credentials\" \"\$HOME/.netrc\"; do [ -e \"\$p\" ] && bad=1; done; [ -n \"\${GH_TOKEN:-}\${GITHUB_TOKEN:-}\" ] && bad=2; [ -n \"\$(git config --get credential.helper 2>/dev/null || true)\" ] && bad=3; printf '%s' \"\$bad\"" 2>/dev/null)"
[ "$remote_check" = "0" ] && ok "remote workspace has no GitHub/Git credential stores, tokens or credential helper" || no "remote credential isolation check failed (code $remote_check)"

# 8. Remote repository config has no GitHub URL and no GitHub CLI authentication command in scripts.
if git -C "$REPO_ROOT" remote get-url origin >/dev/null 2>&1 && ! grep -RInE 'gh auth login|git push|GITHUB_TOKEN=' "$REPO_ROOT/scripts" >/dev/null 2>&1; then
  ok "GitHub remote configured only on MacBook; project scripts contain no GitHub auth/push commands"
else
  no "GitHub authentication/publication boundary check failed"
fi

# 9. GitHub authentication CLI is used only on MacBook (gh auth status is checked
#    locally; remote has no gh credential config as verified above).
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  ok "GitHub CLI authentication available on MacBook only"
else
  no "MacBook GitHub CLI authentication unavailable"
fi

printf '\nKL-SEC-001 compliance verification: %d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
