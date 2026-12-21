#!/usr/bin/env bash
# Configuration loading, privacy exclusion and public-history sanitization tests.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
# shellcheck source=../../scripts/lib/common.sh
. "$REPO_ROOT/scripts/lib/common.sh"

PASS=0; FAIL=0
ok() { PASS=$((PASS + 1)); printf 'PASS %s\n' "$*"; }
no() { FAIL=$((FAIL + 1)); printf 'FAIL %s\n' "$*"; }

LOADER="$REPO_ROOT/scripts/lib/config.sh"
TEMPLATE="$REPO_ROOT/configs/kautiliya.env.example"
LOCAL_CFG="$REPO_ROOT/configs/local.env"
DENYLIST="${KAUTILIYA_PRIVATE_DENYLIST:-$REPO_ROOT/configs/private/denylist.txt}"
EXEC="$REPO_ROOT/scripts/infra/remote-exec.sh"
TMP="$(mktemp -d)"
RID=""
DEST=""
LOGDIR=""
cleanup() {
  rm -rf "$TMP"
  [ -n "$DEST" ] && rm -rf "$DEST"
  [ -n "$LOGDIR" ] && rm -rf "$LOGDIR"
  if [ -n "$RID" ]; then "$EXEC" -- rm -rf "$RID" >/dev/null 2>&1 || true; fi
}
trap cleanup EXIT

file_mode() {
  stat -f '%Lp' "$1" 2>/dev/null || stat -c '%a' "$1"
}

# 1. Local configuration file exists with restrictive permissions.
if [ -f "$LOCAL_CFG" ] && [ "$(file_mode "$LOCAL_CFG")" = "600" ]; then
  ok "local configuration file exists with mode 600"
else
  no "local configuration missing or permissions not 600"
fi

# 2. Template contains all required placeholders and is tracked (not ignored).
tpl_ok=1
for key in KAUTILIYA_STAGING_ALIAS KAUTILIYA_REMOTE_HOST KAUTILIYA_REMOTE_DIR KAUTILIYA_EXPECTED_REMOTE_USER KAUTILIYA_EXPECTED_REMOTE_HOSTNAME; do
  grep -q "^${key}=" "$TEMPLATE" || tpl_ok=0
done
grep -q '<' "$TEMPLATE" || tpl_ok=0
if [ "$tpl_ok" -eq 1 ] && ! git -C "$REPO_ROOT" check-ignore -q --no-index configs/kautiliya.env.example; then
  ok "sanitized configuration template contains required placeholders"
else
  no "configuration template incomplete or unexpectedly ignored"
fi

# 3. Local configuration loads and feeds shared helpers.
cfg_out="$(bash -c '. "$1"; kl_load_local_config "$2"; printf "%s|%s|%s|%s|%s" "$KAUTILIYA_REMOTE_HOST" "$KAUTILIYA_REMOTE_DIR" "$KAUTILIYA_STAGING_ALIAS" "$KAUTILIYA_EXPECTED_REMOTE_USER" "$KAUTILIYA_EXPECTED_REMOTE_HOSTNAME"' _ "$LOADER" "$REPO_ROOT" 2>"$TMP/load.err")"; rc=$?
common_out="$(bash -c '. "$1/scripts/lib/common.sh"; printf "%s|%s|%s|%s|%s" "$KL_REMOTE_HOST" "$KL_REMOTE_DIR" "$KL_STAGING_ALIAS" "$KAUTILIYA_EXPECTED_REMOTE_USER" "$KAUTILIYA_EXPECTED_REMOTE_HOSTNAME"' _ "$REPO_ROOT" 2>"$TMP/common.err")"; rc2=$?
if [ "$rc" -eq 0 ] && [ "$rc2" -eq 0 ] && [ -n "$cfg_out" ] && [ "$cfg_out" = "$common_out" ]; then
  ok "local configuration loads and feeds shared helpers"
else
  no "local configuration loading failed: $(cat "$TMP/load.err" "$TMP/common.err")"
fi

