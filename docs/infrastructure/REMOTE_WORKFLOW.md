# Remote Workflow (KL-P00.06)

All scripts run on the MacBook from the repository root and target the configured
remote GPU workspace through the persistent SSH pipeline.

## Local configuration

Copy the sanitized template and fill in environment-specific values:

```bash
cp configs/kautiliya.env.example configs/local.env
chmod 600 configs/local.env
```

Required keys (parsed as `KEY=VALUE`, never sourced):

| Key | Meaning | Validation |
|---|---|---|
| `KAUTILIYA_STAGING_ALIAS` | SSH alias of jump host | token `[A-Za-z0-9][A-Za-z0-9._-]*`, no placeholders |
| `KAUTILIYA_REMOTE_HOST` | SSH alias of remote host | token, no placeholders |
| `KAUTILIYA_REMOTE_DIR` | Absolute remote workspace path | must start `/`, no whitespace/unsupported chars, no placeholders |
| `KAUTILIYA_EXPECTED_REMOTE_USER` | Expected remote login name | token |
| `KAUTILIYA_EXPECTED_REMOTE_HOSTNAME` | Expected remote hostname | token |

Missing file, missing keys, unknown keys, relative remote directory, invalid
syntax or unreplaced placeholders produce a `configuration error:` message and
exit `78`. Environment variables with these names override file values (used for
testing/overrides). The same `configs/local.env` must exist in the remote
workspace for remote-side health checks. It is ignored by Git and excluded from
rsync. Never commit or synchronize it.

## Security policy compliance (KL-SEC-001)

Before running remote operations or any phase verification, confirm KL-SEC-001:
never authenticate personal GitHub accounts on the remote workspace; never
transfer personal access tokens, private SSH keys, GitHub CLI credentials or
credential stores to the remote workspace; SSH agent forwarding is disabled
(`ForwardAgent no`, `-o ForwardAgent=no`); all GitHub authentication and
publication happens exclusively on the MacBook. Run
`bash tests/infra/verify_kl_sec_001.sh` (included in `verify_end_to_end.sh`).
Canonical policy: `SECURITY_POLICY.md` (decision D-013).

## Components

| Script | Purpose |
|---|---|
| `scripts/lib/config.sh` | Safe config parser/validator (exit 78 on error) |
| `scripts/lib/common.sh` | Shared quoting/host helpers for local scripts |
| `scripts/infra/connect.sh` | Interactive auth; establishes/checks SSH masters |
| `scripts/infra/remote-exec.sh` | Execute a remote command from remote project root |
| `scripts/infra/health-check.sh` | Verify configured identity, workspace, venv, tools, GPU, disk, memory |
| `scripts/infra/remote-put.sh` | Upload one local file to a remote relative path |
| `scripts/infra/remote-get.sh` | Download one remote file to a local path |

## remote-exec.sh

```bash
./scripts/infra/remote-exec.sh -- <command> [args...]
./scripts/infra/remote-exec.sh --cwd src -- <command>
./scripts/infra/remote-exec.sh --source .venv/bin/activate -- python -c 'import sys; print(sys.prefix)'
```

- Working directory defaults to the configured remote workspace root; `--cwd`
  may be relative to root or absolute.
- `--source FILE` sources a remote shell file (workspace-relative or absolute)
  before running the command, enabling `.venv/bin/activate`.
- Every argument is single-quoted safely; use `-- bash -c '...'` for shell operators.
- stdout and stderr pass through; remote exit status is propagated unchanged.

### Exit codes

| Code | Meaning |
|---|---|
| `0` | Remote command succeeded |
| `1..254` | Remote command exited with that status |
| `78` | Local configuration missing or invalid (from `config.sh`) |
| `127` | Command not found remotely |
| `200` | Remote working directory missing (reported by wrapper) |
| `255` | SSH transport failure detected by preflight (before any command ran) |

Remote exit code `255` is still passed through; preflight (`ssh … true`)
distinguishes transport failure before execution from a remote command exiting 255.

## Per-file transfer

```bash
./scripts/infra/remote-put.sh ./local.txt path/inside/workspace.txt
./scripts/infra/remote-get.sh path/inside/workspace.txt ./downloaded.txt
```

Paths must be relative and cannot escape the workspace (`..` rejected). Upload
checks byte size; files should normally be managed via Git or sync rather than
ad-hoc copies.

## Safety

- Scripts never fall back to local execution on SSH failure.
- No credentials are stored or read from files.
- Editing remote files directly: use `remote-exec.sh -- bash -c '…'` or upload a
  file then commit on the remote workspace. Prefer Git commits for tracked changes.

## Verification

`tests/infra/verify_remote_exec.sh` covers create/edit/temp script, stdout,
stderr, exit-code propagation, invalid command, missing directory, transport
failure, venv activation, put/get, and path-traversal rejection.
`tests/infra/verify_config_and_privacy.sh` covers configuration loading,
validation, missing configuration, parameterized hostname verification and
private exclusion.
