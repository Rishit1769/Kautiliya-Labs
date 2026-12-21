#!/usr/bin/env bash
# Remote-side job manager for Kautiliya Labs (runs on GB10).
# Subcommands: start, list, status, logs, stop
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
JOBS_DIR="${KAUTILIYA_JOBS_DIR:-$ROOT/runs/jobs}"
JOB_ID_RE='^job-[0-9]{8}T[0-9]{6}Z-[0-9a-f]{6}$'

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

valid_id() {
  [[ "$1" =~ $JOB_ID_RE ]] || die "invalid job identifier: $1"
}

job_dir() {
  printf '%s/%s' "$JOBS_DIR" "$1"
}

meta_get() {
  local dir="$1" key="$2"
  [ -f "$dir/metadata" ] || return 0
  sed -n "s/^${key}=//p" "$dir/metadata" | head -n 1
}

meta_set() {
  local dir="$1" key="$2" val="$3"
  val="$(printf '%s' "$val" | tr '\n' ' ')"
  local tmp="$dir/.metadata.tmp"
  if [ -f "$dir/metadata" ]; then
    grep -v "^${key}=" "$dir/metadata" > "$tmp" || true
  else
    : > "$tmp"
  fi
  printf '%s=%s\n' "$key" "$val" >> "$tmp"
  chmod 600 "$tmp"
  mv "$tmp" "$dir/metadata"
}

sanitize_cmd() {
  sed -E \
    -e 's#(://)[^/@[:space:]]+:[^/@[:space:]]+@#\1[REDACTED]@#g' \
    -e 's/([A-Za-z0-9_]*(PASSWORD|PASSWD|TOKEN|SECRET|API_KEY|ACCESS_KEY|PRIVATE_KEY)[A-Za-z0-9_]*=)[^[:space:]]+/\1[REDACTED]/g' \
    -e 's/(--(password|passwd|token|secret|api-key|access-key|PASSWORD|TOKEN|SECRET)[= ]+)[^[:space:]]+/\1[REDACTED]/g'
}

cmd_display() {
  local out="" a q
  for a in "$@"; do
    q="$(printf '%q' "$a")"
    if [ -z "$out" ]; then out="$q"; else out="$out $q"; fi
  done
  printf '%s' "$out" | sanitize_cmd
}

