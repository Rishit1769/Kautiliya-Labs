#!/usr/bin/env bash
# Fast-forward the current local branch to refs/remotes/gb10/<branch>.
# Requires explicit --yes. Refuses dirty trees, divergence, and non-ff; never pushes.
# Usage: integrate-remote.sh <branch> --yes
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/../lib/common.sh"
require_cmd git
LOCAL_REPO="${KAUTILIYA_LOCAL_REPO:-$(cd "$SCRIPT_DIR/../.." && pwd)}"

[ $# -ge 1 ] || die "usage: integrate-remote.sh <branch> --yes"
branch="$1"; shift
APPROVED="no"
while [ $# -gt 0 ]; do
  case "$1" in
    --yes) APPROVED="yes"; shift ;;
    -h|--help) echo "Usage: integrate-remote.sh <branch> --yes"; exit 0 ;;
    *) die "unknown option: $1" ;;
  esac
done
case "$branch" in -*) die "invalid branch name: $branch" ;; esac
[[ "$branch" =~ ^[A-Za-z0-9][A-Za-z0-9._/-]*$ ]] || die "invalid branch name: $branch"

[ "$APPROVED" = "yes" ] || die "explicit approval required: re-run with --yes after reviewing with review-remote.sh $branch"

current="$(git -C "$LOCAL_REPO" symbolic-ref --quiet --short HEAD 2>/dev/null || true)"
[ "$current" = "$branch" ] || die "current local branch is '${current:-detached HEAD}', not '$branch'"

if [ -n "$(git -C "$LOCAL_REPO" status --porcelain)" ]; then
  die "local working tree has uncommitted changes; commit or stash them first"
fi

remote_ref="refs/remotes/gb10/$branch"
git -C "$LOCAL_REPO" show-ref --verify --quiet "$remote_ref" \
  || die "remote ref not found: $remote_ref (run fetch-remote.sh $branch first)"

if ! git -C "$LOCAL_REPO" merge-base --is-ancestor HEAD "$remote_ref"; then
  die "refusing integration: local $branch has diverged from $remote_ref; resolve manually with owner approval"
fi

git -C "$LOCAL_REPO" merge --ff-only "$remote_ref"
info "Integrated $remote_ref into local '$branch' via fast-forward. Nothing was pushed."
