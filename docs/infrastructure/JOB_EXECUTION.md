# Job Execution (KL-P00.07)

Persistent CPU jobs run on the remote GPU workspace inside detached `tmux`
sessions (tmux 3.4 is pre-installed; nothing was installed). Jobs continue after
the initiating SSH command/session closes.

## Commands (run on MacBook)

```bash
./scripts/jobs/start.sh --name NAME [--cwd REL] -- COMMAND [ARGS...]
./scripts/jobs/list.sh
./scripts/jobs/status.sh <job_id>
./scripts/jobs/logs.sh <job_id> [--stderr] [--lines N|all]
./scripts/jobs/attach.sh <job_id>       # interactive; Ctrl-b d detaches
./scripts/jobs/stop.sh <job_id>
```

`start.sh` prints the generated `JOB_ID`, tmux session name (`kl-<job_id>`),
and metadata path. `job_id` format: `job-YYYYmmddTHHMMSSZ-<6 hex>`.

## Remote layout

```text
runs/jobs/<job_id>/
├── metadata      # key=value, mode 600
├── run.sh        # generated command wrapper, mode 700
├── stdout.log    # mode 600
├── stderr.log    # mode 600
├── exit_code     # written on completion
└── finished      # completion timestamp
```

`runs/` is ignored by Git. Metadata records: `JOB_ID`, `JOB_NAME`, `COMMAND`
(sanitized), `WORKDIR`, `GIT_COMMIT` (remote repo HEAD at start), `START_TIME`,
`END_TIME`, `STATUS`, `EXIT_CODE`, `STDOUT_LOG`, `STDERR_LOG`. `status.sh` also
reports `SESSION_ACTIVE=yes|no`.

## Lifecycle

1. `start.sh` validates the working directory is inside the workspace, generates
   `run.sh` with individually quoted arguments, writes initial metadata
   (`STATUS=RUNNING`), and launches `tmux new-session -d -s kl-<id> … _worker.sh <id>`.
2. `_worker.sh` executes `run.sh` redirecting stdout/stderr to log files; on exit
   it writes `END_TIME`, `STATUS=COMPLETED` (exit 0) or `FAILED`, and `EXIT_CODE`.
3. `stop.sh` validates the job id and only kills the exact tmux session
   `kl-<id>` after confirming metadata exists. It marks the job `STOPPED`; other
   tmux sessions/processes are never touched.

## Metadata sanitization

Commands are shell-quoted for display, then redacted before writing metadata:
URLs with embedded credentials, env-style `*PASSWORD*=`/`*TOKEN*=`/`*SECRET*=`/
`*API_KEY*=`/`*ACCESS_KEY*=`/`*PRIVATE_KEY*=` values, and flags such as
`--password`, `--token`, `--secret` become `[REDACTED]`. Still avoid putting
secrets in job commands; redaction is best-effort.

## Resource rules

- P00 tests used lightweight CPU-only jobs (`sleep`, `echo`, `env`); no GPU load.
- Long-running future experiments should use this runner; check shared GPU/RAM first.
- Never implement broad process termination; use exact job ids.

## Verification

`bash tests/infra/verify_jobs.sh` (22 checks): persistence after SSH closes,
completion, logs, metadata/Git commit, failing job exit 9 + stderr, redaction,
selective stop without affecting another project job, invalid/unknown/injection
ids rejected, cleanup of own test job dirs.
