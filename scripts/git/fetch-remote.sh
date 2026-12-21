#!/usr/bin/env bash
# KL-P00.09 — transfer a remote GB10 branch to the MacBook via a Git bundle.
# Fetches into refs/remotes/gb10/<branch>; never merges or pushes.
# Detects unrelated histories and divergence (exit 3).
# Usage: fetch-remote.sh <branch>
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/../lib/common.sh"
require_cmd git
require_cmd ssh
LOCAL_REPO="${KAUTILIYA_LOCAL_REPO:-$(cd "$SCRIPT_DIR/../.." && pwd)}"

[ $# -eq 1 ] || die "usage: fetch-remote.sh <branch>"
branch="$1"
case "$branch" in
  -*) die "invalid branch name: $branch" ;;
esac
[[ "$branch" =~ ^[A-Za-z0-9][A-Za-z0-9._/-]*$ ]] && [[ "$branch" != *..* ]] && [[ "$branch" != *//* ]] \
  || die "invalid branch name: $branch"

ssh_batch "$KL_REMOTE_HOST" true >/dev/null 2>&1 || transport_fail "cannot reach $KL_REMOTE_HOST; run ./scripts/infra/connect.sh"

tmpdir="$(mktemp -d)"
remote_bundle=""
cleanup() {
  rm -rf "$tmpdir"
  if [ -n "$remote_bundle" ]; then
    ssh_batch "$KL_REMOTE_HOST" "rm -f $(shq "$remote_bundle")" >/dev/null 2>&1 || true
  fi
}
trap cleanup EXIT

remote_bundle="$(ssh_batch "$KL_REMOTE_HOST" "mktemp /tmp/kl-bundle.XXXXXX")" || die "could not allocate remote bundle path"
ssh_batch "$KL_REMOTE_HOST" \
  "git -C $(shq "$KL_REMOTE_DIR") bundle create $(shq "$remote_bundle") refs/heads/$(printf '%s' "$branch")" >/dev/null \
  || die "remote branch not found or bundle creation failed: $branch"
scp -q -o BatchMode=yes -o ForwardAgent=no -o ConnectTimeout=15 "$KL_REMOTE_HOST:$remote_bundle" "$tmpdir/remote.bundle" \
  || die "failed to download remote bundle"

git -C "$LOCAL_REPO" fetch -q "$tmpdir/remote.bundle" "refs/heads/$branch:refs/remotes/gb10/$branch" \
  || die "git fetch from bundle failed (remote history may have diverged non-fast-forward)"

remote_ref="refs/remotes/gb10/$branch"
info "Fetched $branch -> $remote_ref ($(git -C "$LOCAL_REPO" rev-parse --short "$remote_ref"))"

if git -C "$LOCAL_REPO" show-ref --verify --quiet "refs/heads/$branch"; then
  local_ref="refs/heads/$branch"
  if ! git -C "$LOCAL_REPO" merge-base "$local_ref" "$remote_ref" >/dev/null 2>&1; then
    printf 'UNRELATED HISTORIES: local %s and remote %s share no ancestry\n' "$branch" "$branch" >&2
    exit 2
  fi
  ahead="$(git -C "$LOCAL_REPO" rev-list --count "$local_ref..$remote_ref")"
  behind="$(git -C "$LOCAL_REPO" rev-list --count "$remote_ref..$local_ref")"
  if [ "$ahead" -gt 0 ] && [ "$behind" -gt 0 ]; then
    printf 'DIVERGED: local %s has %s commit(s) not remote; remote has %s not local\n' "$branch" "$behind" "$ahead" >&2
    git -C "$LOCAL_REPO" log --oneline --left-right "$local_ref...$remote_ref" | head -20 >&2
    exit 3
  elif [ "$ahead" -gt 0 ]; then
    info "FAST_FORWARD_AVAILABLE: $ahead incoming commit(s)"
    git -C "$LOCAL_REPO" log --oneline "$local_ref..$remote_ref"
  elif [ "$behind" -gt 0 ]; then
    info "UP_TO_DATE: local $branch is $behind commit(s) ahead of GB10 $branch"
  else
    info "UP_TO_DATE"
  fi
else
  info "No local branch '$branch'. Review with: git -C \"$LOCAL_REPO\" log --stat $remote_ref"
  git -C "$LOCAL_REPO" log --oneline -5 "$remote_ref"
fi
