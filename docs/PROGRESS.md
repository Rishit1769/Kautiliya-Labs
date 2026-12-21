# Progress — Kautiliya Labs (KL-P00 · KL-P01)

Last updated: 2026-12-21

## KL-P01 — Owner-Approved Research Phase Closure

**Phase status: KL-P01: APPROVED — COMPLETED** (owner-approved 2026-12-21;
local closure prepared; GitHub publication performed only from the MacBook and
verified in the final closure report).

| Milestone | Description | Status |
|---|---|---|
| KL-P01.01 | Research methodology and problem definition | Verified |
| KL-P01.02 | Comprehensive scientific literature review | Verified |
| KL-P01.03 | Existing model landscape analysis | Verified |
| KL-P01.04 | Historical Kautiliya experiment analysis | Verified (historical scores explicitly unverified) |
| KL-P01.05 | Dataset research and data strategy | Verified |
| KL-P01.06 | Training methodology comparative analysis | Verified |
| KL-P01.07 | Evaluation and benchmark research framework | Verified |
| KL-P01.08 | Preliminary hardware feasibility research | Verified (analytical only; no GB10 measurements) |
| KL-P01.09 | Research synthesis and recommendations | Verified |
| KL-P01.10 | Independent research audit and phase verification | Verified |

Owner-approved decisions on 2026-12-21:
- P01-D01 — Candidate shortlist with base/instruct comparison: **APPROVED WITH AMENDMENTS**
- P01-D02 — BF16 LoRA primary methodology: **APPROVED** (direction only; no training authorization)
- P01-D03 — License-audited dataset strategy: **APPROVED WITH AMENDMENTS** (no downloads/processing)
- P01-D04 — Evaluation framework with stricter gates: **APPROVED WITH AMENDMENTS**
- P01-D05 — Preferred model size constraint (~1.5B, max 2B): **APPROVED**
- P01-D06 — Sequential P02 validation scope (Gates A–E): **APPROVED WITH AMENDMENTS — planning only; P02 NOT authorized**

Closure verification and synchronization/publication details:
`research/P01/P01_VERIFICATION.md`, `research/P01/P01_FINAL_REPORT.md`. Fresh closure checks: 19/19 deliverables,
40/40 references traceable (36 arXiv URLs HTTP 200), 0 sensitive hits,
KL-SEC-001 11/11, config/privacy 22/22, infrastructure E2E 109 checks + hygiene 2/2.

**P02 status: NOT STARTED — AWAITING EXECUTION AUTHORIZATION.** No ML
dependencies installed, no models/datasets downloaded, no training or model
inference experiments performed.

---

## Milestone status

| Milestone | Description | Status |
|---|---|---|
| KL-P00.01 | GitHub repository initialization | Completed (verified, pre-existing) |
| KL-P00.02 | MacBook Git identity configuration | Completed (verified, pre-existing) |
| KL-P00.03 | Persistent SSH configuration | Verified |
| KL-P00.04 | GB10 infrastructure audit | Verified |
| KL-P00.05 | Remote workspace initialization | Verified |
| KL-P00.06 | OpenCode remote execution pipeline | Verified |
| KL-P00.07 | Persistent job execution setup | Verified |
| KL-P00.08 | GB10 to MacBook synchronization pipeline | Verified |
| KL-P00.09 | Git version-control workflow | Verified |
| KL-P00.10 | End-to-end pipeline verification | Verified |

**Phase status: KL-P00: APPROVED — COMPLETED — PUBLISHED**

Milestone completion: 10/10 verified. Owner approval received. Sanitized
`phase/P00` integrated into `main` via fast-forward only and tagged
`kl-p00-complete`; `main` and the tag published to GitHub from the MacBook.
`phase/P00` retained. P01 not started.

## Verification summary (final sanitized tree)

- `tests/infra/verify_remote_exec.sh` — 14 passed, 0 failed
- `tests/infra/verify_jobs.sh` — 22 passed, 0 failed
- `tests/infra/verify_sync.sh` — 25 passed, 0 failed
- `tests/infra/verify_git_workflow.sh` — 15 passed, 0 failed
- `tests/infra/verify_config_and_privacy.sh` — 22 passed, 0 failed
- `tests/infra/verify_kl_sec_001.sh` — 11 passed, 0 failed
- `tests/infra/verify_end_to_end.sh` — all 6 suites PASS, hygiene 2/2 PASS

Detailed evidence and commands: `docs/phases/P00/TEST_REPORT.md`.

## Milestone records (sanitized public summary)

### KL-P00.01 — Repository verification
- Read-only inspection; no changes. Verified repository root, branch, remote
  configuration, single baseline commit `914a1db`, clean tree, and GitHub
  reachability. GitHub authentication via CLI keyring over HTTPS.

### KL-P00.02 — Git identity verification
- Verified global and repository-local Git identity without changing them;
  authentication mechanism confirmed without exposing secrets.

### KL-P00.03 — Persistent SSH configuration
- Configured two SSH aliases (jump host + remote GPU workspace) with
  `ProxyJump`, strict host-key checking, keepalives, and ControlMaster
  persistence (8h). Host keys verified; local backup made before changes;
  permissions validated (`~/.ssh` 700, config/known_hosts/cm 600/600/700).
- Authentication is interactive; no passwords stored. Actual host/user values
  are in ignored `configs/local.env`. Non-interactive remote execution verified.
- Issue: master sessions expire after 8h or on network loss; owner re-runs
  `./scripts/infra/connect.sh`.