# Helper to write a synthetic valid config into a path.
write_cfg() {
  cat > "$1" <<'EOF'
KAUTILIYA_STAGING_ALIAS=test-staging
KAUTILIYA_REMOTE_HOST=test-remote
KAUTILIYA_REMOTE_DIR=/srv/test-workspace
KAUTILIYA_EXPECTED_REMOTE_USER=testuser
KAUTILIYA_EXPECTED_REMOTE_HOSTNAME=testhost
EOF
}

# 4. Missing configuration handling.
out="$(env -u KAUTILIYA_STAGING_ALIAS -u KAUTILIYA_REMOTE_HOST -u KAUTILIYA_REMOTE_DIR -u KAUTILIYA_EXPECTED_REMOTE_USER -u KAUTILIYA_EXPECTED_REMOTE_HOSTNAME KAUTILIYA_CONFIG_FILE="$TMP/missing.env" bash -c '. "$1"; kl_load_local_config "$2"' _ "$LOADER" "$TMP" 2>&1)"; rc=$?
if [ "$rc" -eq 78 ] && printf '%s\n' "$out" | grep -q "local configuration file not found" && printf '%s\n' "$out" | grep -q "kautiliya.env.example"; then
  ok "missing configuration fails clearly (exit 78)"
else
  no "missing configuration handling incorrect (exit $rc)"
fi

# 5. Unknown key rejected.
write_cfg "$TMP/unknown.env"; printf 'UNKNOWN_KEY=value\n' >> "$TMP/unknown.env"
out="$(env -u KAUTILIYA_STAGING_ALIAS -u KAUTILIYA_REMOTE_HOST -u KAUTILIYA_REMOTE_DIR -u KAUTILIYA_EXPECTED_REMOTE_USER -u KAUTILIYA_EXPECTED_REMOTE_HOSTNAME KAUTILIYA_CONFIG_FILE="$TMP/unknown.env" bash -c '. "$1"; kl_load_local_config "$2"' _ "$LOADER" "$TMP" 2>&1)"; rc=$?
if [ "$rc" -eq 78 ] && printf '%s\n' "$out" | grep -q "unknown key"; then ok "unknown configuration key rejected"; else no "unknown key not rejected"; fi

# 6. Missing required setting rejected.
cat > "$TMP/partial.env" <<'EOF'
KAUTILIYA_STAGING_ALIAS=test-staging
KAUTILIYA_REMOTE_HOST=test-remote
KAUTILIYA_REMOTE_DIR=/srv/test-workspace
KAUTILIYA_EXPECTED_REMOTE_USER=testuser
EOF
out="$(env -u KAUTILIYA_STAGING_ALIAS -u KAUTILIYA_REMOTE_HOST -u KAUTILIYA_REMOTE_DIR -u KAUTILIYA_EXPECTED_REMOTE_USER -u KAUTILIYA_EXPECTED_REMOTE_HOSTNAME KAUTILIYA_CONFIG_FILE="$TMP/partial.env" bash -c '. "$1"; kl_load_local_config "$2"' _ "$LOADER" "$TMP" 2>&1)"; rc=$?
if [ "$rc" -eq 78 ] && printf '%s\n' "$out" | grep -q "KAUTILIYA_EXPECTED_REMOTE_HOSTNAME"; then
  ok "missing required configuration setting rejected"
else
  no "missing required setting not rejected clearly (exit $rc)"
fi

# 7. Relative remote directory rejected.
write_cfg "$TMP/reldir.env"; sed -i '' 's#^KAUTILIYA_REMOTE_DIR=.*#KAUTILIYA_REMOTE_DIR=relative/workspace#' "$TMP/reldir.env" 2>/dev/null || sed -i 's#^KAUTILIYA_REMOTE_DIR=.*#KAUTILIYA_REMOTE_DIR=relative/workspace#' "$TMP/reldir.env"
out="$(env -u KAUTILIYA_STAGING_ALIAS -u KAUTILIYA_REMOTE_HOST -u KAUTILIYA_REMOTE_DIR -u KAUTILIYA_EXPECTED_REMOTE_USER -u KAUTILIYA_EXPECTED_REMOTE_HOSTNAME KAUTILIYA_CONFIG_FILE="$TMP/reldir.env" bash -c '. "$1"; kl_load_local_config "$2"' _ "$LOADER" "$TMP" 2>&1)"; rc=$?
if [ "$rc" -eq 78 ] && printf '%s\n' "$out" | grep -q "absolute path"; then ok "relative remote directory rejected"; else no "relative remote directory not rejected clearly"; fi

