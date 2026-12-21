# KL-P00 Test Report (Sanitized Public)

- **Date:** 2026-12-21 (Asia/Kolkata)
- **Environment:** macOS (Apple Silicon) MacBook orchestration; staging VM jump
  host; remote Ubuntu 24.04.4 aarch64 NVIDIA GB10 workspace; local openrsync
  client with remote rsync 3.2.7.
- **Privacy:** No credentials, host identifiers, IP addresses, usernames or
  private paths are reproduced in this report. Private identifiers live only in
  ignored local configuration and private records.

## Suites executed

```bash
./scripts/infra/health-check.sh
bash tests/infra/verify_remote_exec.sh
bash tests/infra/verify_jobs.sh
bash tests/infra/verify_sync.sh
bash tests/infra/verify_git_workflow.sh
bash tests/infra/verify_config_and_privacy.sh
bash tests/infra/verify_kl_sec_001.sh
bash tests/infra/verify_end_to_end.sh
```

## Final sanitized results

| Suite | Checks passed | Failed | Result |
|---|---|---|---|
| `health-check.sh` | 10 checks (configured user/hostname, workspace, venv, tmux, rsync, git, GPU, disk, memory) | 0 | PASS |
| `verify_remote_exec.sh` | 14 | 0 | PASS |
| `verify_jobs.sh` | 22 | 0 | PASS |
| `verify_sync.sh` | 25 | 0 | PASS |
| `verify_git_workflow.sh` | 15 | 0 | PASS |
| `verify_config_and_privacy.sh` | 22 | 0 | PASS |
| `verify_kl_sec_001.sh` | 11 | 0 | PASS |
| `verify_end_to_end.sh` | all 6 suites + 2 hygiene checks | 0 | PASS |

## Component test coverage

### KL-P00.06 remote execution (14/14)
Create/edit remote temp file; execute remote test script with stdout, stderr and
exit code `7`; invalid command `127`; missing remote directory `200`; transport
failure `255` before execution; remote venv activation; per-file upload/download
with path traversal rejected; own temp cleanup.

### KL-P00.07 persistent jobs (22/22)
Job starts in detached tmux and remains RUNNING after initiating SSH command
returns; completes with recorded exit `0`, end time, logs, Git commit metadata;
failing job records `FAILED` + exit `9` + stdout/stderr; secret argument redacted
to `[REDACTED]`; stopping selected job leaves another project job unaffected;
invalid/unknown/injection-style/empty job ids rejected; cleanup performed. Only
lightweight CPU jobs used.

### KL-P00.08 synchronization (25/25)
Isolated remote/local trees: dry-run preview lists allowed files and excludes
credentials, datasets, models, caches, `.git`, `.venv`; dry-run modifies nothing;
approved transfer copies allowed files only; checksum manifest verifies and
detects tamper; logs record completion; local uncommitted conflict exits `3`
without overwrite; clean update applies; local-only file preserved (no delete);
transport failure and missing remote source produce clear errors.

### KL-P00.09 Git workflow (15/15)
Isolated remote commit transferred via bundle into isolated local repo; shared
ancestry preserved with baseline `914a1db`; review shows commit and diffstat;
integration refuses without `--yes`, succeeds fast-forward with `--yes`;
divergence detected (exit `3`) and integration refused; ignore rules verified on
remote workspace; no GitHub remote/push in remote/test repos.

### Configuration and privacy (22/22)
- Local config file exists with mode 600; template has all required placeholders.
- Local configuration loads and feeds shared helpers.
- Missing config exits `78` with clear message and template hint.
- Unknown key, missing required key, relative remote directory and unreplaced
  placeholders are rejected with meaningful errors.
- Environment overrides take precedence over file values.
- Private config paths ignored by Git and absent from tracked files; private
  audits, reports and bundle backups ignored; public audit remains trackable.
- Isolated sync transfers public file and excludes local config, private config,
  private audit, private directory and bundle backup.
- Health check passes with configured expected identity; wrong configured
  hostname and wrong configured user are rejected.
- Public history sanitization: baseline `914a1db` is an ancestor of HEAD; every
  tracked file in HEAD scanned; every unpublished commit's author/committer
  metadata and messages scanned (GitHub noreply email enforced); every unique
  historical blob across unpublished commits scanned; zero private-identifier or
  secret-pattern hits; no suspicious artifact paths.

## Failure-handling coverage

| Test | Result |
|---|---|
| Invalid remote command | PASS (exit 127) |
| Nonzero process exit code | PASS (script 7; job 9) |
| Missing remote directory | PASS (exit 200) |
| Invalid job identifier | PASS |
| Failed sync (transport/missing source) | PASS (exit 255 / nonzero) |
| Local file conflict | PASS (exit 3, no overwrite) |
| Divergent Git history | PASS (exit 3, integration refused) |
| Missing/invalid local configuration | PASS (exit 78, clear message) |
| Wrong configured hostname/user | PASS (health check fails) |

## KL-SEC-001 compliance verification (11/11)

- Policy KL-SEC-001 registered in `AGENTS.md`, `docs/DECISIONS.md` (D-013) and
  infrastructure documentation including `docs/infrastructure/SECURITY_POLICY.md`.
- Required policy clauses verified present in AGENTS/DECISIONS/SECURITY_POLICY.
- `ssh -G` reports `forwardagent no` for both configured project aliases.
- Project SSH/SCP helpers explicitly pass `-o ForwardAgent=no`.
- Remote command environment has `SSH_AUTH_SOCK` unset.
- Remote workspace has zero Git remotes and no GitHub/Git credential stores,
  token environment variables or credential helper.
- GitHub remote configured only on MacBook; project scripts contain no GitHub
  authentication or push commands; GitHub CLI authentication available on MacBook.
- KL-SEC-001 compliance is required during P00 closure and every subsequent
  phase verification via `tests/infra/verify_kl_sec_001.sh` (included in E2E).

## Security remediation verification

- Original unpublished P00 history backed up privately outside repo (bundle,
  original detailed audit, private record; modes 700/600). Not published.
- Unpublished P00 history rewritten from baseline `914a1db`; published baseline
  unchanged; no force-push; original history objects pruned locally/remote after
  rewrite while private backups remain outside repo.
- Complete scan of reachable history from proposed publication refs (`main`,
  `kl-p00-complete`) excluding published baseline: zero sensitive hits.
- Only `main` and annotated tag `kl-p00-complete` pushed from MacBook; no backup
  refs or bundles published.

## Cleanup confirmation

All temporary test artifacts created by tests (isolated remote test dirs, test
job dirs, local temp dirs, temp bundles, logs) were removed. End-to-end hygiene
confirmed no leftover project tmux sessions or remote test directories.
