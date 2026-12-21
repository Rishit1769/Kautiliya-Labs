# SSH Setup (KL-P00.03)

## Overview

Two SSH aliases are configured in the MacBook's `~/.ssh/config`:

| Role | Purpose |
|---|---|
| Staging alias (`KAUTILIYA_STAGING_ALIAS`) | SSH jump host only |
| Remote alias (`KAUTILIYA_REMOTE_HOST`) | Development host, reached via `ProxyJump` to the staging alias |

Actual aliases, hostnames, IP addresses, usernames, workspace paths and expected
hostnames are **not stored in the public repository**. They live in the ignored
local configuration file `configs/local.env` (template:
`configs/kautiliya.env.example`). The staging VM is used only as a jump host; no
project files, jobs, or configuration changes are placed on it.

## SSH configuration properties

Both aliases in `~/.ssh/config` specify:

- `IdentityFile` for the existing local key with `IdentitiesOnly yes`
- `PreferredAuthentications publickey,password`
- `StrictHostKeyChecking yes` (host-key verification remains strict)
- `ConnectTimeout`, `ServerAliveInterval` / `ServerAliveCountMax`
- `ControlMaster auto`, `ControlPath ~/.ssh/cm/...`, `ControlPersist 8h`

The remote alias additionally has `ProxyJump <staging-alias>`.

### KL-SEC-001 — No SSH agent forwarding

Both project host aliases explicitly set `ForwardAgent no`, and project SSH
helpers/scripts pass `-o ForwardAgent=no` (common SSH helper, connect, attach,
sync, git bundle transfer). SSH agent forwarding is permanently disabled for the
project connections; remote `SSH_AUTH_SOCK` must be unset. Never enable agent
forwarding or transfer private SSH keys/credential stores/agent sockets to the
jump host or remote workspace. Verify with `verify_kl_sec_001.sh` (required in
P00 closure and every subsequent phase verification). See
`SECURITY_POLICY.md` and `DECISIONS.md` D-013.

### Host keys and backups

- Host keys are verified and stored in local `~/.ssh/known_hosts`; host-key
  values, backup filenames and locations are private local infrastructure state
  and are not documented in this repository.
- Host-key backups, if any, are kept local with restrictive permissions and are
  never published.

## Authentication model

- No passwords are stored in `~/.ssh/config`, scripts, repository, logs, or
  metadata.
- **KL-SEC-001:** SSH agent forwarding is disabled (`ForwardAgent no`,
  `-o ForwardAgent=no`); never transfer private SSH keys, GitHub credentials,
  PATs, credential stores or agent sockets to the jump host or remote workspace.
  All GitHub authentication/publication happens exclusively on the MacBook.
- Local key auth is attempted first; if not authorized, the owner completes
  authentication interactively via `./scripts/infra/connect.sh`.
- A persistent ControlMaster session is used for non-interactive commands
  (`ControlPersist 8h`). While the master is alive, `remote-exec.sh` works
  without prompting.
- If the master expires/disconnects, SSH BatchMode fails and `remote-exec.sh`
  exits `255` with an explicit transport-failure message. Re-run `connect.sh`
  in a terminal.

## Local configuration requirement

`./scripts/infra/connect.sh` reads `KAUTILIYA_STAGING_ALIAS` and
`KAUTILIYA_REMOTE_HOST` from `configs/local.env`. If the file is missing or
invalid, scripts exit `78` with a clear `configuration error:` message. Template
contents and validation rules are documented in `REMOTE_WORKFLOW.md`.

## Verification performed

- `connect.sh` establishes/checks both ControlMaster sessions.
- `ssh -O check` succeeds for both configured aliases.
- Non-interactive `remote-exec.sh -- hostname` and `whoami` return the expected
  host and user configured in `configs/local.env`.
- `health-check.sh` verifies the configured expected user and hostname.

No credentials or host-specific values are reproduced in public logs.