# 8. Unreplaced template placeholders rejected.
out="$(env -u KAUTILIYA_STAGING_ALIAS -u KAUTILIYA_REMOTE_HOST -u KAUTILIYA_REMOTE_DIR -u KAUTILIYA_EXPECTED_REMOTE_USER -u KAUTILIYA_EXPECTED_REMOTE_HOSTNAME KAUTILIYA_CONFIG_FILE="$TEMPLATE" bash -c '. "$1"; kl_load_local_config "$2"' _ "$LOADER" "$TMP" 2>&1)"; rc=$?
if [ "$rc" -eq 78 ] && printf '%s\n' "$out" | grep -q "placeholder"; then ok "template placeholders rejected until replaced"; else no "placeholder validation failed (exit $rc)"; fi

# 9. Environment overrides take precedence over file values.
write_cfg "$TMP/clean.env"
override_out="$(env -u KAUTILIYA_STAGING_ALIAS -u KAUTILIYA_REMOTE_HOST -u KAUTILIYA_REMOTE_DIR -u KAUTILIYA_EXPECTED_REMOTE_USER -u KAUTILIYA_EXPECTED_REMOTE_HOSTNAME KAUTILIYA_CONFIG_FILE="$TMP/clean.env" KAUTILIYA_REMOTE_HOST=override-host bash -c '. "$1"; kl_load_local_config "$2"; printf "%s" "$KAUTILIYA_REMOTE_HOST"' _ "$LOADER" "$TMP" 2>"$TMP/override.err")"; rc=$?
if [ "$rc" -eq 0 ] && [ "$override_out" = "override-host" ]; then ok "environment override takes precedence over config file"; else no "environment override failed"; fi

# 10. Private configuration paths are ignored by Git.
ign_ok=1
for p in configs/local.env configs/dev.local.env configs/private/denylist.txt; do
  git -C "$REPO_ROOT" check-ignore -q --no-index "$p" || ign_ok=0
done
[ "$ign_ok" -eq 1 ] && ok "private configuration paths ignored by Git" || no "private configuration path not ignored"

# 11. Private configuration is not tracked.
tracked_out="$(git -C "$REPO_ROOT" ls-files | grep -E '(^|/)configs/(local\.env|.*\.local\.env|private/)' || true)"
[ -z "$tracked_out" ] && ok "private configuration is absent from tracked files" || no "private configuration is tracked: $tracked_out"

# 12. Private audits, reports and backups are ignored by Git.
priv_ok=1
for p in docs/infrastructure/GB10_AUDIT.private.md docs/infrastructure/private/notes.md reports/private-report.private.md private/notes.txt backups/history.bundle; do
  git -C "$REPO_ROOT" check-ignore -q --no-index "$p" || priv_ok=0
done
[ "$priv_ok" -eq 1 ] && ok "private audits, reports and bundle backups ignored by Git" || no "private audit/report/backup path not ignored"
git -C "$REPO_ROOT" check-ignore -q --no-index docs/infrastructure/GB10_AUDIT.md && no "public audit unexpectedly ignored" || ok "public infrastructure audit remains trackable"

# 13. Isolated sync excludes private configuration, private audit and backups.
RID="$("$EXEC" -- mktemp -d runs/privacy-test.XXXXXX)" || { echo "cannot create remote privacy temp dir"; exit 1; }
RSRC="$KL_REMOTE_DIR/$RID"
DEST="$(mktemp -d)"; LOGDIR="$(mktemp -d)"
"$EXEC" -- bash -c '
set -e
root="$1"
mkdir -p "$root/docs/infrastructure/private" "$root/configs/private"
printf "public\n" > "$root/docs/public.md"
printf "SECRET_ACTUAL=1\n" > "$root/configs/local.env"
printf "private\n" > "$root/configs/private/denylist.txt"
printf "private audit\n" > "$root/docs/infrastructure/GB10_AUDIT.private.md"
printf "private\n" > "$root/docs/infrastructure/private/notes.md"
printf "bundle\n" > "$root/history.bundle"
' _ "$RSRC" || no "could not prepare remote privacy sync fixture"
if "$REPO_ROOT/scripts/sync/pull-approved.sh" --source "$RSRC" --dest "$DEST" --log-dir "$LOGDIR" --yes >/dev/null 2>&1; then
  [ -f "$DEST/docs/public.md" ] && ok "approved public file transfers in isolated sync" || no "public file missing after sync"
  leak=""
  for f in configs/local.env configs/private/denylist.txt docs/infrastructure/GB10_AUDIT.private.md docs/infrastructure/private/notes.md history.bundle; do
    [ -e "$DEST/$f" ] && leak="$leak $f"
  done
  [ -z "$leak" ] && ok "sync excludes private configuration, private audit and backups" || no "sync leaked private paths:$leak"
