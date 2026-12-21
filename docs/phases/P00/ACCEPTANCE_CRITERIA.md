# KL-P00 Acceptance Criteria

Status: **APPROVED — COMPLETED — PUBLISHED**

| Milestone | Acceptance criterion | Evidence | Status |
|---|---|---|---|
| P00.01 | Repository root, branch, remote, history, status, GitHub connectivity verified; no recreation/modification | `PROGRESS.md` P00.01 record; baseline `914a1db` | Pass |
| P00.02 | Git username/email/local config/auth mechanism verified without secrets | `PROGRESS.md` P00.02 | Pass |
| P00.03 | Staging reachable via configured alias; remote reachable via one command/alias; ProxyJump works; identity matches; existing SSH unaffected; non-interactive verified | `SSH_SETUP.md`; `connect.sh`; health check; ControlMaster checks | Pass |
| P00.04 | Audit report with capabilities, gaps, limitations, unverified info; private details excluded | `docs/infrastructure/GB10_AUDIT.md` (sanitized public); private original preserved | Pass |
| P00.05 | User-owned remote workspace; shared Git history via bundle; required structure; comprehensive `.gitignore` verified; lightweight venv with existing tools | Remote workspace; baseline ancestry; `.venv` Python 3.12.3; ignore/privacy tests | Pass |
| P00.06 | Remote command execution, remote file create/edit, remote script/test output, failing command reported, cleanup; transport vs remote failure separated | `verify_remote_exec.sh` 14/14 | Pass |
| P00.07 | Named persistent background job; metadata; list/status/logs/attach/stop; survives disconnect; success & failing jobs; only project jobs affected | `verify_jobs.sh` 22/22 | Pass |
| P00.08 | Isolated tests: approved transfer, exclusions, dry-run unmodified, checksum integrity, conflicts not overwritten, no unapproved files; private config/audit excluded | `verify_sync.sh` 25/25; `verify_config_and_privacy.sh` private exclusion | Pass |
| P00.09 | Local commits remote; shared history; isolated test commit transferred/reviewed; divergence detected; excluded artifacts untracked; no GitHub push from remote; sanitized history | `verify_git_workflow.sh` 15/15; `verify_config_and_privacy.sh` history scan 22/22 | Pass |
| P00.10 | Full harmless integration test across all components incl. failure handling and cleanup; report produced | `TEST_REPORT.md`; `verify_end_to_end.sh` all suites + hygiene PASS | Pass |

## Global safety and security acceptance

- No training, weight/dataset downloads, architecture work, sudo, installs, or staging VM modifications.
- Credentials never written to repository, config, logs, or metadata; no private keys copied.
- Strict host-key verification preserved; no force pushes; baseline history untouched.
- Private infrastructure metadata removed from all unpublished commits/files before publication; local config ignored and excluded; private backups/audit outside repo and unpublished.
- KL-SEC-001 permanent policy registered and verified: no GitHub authentication/credentials on GB10; SSH agent forwarding disabled (`ForwardAgent no`, `-o ForwardAgent=no`); all GitHub auth/publication exclusively on MacBook; compliance check `verify_kl_sec_001.sh` required in P00 closure and every subsequent phase verification.
- Only sanitized `main` and annotated tag `kl-p00-complete` published; `phase/P00` retained; P01 not started.
