# Kautiliya Labs

Independent language model research and development project.

Kautiliya Labs is **remote-first**: the MacBook orchestrates, a remote NVIDIA
GB10 GPU workspace is the authoritative development and compute environment, and
GitHub is the published source/documentation repository. The staging VM is an
SSH jump host only.

## Initial local configuration (required)

Scripts read environment-specific values from an ignored local configuration file:

```bash
cp configs/kautiliya.env.example configs/local.env
chmod 600 configs/local.env
# edit configs/local.env with your SSH aliases, remote workspace path,
# expected remote username and hostname
```

`configs/local.env` is ignored by Git and excluded from rsync. The script layer
validates it and exits with a clear error if it is missing or invalid. The same
file must exist in the remote workspace for remote-side health checks.

## Quick start (run on the MacBook, from this repository)

```bash
./scripts/infra/connect.sh                  # interactive SSH auth; establishes persistent master sessions
./scripts/infra/health-check.sh             # verify remote workspace, GPU, storage, tooling
./scripts/infra/remote-exec.sh -- hostname  # run any command remotely from remote project root

./scripts/jobs/start.sh --name demo -- bash -c 'echo hello; sleep 5'
./scripts/jobs/list.sh
./scripts/jobs/logs.sh <job_id>

./scripts/sync/preview.sh                   # dry-run remote -> local file preview
./scripts/git/fetch-remote.sh dev           # transfer remote commits as a Git bundle (no push)
```

## Documentation

| Document | Purpose |
|---|---|
| `AGENTS.md` | Persistent operating rules for OpenCode and contributors |
| `docs/ARCHITECTURE.md` | Implemented remote-first architecture |
| `docs/infrastructure/SSH_SETUP.md` | SSH aliases, jump host, ControlMaster sessions |
| `docs/infrastructure/REMOTE_WORKFLOW.md` | Remote execution interface and examples |
| `docs/infrastructure/JOB_EXECUTION.md` | Persistent tmux job runner |
| `docs/infrastructure/SYNCHRONIZATION.md` | Approved rsync pull and checksum verification |
| `docs/infrastructure/GIT_WORKFLOW.md` | Git bundle transfer and branch policy |
| `docs/infrastructure/STORAGE_POLICY.md` | What is tracked, ignored, and synced |
| `docs/infrastructure/GB10_AUDIT.md` | Sanitized public GB10 capability audit |
| `docs/infrastructure/SECURITY_POLICY.md` | KL-SEC-001 permanent security policy |
| `docs/infrastructure/TROUBLESHOOTING.md` | Recovery and failure handling |
| `docs/PROGRESS.md` | Live milestone status table |
| `docs/phases/P00/` | Plan, acceptance criteria, test report, completion report |

## Phase status

**KL-P00: APPROVED — COMPLETED — PUBLISHED**

**KL-P01: APPROVED — COMPLETED** — owner-approved research phase; closure
prepared locally and published only from the MacBook via `main` and tag
`kl-p01-complete` after verification. See `research/P01/README.md` and
`docs/DECISIONS.md` (P01-D01–D06).

**KL-P02: NOT STARTED — AWAITING EXECUTION AUTHORIZATION.** Future phases
beyond P02 are not yet defined. Do not begin P02 or later phases.