else
  no "isolated private sync test failed"
fi

# 14. Parameterized hostname/user verification through the configured health check.
if "$REPO_ROOT/scripts/infra/health-check.sh" >"$TMP/health.out" 2>&1 && grep -q "hostname matches configured expectation" "$TMP/health.out"; then
  ok "health check passes with configured expected identity"
else
  no "health check failed with configured identity: $(tail -3 "$TMP/health.out")"
fi
out="$("$EXEC" -- env KAUTILIYA_EXPECTED_REMOTE_HOSTNAME=wrong-expected-host bash scripts/infra/_remote_health.sh 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s\n' "$out" | grep -q "FAIL hostname does not match configured expectation"; then
  ok "wrong configured hostname is rejected by health check"
else
  no "configured hostname validation did not reject wrong value"
fi
out="$("$EXEC" -- env KAUTILIYA_EXPECTED_REMOTE_USER=wrong-expected-user bash scripts/infra/_remote_health.sh 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s\n' "$out" | grep -q "FAIL user does not match configured expectation"; then
  ok "wrong configured user is rejected by health check"
else
  no "configured user validation did not reject wrong value"
fi

# 15. Public history sanitization scan (files, commit metadata, historical blobs).
scan_out="$(python3 - "$REPO_ROOT" "$DENYLIST" "914a1db7490bc028d6e323834d468cea9e49fc32" <<'PY'
import subprocess, sys, re, os
repo, denylist_path, base = sys.argv[1], sys.argv[2], sys.argv[3]

def git(*args):
    return subprocess.check_output(['git','-C',repo]+list(args))

deny=[]
if os.path.isfile(denylist_path):
    for line in open(denylist_path, encoding='utf-8', errors='ignore'):
        p=line.strip()
        if p and not p.startswith('#'):
            deny.append(p.casefold())

secret_patterns = [
 ('private-key', re.compile('BEGIN ' + r'(?:OPENSSH|RSA|EC|DSA|PGP) PRIVATE KEY')),
 ('github-token', re.compile(r'gh[pousr]_[A-Za-z0-9]{20,}')),
 ('aws-access-key', re.compile(r'AKIA[0-9A-Z]{16}')),
 ('secret-assignment', re.compile(r"(?i)\b(?:password|passwd|secret|api[_-]?key|access[_-]?token|auth[_-]?token)\s*[:=]\s*[\"']?[A-Za-z0-9_@!#$%^&*+/=-]{6,}")),
]
suspicious_path = re.compile(r'(^|/)(\._|\.DS_Store|__pycache__|\.venv|venv|\.env|id_rsa|id_ed25519)|\.(pyc|pyo|log|tmp|swp|pem|key|bundle|safetensors|ckpt|pt|pth|gguf|onnx|bin)$')

def scan_text(label, text):
    hits=[]
    folded=text.casefold()
    for p in deny:
        if p in folded:
            hits.append((label, 'private-identifier'))
            break
    for name, rx in secret_patterns:
        if rx.search(text):
            hits.append((label, name))
    return hits

def emit(name, ok, detail):
    print(f"RESULT\t{name}\t{'PASS' if ok else 'FAIL'}\t{detail}")

