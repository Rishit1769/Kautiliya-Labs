# AGENTS.md — Kautiliya Labs persistent instructions

These instructions apply to OpenCode and any contributor working in this repository.

## KL-SEC-001 — Permanent non-negotiable security policy

This policy applies to **all current and future phases, scripts, agents and
automated workflows** and cannot be waived or overridden.

- **Never authenticate personal GitHub accounts on GB10.** No GitHub login,
  device/browser auth, credential entry or `gh auth login` on the GB10 or in the
  remote workspace.
- **Never transfer** personal access tokens, OAuth tokens, private SSH keys,
  GitHub CLI credentials or credential stores (`~/.config/gh/`,
  `~/.git-credentials`, `~/.netrc`, keychains, agent sockets) to GB10.
- **SSH agent forwarding is permanently disabled** for project connections:
  project host aliases set `ForwardAgent no`; project scripts pass
  `-o ForwardAgent=no`; remote `SSH_AUTH_SOCK` must be unset.
- **All GitHub authentication and publication occurs exclusively on the
  MacBook.** The remote workspace has no GitHub remote and never pushes.
- **Verify compliance during P00 closure and every subsequent phase
  verification** by running `bash tests/infra/verify_kl_sec_001.sh` (also part of
  `verify_end_to_end.sh`). Any failure blocks publication and phase completion;
  stop and report to the owner.
- Full canonical policy: `docs/infrastructure/SECURITY_POLICY.md`; decision
  record: D-013 in `docs/DECISIONS.md`.

## Remote-first rule

- The **configured remote GPU workspace** is the authoritative active development
  workspace. Its SSH alias, workspace path, expected username and expected
  hostname are defined in the ignored local configuration file
  `configs/local.env` (template: `configs/kautiliya.env.example`).
- The **MacBook** is the orchestration and stable deliverable workspace.
- The **staging VM** is an SSH jump host only. Never run training, store project
  data, or install project software on it.
- **Never execute model training, dataset processing, or GPU work on the MacBook.**
  Do not fall back to local execution when SSH fails; stop and report.

## Execution environment

- Run remote commands only through `./scripts/infra/remote-exec.sh` (or the
  job/sync/git scripts that wrap it). Do not establish ad-hoc interactive SSH
  sessions for routine commands.
- If `remote-exec.sh` exits `255` with an "SSH transport failure" message, the
  ControlMaster session is missing or broken: ask the owner to run
  `./scripts/infra/connect.sh` in an interactive terminal. Never bypass
  authentication, disable host-key verification, or hardcode passwords.
- If a script exits `78`, local configuration is missing or invalid. Copy
  `configs/kautiliya.env.example` to `configs/local.env` and fill real values;
  keep permissions restrictive (`chmod 600`).
- Remote scripts run from the remote project root by default. Use `--cwd` for a
  subdirectory and `--source .venv/bin/activate` to activate the remote venv.
- Check exit codes. `0` success, `255` transport failure, `78` configuration
  error, other non-zero remote exit status, `200` missing remote directory.

## Local vs remote responsibilities

| MacBook | Remote GPU workspace |
|---|---|
| OpenCode orchestration, SSH client, local repo | Source code, Python env, datasets, models, training, evaluation |
| Stable deliverables after review | Persistent jobs (tmux), experiment runs, remote Git history |
| Receives approved commits via Git bundle | Never holds GitHub credentials; never pushes |

## Local configuration and private material

- `configs/local.env`, `configs/private/`, private audits, private reports and
  bundle backups are ignored by Git and excluded from sync. Never commit them.
- Keep private backups and original detailed audits outside the repository with
  restrictive permissions; never publish them or create public refs to them.
- Configuration values are parsed as `KEY=VALUE`, never sourced. Required keys:
  `KAUTILIYA_STAGING_ALIAS`, `KAUTILIYA_REMOTE_HOST`, `KAUTILIYA_REMOTE_DIR`,
  `KAUTILIYA_EXPECTED_REMOTE_USER`, `KAUTILIYA_EXPECTED_REMOTE_HOSTNAME`.

## Git workflow

- On the remote workspace: commit incrementally to `dev`, `experiment/*`, or
  `phase/*` branches. Never configure a GitHub remote or run `git push` there.