### KL-P00.04 — GB10 infrastructure audit
- Read-only hardware/software audit at 2026-12-21T05:34:59Z: aarch64, 20 CPU
  cores, 119 GiB unified memory (~79 GiB available), NVIDIA GB10 driver 580.142,
  CUDA toolkit 13.0.2, Python 3.12.3, git 2.43.0, rsync 3.2.7, tmux 3.4,
  gcc 13.3.0, uv 0.12.3, ~850G disk free, outbound GitHub/HF/PyPI HTTP 200.
  No passwordless sudo; PyTorch not installed in system Python.
- Public report sanitized; original detailed audit preserved privately outside
  the repository and not published.

### KL-P00.05 — Remote workspace initialization
- Remote user-owned workspace initialized with complete directory structure,
  `.gitignore`, `.venv` (system Python 3.12, no packages installed), and shared
  Git history bootstrapped from MacBook baseline `914a1db` via Git bundle.
- Branches: `main`, `dev` at baseline; `phase/P00` for P00 work. No remotes on
  remote workspace; no GitHub credentials.
- Issue: macOS tar added AppleDouble `._*` files on initial transfer; removed
  and the local unshared commit amended before transfer.

### KL-P00.06 — OpenCode remote execution pipeline
- Implemented `scripts/lib/common.sh`, safe config loader `scripts/lib/config.sh`,
  `scripts/infra/{remote-exec,connect,health-check,remote-put,remote-get,_remote_health}.sh`,
  `AGENTS.md`, `README.md`.
- Verified 14/14 remote execution checks: create/edit/test script, stdout,
  stderr, exit code propagation, invalid command, missing directory, transport
  failure separation, venv activation, individual file transfer, path traversal
  refusal.

### KL-P00.07 — Persistent job execution
- Implemented `scripts/jobs/{start,list,status,logs,attach,stop,_remote_jobs,_worker}.sh`.
- Verified 22/22 checks: persistence after SSH disconnect, logs, success/failure
  exit codes, sanitized metadata, selective stop without affecting other jobs,
  invalid/unknown/injection ids rejected. CPU-only test jobs only.

### KL-P00.08 — Synchronization pipeline
- Implemented `scripts/sync/{preview,pull-approved,verify,_sync_lib}.sh` and
  `exclude.txt`.
- Verified 25/25 checks in isolated temp trees: dry-run no-modify, exclusions,
  transfer, checksum manifest and tamper detection, conflict exit 3 without
  overwrite, no-delete, clean update, transport/missing-source failures.
- Issue/improvement: switched preview/apply to content checksums to avoid
  timestamp-only noise; fixed manifests `.gitkeep` ignore negation; both in
  sanitized implementation.

### KL-P00.09 — Git version-control workflow
- Implemented `scripts/git/{fetch-remote,review-remote,integrate-remote}.sh`.
- Verified 15/15 checks: isolated remote commit transfer with ancestry
  preserved, review, `--yes` gating, fast-forward integration, divergence exit 3,
  ignore rules, no remote/push.
- Real transfers moved implementation/tests/docs through bundles and
  fast-forward integration. Before publication, unpublished P00 history was
  sanitized and rewritten from baseline `914a1db`; original history backup
  stored privately outside the repo and never published.

### KL-P00.10 — End-to-end pipeline verification
- `verify_end_to_end.sh` runs all component suites (including configuration and
  privacy regression tests) plus hygiene checks for leftover tmux sessions/test
  directories. Final sanitized run: PASS.
- Issues resolved during P00: test-harness isolation bug (fixed), leftover test
  directory cleaned, checksum preview improvement, and publication-blocking
  private metadata identified and remediated.

## Security remediation summary

- Public GitHub repo retained; private infrastructure metadata removed from all
  unpublished P00 commits and files before publication.
- Local configuration externalized to ignored `configs/local.env` with sanitized
  template `configs/kautiliya.env.example`; validation on missing/invalid config
  exits 78; expected hostname/user parameterized in health check.
- Original detailed audit and original P00 bundle backups preserved privately
  outside repo (mode 700/600) and excluded from Git/sync (also `*.bundle`).
- Unpublished commit author/committer metadata set to owner's GitHub noreply
  identity. Baseline `914a1db` untouched.
- Final public history scan across tracked files, commit metadata/messages and
  all historical blobs: 0 sensitive hits. No original backup refs/branches
  published; only `main` and annotated tag `kl-p00-complete` pushed.

## Post-closure policy registration — KL-SEC-001

- Registered permanent non-negotiable policy **KL-SEC-001** in `AGENTS.md`,
  `docs/DECISIONS.md` (D-013), `docs/infrastructure/SECURITY_POLICY.md`,
  `SSH_SETUP.md`, `GIT_WORKFLOW.md`, `STORAGE_POLICY.md`, `REMOTE_WORKFLOW.md`,
  `TROUBLESHOOTING.md`, and `ARCHITECTURE.md`.
- Policy: never authenticate personal GitHub accounts on GB10; never transfer
  PATs, private SSH keys, GitHub CLI credentials/credential stores to GB10;
  SSH agent forwarding permanently disabled for project connections
  (`ForwardAgent no` in aliases; `-o ForwardAgent=no` in scripts); all GitHub
  authentication/publication exclusively on MacBook; applies to all current and
  future phases/scripts/agents/workflows; compliance verified via
  `tests/infra/verify_kl_sec_001.sh` during P00 closure and every subsequent
  phase verification.
- Hardened `~/.ssh/config` (backup kept privately) and project SSH helpers;
  compliance suite passed 11/11 and E2E passed all 6 suites.

## Open blockers / approvals

- No P00/P01 blockers. KL-P00 approved/completed/published; KL-P01 owner-approved
  and closed locally with publication from MacBook verified separately.
- KL-P02 is NOT STARTED and requires explicit execution authorization.
- Operational note: if SSH ControlMaster sessions expire, owner re-runs
  `./scripts/infra/connect.sh` interactively.