# ancestry
try:
    subprocess.check_call(['git','-C',repo,'merge-base','--is-ancestor',base,'HEAD'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    emit('ancestry', True, f'baseline {base[:7]} is an ancestor of HEAD')
except Exception:
    emit('ancestry', False, 'baseline is not an ancestor of HEAD')

# current tree files
files = git('ls-tree','-r','--name-only','HEAD').decode().splitlines()
hits=[]; scanned=0
for path in files:
    if suspicious_path.search(path):
        hits.append((path,'suspicious-artifact'))
    data = git('show', f'HEAD:{path}')
    scanned += 1
    text = data.decode('utf-8', errors='ignore')
    hits.extend(scan_text(path, text))
emit('tree_files', not hits, f'{scanned} tracked files scanned; {len(hits)} hit(s)' + ('' if not hits else ': ' + ', '.join(f'{p}[{c}]' for p,c in hits[:5])))

# commit metadata and messages (unpublished commits only)
commits = git('rev-list','--reverse',f'{base}..HEAD').decode().splitlines()
meta_hits=[]; msg_hits=[]
for c in commits:
    meta = git('show','-s','--format=%an%n%ae%n%cn%n%ce', c).decode().strip().splitlines()
    an = meta[0] if len(meta)>0 else ''
    ae = meta[1] if len(meta)>1 else ''
    cn = meta[2] if len(meta)>2 else ''
    ce = meta[3] if len(meta)>3 else ''
    for label, val in [('author-name',an),('author-email',ae),('committer-name',cn),('committer-email',ce)]:
        folded=val.casefold()
        if any(p in folded for p in deny): meta_hits.append((c[:7], label, 'private-identifier'))
        if label.endswith('email') and not val.endswith('@users.noreply.github.com'):
            meta_hits.append((c[:7], label, 'non-noreply-email'))
        for name, rx in secret_patterns:
            if rx.search(val): meta_hits.append((c[:7], label, name))
    msg = git('show','-s','--format=%B', c).decode('utf-8', errors='ignore')
    if any(p in msg.casefold() for p in deny): msg_hits.append((c[:7],'private-identifier'))
    for name, rx in secret_patterns:
        if rx.search(msg): msg_hits.append((c[:7], name))
allmeta = meta_hits + msg_hits
if allmeta:
    detail = f"{len(commits)} unpublished commits scanned; {len(allmeta)} hit(s): " + ', '.join(f'{c}[{k}]' for c,k,_ in allmeta[:5])
else:
    detail = f"{len(commits)} unpublished commits scanned; 0 hit(s)"
emit('commit_metadata', bool(commits) and not allmeta, detail)

# historical blobs across all unpublished commits
seen=set(); blob_hits=[]; path_hits=set(); commit_count=0
for c in commits:
    commit_count += 1
    entries = git('ls-tree','-r','-z',c).split(b'\0')
    for ent in entries:
        if not ent: continue
        head, path = ent.split(b'\t',1)
        meta = head.decode().split()
        mode, typ, sha = meta[0], meta[1], meta[2]
        p = path.decode('utf-8', errors='ignore')
        if suspicious_path.search(p): path_hits.add(p)
        if sha in seen: continue
        seen.add(sha)
        if typ != 'blob': continue
        try: data = git('cat-file','blob',sha)
        except Exception: continue
        text = data.decode('utf-8', errors='ignore')
        for hit in scan_text(p, text):
            blob_hits.append((c[:7], hit[0], hit[1]))
allblob = blob_hits + [(c,p,'suspicious-artifact') for p in sorted(path_hits) for c in ['history']]
emit('history_blobs', bool(commits) and not allblob, f'{len(seen)} unique blobs across {commit_count} commits scanned; {len(allblob)} hit(s)' + ('' if not allblob else ': ' + ', '.join(f'{p}[{k}]' for _,p,k in allblob[:5])))
PY
)"; rc=$?
if [ "$rc" -ne 0 ] || [ -z "$scan_out" ]; then
  no "public history sanitization scan failed to run"
else
  while IFS=$'\t' read -r tag name status detail; do
    [ "$tag" = "RESULT" ] || continue
    if [ "$status" = "PASS" ]; then ok "public history sanitization ($name): $detail"; else no "public history sanitization ($name): $detail"; fi
  done <<< "$scan_out"
fi

printf '\nconfiguration and privacy verification: %d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
