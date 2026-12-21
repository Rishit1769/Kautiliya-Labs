#!/usr/bin/env bash
# Verify local file integrity against a recorded SHA-256 manifest.
# Usage: verify.sh [--manifest FILE] [--dest LOCAL_DIR] [--log-dir DIR]
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_sync_lib.sh
. "$SCRIPT_DIR/_sync_lib.sh"
require_cmd shasum

DEST="$REPO_ROOT"
LOG_DIR="$REPO_ROOT/logs/sync"
MANIFEST=""
while [ $# -gt 0 ]; do
  case "$1" in
    --manifest) [ $# -ge 2 ] || die "--manifest requires a value"; MANIFEST="$2"; shift 2 ;;
    --manifest=*) MANIFEST="${1#*=}"; shift ;;
    --dest) [ $# -ge 2 ] || die "--dest requires a value"; DEST="$2"; shift 2 ;;
    --dest=*) DEST="${1#*=}"; shift ;;
    --log-dir) [ $# -ge 2 ] || die "--log-dir requires a value"; LOG_DIR="$2"; shift 2 ;;
    --log-dir=*) LOG_DIR="${1#*=}"; shift ;;
    -h|--help) echo "Usage: verify.sh [--manifest FILE] [--dest LOCAL_DIR] [--log-dir DIR]"; exit 0 ;;
    *) die "unknown option: $1" ;;
  esac
done

if [ -z "$MANIFEST" ]; then
  MANIFEST="$(ls -t "$LOG_DIR"/sync-*.sha256 2>/dev/null | head -n 1 || true)"
  [ -n "$MANIFEST" ] || die "no checksum manifest found in $LOG_DIR"
fi
[ -f "$MANIFEST" ] || die "manifest not found: $MANIFEST"

checked=0
failed=0
while IFS= read -r line; do
  [ -n "$line" ] || continue
  expected="${line%% *}"
  rel="${line#*  }"
  if [ "$rel" = "$line" ]; then
    printf 'FAIL malformed manifest line: %s\n' "$line" >&2
    failed=$((failed + 1))
    continue
  fi
  file="$DEST/$rel"
  if [ ! -f "$file" ]; then
    printf 'FAIL missing: %s\n' "$rel"
    failed=$((failed + 1))
    continue
  fi
  actual="$(shasum -a 256 -- "$file" | awk '{print $1}')"
  checked=$((checked + 1))
  if [ "$actual" = "$expected" ]; then
    printf 'OK   %s\n' "$rel"
  else
    printf 'FAIL checksum mismatch: %s\n' "$rel"
    failed=$((failed + 1))
  fi
done < "$MANIFEST"

printf 'Verified %d file(s), %d failure(s) using %s\n' "$checked" "$failed" "$MANIFEST"
[ "$failed" -eq 0 ]
