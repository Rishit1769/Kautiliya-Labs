# Troubleshooting and Recovery

## Quick diagnostics

```bash
ssh -O check "$(sed -n 's/^KAUTILIYA_STAGING_ALIAS=//p' configs/local.env)"
ssh -O check "$(sed -n 's/^KAUTILIYA_REMOTE_HOST=//p' configs/local.env)"
./scripts/infra/health-check.sh
```

`health-check.sh` checks the configured expected remote user and hostname,
workspace presence, `.venv`, tmux, rsync, Git branch/commit, GPU query, disk and
memory. Non-zero exit means a check failed.

## Configuration errors (exit 78)

- `local configuration file not found`: copy `configs/kautiliya.env.example` to
  `configs/local.env`, fill real environment values, `chmod 600`.
- `unknown key`, `missing required setting`, `invalid value`, `placeholder`:
  fix the reported key; see `docs/infrastructure/REMOTE_WORKFLOW.md` for rules.
- The same `configs/local.env` must exist in the remote workspace for remote
  health checks. It is excluded from sync; copy it securely via your private
  channel, never commit it.

## "SSH transport failure" / exit 255

**Cause:** ControlMaster socket missing/expired (8-hour persist), network change,
or master broken. Local key auth may not be authorized, so a fresh interactive
password prompt is needed.

**Recovery (owner, interactive terminal):**

```bash
./scripts/infra/connect.sh
```

Enter passwords at the prompts. The script re-checks both masters and prints
remote identity. Never put passwords in scripts or config.

To force a fresh session if a master is wedged (use configured aliases):

```bash
ssh -O exit "<remote-alias>"
ssh -O exit "<staging-alias>"
./scripts/infra/connect.sh
```

## Remote exit codes

- `78`: local configuration missing/invalid (see above).
- `200` from `remote-exec.sh`: remote working directory missing; check `--cwd`
  relative to the configured workspace.
- `127`: remote command not found; ensure tools/paths exist (`.venv/bin/activate`
  via `--source` for venv tools; CUDA toolkit bin may not be on default `PATH`).
- `255`: transport failure or remote command genuinely returning 255.

## Jobs

- `status.sh <id>` shows metadata + `SESSION_ACTIVE`; `logs.sh <id> --stderr` for errors.
- Job stuck `RUNNING` with `SESSION_ACTIVE=no`: process/session disappeared;
  inspect logs. `stop.sh <id>` only kills exact `kl-<id>` session.
- `attach.sh` requires an interactive terminal; detach with `Ctrl-b d`.
- Do not kill unrelated tmux sessions or processes; only project-owned `kl-*` jobs.

## Synchronization

- Exit `3` with "local conflicts detected": local files that rsync would update
  have uncommitted changes (or non-Git destination already has differing files).
  Review with `git status`, commit/stash, or coordinate; the script modifies
  nothing. There is no auto-overwrite flag by design.
- Exit `255`: SSH transport unavailable; run `connect.sh`.
- Checksum verify failure: compare manifest `logs/sync/*.sha256` and local file;
  re-run approved sync if appropriate. Do not ignore mismatches.
- Missing remote directory error: check `--source` path and remote workspace.
- Sync uses no `--delete`; local-only files remain by design.
- Private configuration, private audits and bundle backups are excluded by
  `scripts/sync/exclude.txt`; never remove those exclusions.

## Git workflow

- `fetch-remote.sh` exit `2`: unrelated histories — do not merge; verify
  repository origin manually with owner.
- `fetch-remote.sh` exit `3` / `review-remote.sh` divergence warning: local and
  remote branches both have unique commits. Resolve manually with owner; this
  tooling never auto-merges or force-pushes.
- `integrate-remote.sh` refuses: must be on target branch, clean tree, and
  remote ref must be fast-forwardable. Use `--yes` only after reviewing.
- If local dirty changes exist before integration: commit them to a branch or
  stash (owner decides); do not discard work.

## SSH host-key warnings

Host keys are verified and stored locally. If a host-key mismatch warning
appears, stop and verify with the infrastructure owner; do not disable host-key
checking. Host-key details and backups are private and not published.

## Staging VM

Only a jump host; no project files or configuration changes belong there.
Commands run through the configured remote alias directly from the MacBook.

## Resource warnings on shared host

Check `nvidia-smi`, `free -h`, `df -h` before heavy work. Unified memory means
`nvidia-smi` total is N/A and available memory is dynamic. Never terminate other
users' processes; require owner approval for installations or system changes.

## KL-SEC-001 compliance failures

If `tests/infra/verify_kl_sec_001.sh` fails, publication and phase verification
are blocked. Check: `ForwardAgent no` in project SSH aliases and
`-o ForwardAgent=no` in scripts; remote `SSH_AUTH_SOCK` unset; no GitHub remote,
GitHub CLI credential config, `.git-credentials`, `.netrc` or token environment
variables on the remote workspace; policy registered in `AGENTS.md`,
`docs/DECISIONS.md`, `docs/infrastructure/SECURITY_POLICY.md` and guides. Stop
and report any violation to the owner. Full policy: `SECURITY_POLICY.md`.

## Publication security check failures

Run `bash tests/infra/verify_end_to_end.sh`. If public history sanitization or
private-exclusion checks fail, do not publish. Inspect the reported file/commit
category (values are intentionally not printed by the test). Private backups
must stay outside the repository and out of Git refs.
