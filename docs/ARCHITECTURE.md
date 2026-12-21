# Kautiliya Labs — Implemented Architecture (KL-P00)

## Topology

```text
MacBook (orchestration + stable deliverables)
  |  OpenCode / local scripts
  |  SSH ProxyJump via ~/.ssh/config aliases + ControlMaster
  v
Staging VM (configured SSH jump host only)
  |
  |  SSH (forwarded by ProxyJump)
  v
Remote NVIDIA GB10 workspace (configured SSH alias, user and workspace path)
  |-- <remote-workspace>/           (authoritative active workspace, local Git)
  |-- .venv                         (Python 3.12, system interpreter, no ML packages installed)
  |-- runs/jobs/<job_id>/           (persistent tmux job metadata + logs)
  |-- runs/*-test.*                 (transient isolated test dirs, removed after tests)
  |
  |  Git bundles (commits) + rsync over SSH (approved files only)
  v
MacBook local repo (phase/* branches; main updated only on owner approval)
  |
  |  Manual, owner-approved push only
  v
GitHub origin (published source and documentation)
```

## Configuration boundary

All environment-specific identifiers (SSH aliases, remote workspace path,
expected remote username, expected remote hostname) live in the ignored local
file `configs/local.env`. A sanitized placeholder template is tracked at
`configs/kautiliya.env.example`. The configuration boundary prevents private
infrastructure details from entering the public repository.

## Responsibilities

| Environment | Responsibility | Must not |
|---|---|---|
| MacBook | OpenCode orchestration, SSH client, local Git repo, sync destination, stable deliverables after review | Run training, dataset processing, or GPU work |
| Staging VM | SSH jump host only (ProxyJump) | Hold project data, run jobs, be configured or modified |
| Remote GPU workspace | Active development, Python env, datasets, models, training/evaluation, tmux jobs, local Git history | Hold GitHub credentials, push to GitHub, run sudo/system changes |
| GitHub | Published source and docs (`main`) | Receive unapproved/automatic pushes or private material |

## Implemented components

- **SSH configuration** (`~/.ssh/config`): configured staging and remote
  aliases, `ProxyJump`, strict host-key checking, keepalives, 8-hour persistent
  ControlMaster sockets. See `infrastructure/SSH_SETUP.md`.
- **Local orchestration scripts**:
  - `scripts/lib/config.sh` — safe parser/validator for local configuration.
  - `scripts/lib/common.sh` — shared quoting, host config, SSH helper functions.
  - `scripts/infra/` — `connect.sh`, `remote-exec.sh`, `health-check.sh`,
    `remote-put.sh`, `remote-get.sh` (+ remote-side `_remote_health.sh`).
  - `scripts/jobs/` — `start.sh`, `list.sh`, `status.sh`, `logs.sh`, `attach.sh`,
    `stop.sh` wrapping remote-side `_remote_jobs.sh` and `_worker.sh`.
  - `scripts/sync/` — `preview.sh`, `pull-approved.sh`, `verify.sh`,
    `exclude.txt`, `_sync_lib.sh`.
  - `scripts/git/` — `fetch-remote.sh`, `review-remote.sh`, `integrate-remote.sh`.
- **Remote workspace** initialized on the GB10 with a complete project tree, with
  shared Git history bootstrapped from the MacBook `main` commit via a Git
  bundle (no GitHub credentials transferred). P00 deliverables are on `phase/P00`.
- **Persistent execution**: detached tmux sessions named `kl-<job_id>`;
  metadata and stdout/stderr stored under `runs/jobs/<job_id>/` (ignored by Git).
- **Synchronization**: rsync over SSH, checksum-based dry-run preview, conflict
  refusal (exit 3), explicit approval, no `--delete`, SHA-256 manifest
  verification, transfer logs under local `logs/sync/`.
- **Git history transport**: credential-free Git bundles created on the remote
  workspace, fetched into `refs/remotes/gb10/<branch>` on the MacBook;
  fast-forward-only integration after explicit `--yes`.
- **Privacy and authentication controls**: ignored local configuration, ignored
  private audit/report paths, excluded bundle backups, sanitized public history,
  permanent KL-SEC-001 policy (no GitHub authentication/credentials on remote
  workspace; SSH agent forwarding disabled; GitHub authentication and publication
  only on MacBook), and automated configuration/privacy/security compliance tests
  (`tests/infra/verify_config_and_privacy.sh`, `tests/infra/verify_kl_sec_001.sh`).
- **Documentation**: this file, `AGENTS.md`, infrastructure guides, P00 phase docs.

## Technology choices

Simple, inspectable tools only: OpenSSH, Git, tmux, rsync, Python `venv`, POSIX
shell. No Docker, Kubernetes, databases, or orchestration frameworks were added.
No software was installed and no `sudo` was used.
