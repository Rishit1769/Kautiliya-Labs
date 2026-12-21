# Synchronization Pipeline (KL-P00.08)

Remote workspace → MacBook controlled `rsync` over SSH. MacBook local `rsync` is
openrsync (protocol 29); remote host has rsync 3.2.7; preview and transfer were
verified working.

## Commands (run on MacBook)

```bash
./scripts/sync/preview.sh                       # dry-run, human-readable itemized changes
./scripts/sync/pull-approved.sh                 # preview, conflict check, interactive APPROVE
./scripts/sync/pull-approved.sh --yes           # pre-approved transfer (explicit flag)
./scripts/sync/preview.sh --only docs           # limit to a relative subtree
./scripts/sync/pull-approved.sh --only scripts/infra --yes
./scripts/sync/verify.sh                        # verify latest manifest
./scripts/sync/verify.sh --manifest logs/sync/<id>.sha256
```

Default source: `KAUTILIYA_REMOTE_DIR` from `configs/local.env`; default
destination: local repo root. Overrides for isolated tests: `--source REMOTE_DIR`,
`--dest LOCAL_DIR`, `--only REL`, `--log-dir DIR`. Configuration is loaded via
`scripts/lib/config.sh`; missing/invalid local config exits `78`.

## Safety behavior

- **Always previews first** (content-checksummed itemized dry-run) and prints
  proposed changes; time-only metadata differences are filtered out.
- **Explicit approval:** interactive prompt requires typing `APPROVE`, or `--yes`
  for an already-approved automated transfer.
- **No `--delete`:** local-only files are never removed.
- **Conflict detection (exit 3):** for each file rsync would update and that
  already exists locally: if destination is in a Git repo, any uncommitted state
  (`git status --porcelain`) is a conflict; if non-Git, any existing local file
  that would be overwritten is a conflict. Conflict refusal modifies nothing.
- **Exclusion:** `.git/`, `.venv/`, `.env*`, keys, SSH material, `configs/local.env`,
  `configs/*.local.env`, `configs/private/`, `docs/infrastructure/private/`,
  `*.private.md`, `private/`, `*.bundle`, raw/processed datasets, models, caches,
  logs, runs, experiments are in `scripts/sync/exclude.txt`.
- **Integrity:** after transfer, remote `sha256sum` values for transferred files
  are recorded in `logs/sync/sync-<timestamp>-<pid>.sha256`; `verify.sh` computes
  local `shasum -a 256` and reports missing/mismatched files.
- **Transfer logs:** `logs/sync/sync-<timestamp>-<pid>.log` records source,
  destination, preview, approval, status, exit code, changed file count, manifest.
  `logs/` is Git-ignored.

## Scope

Included by default: `src/`, `docs/` (public only), `configs/kautiliya.env.example`,
`scripts/`, `tests/`, `datasets/manifests/`, `reports/`, `README.md`, `AGENTS.md`,
`.gitignore` and other non-excluded text files.

Excluded by default: `.git/`, `.venv/`, `.env`/`.env.*`, `*.pem`, `*.key`,
`id_rsa*`, `id_ed25519*`, `.ssh/`, `.aws/`, `.credentials`, `.netrc`,
`configs/local.env`, `configs/*.local.env`, `configs/private/`,
`docs/infrastructure/private/`, `*.private.md`, `*.private.json`, `private/`,
`*.bundle`, `datasets/raw/`, `datasets/processed/`, `models/base/`,
`models/checkpoints/`, `models/exports/`, weight extensions (`*.safetensors`,
`*.ckpt`, `*.pt`, `*.pth`, `*.gguf`, `*.ggml`, `*.onnx`, `*.bin`), `runs/`,
`logs/`, `experiments/`, caches, `*.log`, `*.tmp`, `*.swp`, `.DS_Store`.

**Deviation:** `experiments/` is excluded entirely from rsync; approved
experiment metadata is transferred via Git (`.gitignore` exceptions allow
`experiments/*/metadata.json` and `README.md`).

## Relationship to Git

Use Git bundles for source/docs history and commits. Use sync only for
non-Git/approved file deliverables or untracked artifacts. Do not commit the same
changes twice through both mechanisms. Because no `--delete` is used, sync never
removes local files.

## Verification

`bash tests/infra/verify_sync.sh` (25 checks) uses isolated temp remote/local
trees: dry-run no-modify, allowed transfer, exclusion enforcement, `.git`
protection, SHA-256 verification and tamper detection, log completion, conflict
exit 3 without overwrite, clean update, local extra file retention, transport
failure, missing remote source failure.
`verify_config_and_privacy.sh` additionally verifies local config, private audit
and bundle backups are excluded from an isolated sync.