- On the MacBook: transfer remote commits with `./scripts/git/fetch-remote.sh <branch>`
  (Git bundle; fetches to `refs/remotes/gb10/<branch>`), review with
  `./scripts/git/review-remote.sh <branch>`, and integrate only with explicit
  approval via `./scripts/git/integrate-remote.sh <branch> --yes`.
- `main` is the stable branch. Integrating or pushing to `main`/GitHub requires
  explicit owner approval. **Never push automatically. Never force-push. Never
  silently resolve Git conflicts.**
- Use Git for source/history and rsync for approved non-Git deliverables. Do not
  commit the same file changes twice through both mechanisms.

## Synchronization workflow

- Remote → MacBook only; rsync over SSH, no `--delete`.
- Always preview first: `./scripts/sync/preview.sh`.
- Apply only with explicit approval:
  `./scripts/sync/pull-approved.sh` (interactive `APPROVE`, or `--yes` for
  pre-approved automated transfers). Verify integrity with
  `./scripts/sync/verify.sh`.
- Never synchronize credentials, `.env`, SSH keys, `configs/local.env`, private
  configs/audits, bundle backups, `.git/`, `.venv/`, raw or processed datasets,
  model weights/checkpoints/exports, caches, runtime logs.
- Never overwrite uncommitted local changes; the script refuses with exit `3`.

## Resource safety (shared remote host)

- No `sudo`, no system configuration changes, no package installations without
  owner approval.
- Do not terminate processes, tmux sessions, or files you do not own. Job
  scripts stop only exact project sessions named `kl-<job_id>`.
- Do not inspect private files of other users. Do not disrupt other GPU users.
- Check `nvidia-smi`, `free -h`, and `df -h` before memory/GPU-heavy work. Treat
  unified memory correctly (not all system memory is dedicated GPU VRAM).
- Only lightweight CPU-only test jobs are authorized during P00.

## Credential handling and publication security

- Never write passwords, tokens, private keys, private infrastructure
  identifiers, or `.env` secrets into tracked files, Git, logs, job metadata, or
  public output.
- Never copy MacBook private keys to jump-host or remote workspace; never store
  GitHub credentials on the remote workspace.
- SSH configuration uses public keys and interactive authentication; no
  hardcoded passwords in scripts or `~/.ssh/config`.
- Before publishing, run the complete verification suite including
  `tests/infra/verify_config_and_privacy.sh`; any public-history sanitization
  failure blocks publication. Never push backup refs, bundles, or private paths.

## Phase boundaries and approvals

- **Authorized phase: KL-P00 only (approved, completed, published).** Do not
  begin P01 or infer future phase scope.
- No model training, no model weight or large dataset downloads, no model
  architecture selection during P00.
- Stop and request explicit owner approval for: installing software,
  authentication changes, system-level changes, destructive operations,
  resolving conflicting files, transferring production deliverables, integrating
  into `main`, pushing to GitHub, history rewrites, architectural deviations, or
  moving past P00.
- Temporary isolated files/directories created for infrastructure tests are
  authorized; clean up only those artifacts.

## Testing

- Every infrastructure component must have a repeatable test under `tests/infra/`
  and be run via `bash tests/infra/verify_end_to_end.sh` before reporting a
  milestone complete.
- Do not report an unverified implementation as completed. Record results in
  `docs/PROGRESS.md` and `docs/phases/P00/TEST_REPORT.md`.

## Daily operation reference

```bash
./scripts/infra/connect.sh
./scripts/infra/health-check.sh
./scripts/infra/remote-exec.sh -- <command> [args...]
./scripts/jobs/start.sh --name NAME -- <command> [args...]
./scripts/jobs/list.sh
./scripts/jobs/status.sh <job_id>
./scripts/jobs/logs.sh <job_id> [--stderr] [--lines N|all]
./scripts/jobs/attach.sh <job_id>
./scripts/jobs/stop.sh <job_id>
./scripts/sync/preview.sh
./scripts/sync/pull-approved.sh
./scripts/sync/verify.sh
./scripts/git/fetch-remote.sh <branch>
./scripts/git/review-remote.sh <branch>
./scripts/git/integrate-remote.sh <branch> --yes
```