cmd_start() {
  local name="unnamed" cwd=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --name) [ $# -ge 2 ] || die "--name requires a value"; name="$2"; shift 2 ;;
      --name=*) name="${1#*=}"; shift ;;
      --cwd) [ $# -ge 2 ] || die "--cwd requires a value"; cwd="$2"; shift 2 ;;
      --cwd=*) cwd="${1#*=}"; shift ;;
      --) shift; break ;;
      -*) die "unknown start option: $1" ;;
      *) break ;;
    esac
  done
  [ $# -gt 0 ] || die "start requires a command after --"
  command -v tmux >/dev/null 2>&1 || die "tmux is not available on this host"

  local root_real cand cand_real
  root_real="$(cd "$ROOT" && pwd -P)"
  if [ -n "$cwd" ]; then
    case "$cwd" in
      /*) cand="$cwd" ;;
      *) cand="$ROOT/$cwd" ;;
    esac
  else
    cand="$ROOT"
  fi
  [ -d "$cand" ] || die "working directory not found: $cand"
  cand_real="$(cd "$cand" && pwd -P)"
  case "$cand_real/" in
    "$root_real/"*) ;;
    *) die "working directory must be inside workspace: $cand_real" ;;
  esac

  mkdir -p "$JOBS_DIR"
  local id dir session display git_commit
  id="job-$(date -u +%Y%m%dT%H%M%SZ)-$(od -An -N3 -tx1 /dev/urandom | tr -d ' \n')"
  dir="$JOBS_DIR/$id"
  mkdir -p "$dir"
  chmod 700 "$dir"

  {
    printf '#!/usr/bin/env bash\n'
    printf 'cd %q || exit 127\n' "$cand_real"
    printf 'exec'
    local a
    for a in "$@"; do printf ' %q' "$a"; done
    printf '\n'
  } > "$dir/run.sh"
  chmod 700 "$dir/run.sh"

  : > "$dir/stdout.log"
  : > "$dir/stderr.log"
  chmod 600 "$dir/stdout.log" "$dir/stderr.log"

  display="$(cmd_display "$@")"
  git_commit="$(git -C "$ROOT" rev-parse HEAD 2>/dev/null || printf 'unknown')"

  meta_set "$dir" JOB_ID "$id"
  meta_set "$dir" JOB_NAME "$name"
  meta_set "$dir" COMMAND "$display"
  meta_set "$dir" WORKDIR "$cand_real"
  meta_set "$dir" GIT_COMMIT "$git_commit"
  meta_set "$dir" START_TIME "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  meta_set "$dir" END_TIME ""
  meta_set "$dir" STATUS "RUNNING"
  meta_set "$dir" EXIT_CODE ""
  meta_set "$dir" STDOUT_LOG "$dir/stdout.log"
  meta_set "$dir" STDERR_LOG "$dir/stderr.log"

  session="kl-$id"
  local worker="$ROOT/scripts/jobs/_worker.sh"
  local tmux_cmd="bash $(printf '%q' "$worker") $(printf '%q' "$id")"
  tmux new-session -d -s "$session" -c "$ROOT" "$tmux_cmd" \
    || die "failed to start tmux session $session"

  printf 'JOB_ID=%s\n' "$id"
  printf 'JOB_NAME=%s\n' "$name"
  printf 'TMUX_SESSION=%s\n' "$session"
  printf 'STATUS=RUNNING\n'
  printf 'METADATA=%s\n' "$dir/metadata"
}

cmd_list() {
  if [ ! -d "$JOBS_DIR" ]; then
    printf 'No project jobs found.\n'
    return 0
  fi
  local found=0 dir id
  printf '%-34s %-24s %-10s %-5s %-20s %-20s\n' "JOB_ID" "NAME" "STATUS" "EXIT" "START" "END"
  for dir in "$JOBS_DIR"/job-*; do
    [ -d "$dir" ] || continue
    [ -f "$dir/metadata" ] || continue
    id="$(basename "$dir")"
    [[ "$id" =~ $JOB_ID_RE ]] || continue
    found=1
    printf '%-34s %-24s %-10s %-5s %-20s %-20s\n' \
      "$id" \
      "$(meta_get "$dir" JOB_NAME | cut -c1-24)" \
      "$(meta_get "$dir" STATUS)" \
      "$(meta_get "$dir" EXIT_CODE)" \
      "$(meta_get "$dir" START_TIME)" \
      "$(meta_get "$dir" END_TIME)"
  done
  [ "$found" -eq 1 ] || printf 'No project jobs found.\n'
}

cmd_status() {
  [ $# -eq 1 ] || die "usage: status <job_id>"
  valid_id "$1"
  local dir session_active="no"
  dir="$(job_dir "$1")"
  [ -f "$dir/metadata" ] || die "unknown job: $1"
  if tmux has-session -t "kl-$1" 2>/dev/null; then session_active="yes"; fi
  for key in JOB_ID JOB_NAME COMMAND WORKDIR GIT_COMMIT START_TIME END_TIME STATUS EXIT_CODE STDOUT_LOG STDERR_LOG; do
    printf '%s=%s\n' "$key" "$(meta_get "$dir" "$key")"
  done
  printf 'SESSION_ACTIVE=%s\n' "$session_active"
}

cmd_logs() {
  [ $# -ge 1 ] || die "usage: logs <job_id> [--stderr] [--lines N|all]"
  local id="$1"; shift
  valid_id "$id"
  local dir file="stdout.log" lines=""
  dir="$(job_dir "$id")"
  [ -f "$dir/metadata" ] || die "unknown job: $id"
  while [ $# -gt 0 ]; do
    case "$1" in
      --stderr) file="stderr.log"; shift ;;
      --stdout) file="stdout.log"; shift ;;
      --lines) [ $# -ge 2 ] || die "--lines requires a value"; lines="$2"; shift 2 ;;
      --lines=*) lines="${1#*=}"; shift ;;
      *) die "unknown logs option: $1" ;;
    esac
  done
  [ -f "$dir/$file" ] || die "log file not found for $id: $file"
  if [ -z "$lines" ] || [ "$lines" = "all" ]; then
    cat "$dir/$file"
  else
    case "$lines" in
      *[!0-9]*) die "--lines requires a non-negative integer or 'all'" ;;
    esac
    tail -n "$lines" "$dir/$file"
  fi
}

cmd_stop() {
  [ $# -eq 1 ] || die "usage: stop <job_id>"
  valid_id "$1"
  local dir session status
  dir="$(job_dir "$1")"
  [ -f "$dir/metadata" ] || die "unknown job: $1"
  session="kl-$1"
  status="$(meta_get "$dir" STATUS)"
  if tmux has-session -t "$session" 2>/dev/null; then
    tmux kill-session -t "$session" || die "failed to stop tmux session $session"
    meta_set "$dir" STATUS "STOPPED"
    meta_set "$dir" EXIT_CODE "STOPPED"
    meta_set "$dir" END_TIME "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    printf 'stopped %s (was %s)\n' "$1" "$status"
  else
    printf 'job %s is not running (status=%s)\n' "$1" "$status"
  fi
}

usage() {
  cat <<'EOF'
Usage: _remote_jobs.sh <start|list|status|logs|stop> [args]
EOF
}

cmd="${1:-}"
[ -n "$cmd" ] || { usage; exit 1; }
shift
case "$cmd" in
  start) cmd_start "$@" ;;
  list) cmd_list "$@" ;;
  status) cmd_status "$@" ;;
  logs) cmd_logs "$@" ;;
  stop) cmd_stop "$@" ;;
  -h|--help) usage ;;
  *) usage >&2; exit 1 ;;
esac
