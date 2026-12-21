#!/usr/bin/env bash
# Review incoming remote commits before integration. Read-only.
# Usage: review-remote.sh <branch>
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/../lib/common.sh"
require_cmd git
LOCAL_REPO="${KAUTILIYA_LOCAL_REPO:-$(cd "$SCRIPT_DIR/../.." && pwd)}"

[ $# -eq 1 ] || die "usage: review-remote.sh <branch>"
branch="$1"
case "$branch" in -*) die "invalid branch name: $branch" ;; esac
[[ "$branch" =~ ^[A-Za-z0-9][A-Za-z0-9._/-]*$ ]] || die "invalid branch name: $branch"

remote_ref="refs/remotes/gb10/$branch"
git -C "$LOCAL_REPO" show-ref --verify --quiet "$remote_ref" \
  || die "remote ref not found: $remote_ref (run fetch-remote.sh $branch first)"

if git -C "$LOCAL_REPO" show-ref --verify --quiet "refs/heads/$branch"; then
  local_ref="refs/heads/$branch"
  if ! git -C "$LOCAL_REPO" merge-base "$local_ref" "$remote_ref" >/dev/null 2>&1; then
    die "unrelated histories between $local_ref and $remote_ref"
  fi
  ahead="$(git -C "$LOCAL_REPO" rev-list --count "$local_ref..$remote_ref")"
  behind="$(git -C "$LOCAL_REPO" rev-list --count "$remote_ref..$local_ref")"
  if [ "$ahead" -gt 0 ] && [ "$behind" -gt 0 ]; then
    printf 'WARNING: DIVERGED (local %s, remote %s). Do not integrate without owner resolution.\n' "$behind" "$ahead" >&2
  fi
  if [ "$ahead" -eq 0 ]; then
    info "No incoming commits on $remote_ref relative to $local_ref."
    exit 0
  fi
  git -C "$LOCAL_REPO" log --stat --decorate --format='commit %h%nAuthor: %an <%ae>%nDate:   %ad%n%n    %s%n' "$local_ref..$remote_ref"
  printf '\n--- diffstat ---\n'
  git -C "$LOCAL_REPO" diff --stat "$local_ref...$remote_ref"
else
  info "Local branch '$branch' not present; showing latest remote commits:"
  git -C "$LOCAL_REPO" log --stat --decorate -10 "$remote_ref"
fi
