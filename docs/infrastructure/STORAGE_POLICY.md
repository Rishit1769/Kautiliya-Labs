# Storage Policy

## Version-controlled (tracked in Git)

- Source code (`src/`)
- Documentation (`README.md`, `AGENTS.md`, `docs/`)
- Configuration template only (`configs/kautiliya.env.example`)
- Infrastructure/job/sync/git scripts (`scripts/`)
- Tests (`tests/`)
- Dataset manifests (`datasets/manifests/`)
- Sanitized reports (`reports/`)
- Experiment metadata (`experiments/*/metadata.json`, `experiments/*/README.md`)
- Empty directory placeholders `.gitkeep` only where a tracked empty directory is genuinely required.

## Excluded from Git (`.gitignore`)

- Local actual configuration (`configs/local.env`, `configs/*.local.env`)
- Private configuration directory (`configs/private/`)
- Private audits/reports (`docs/infrastructure/private/`, `*.private.md`, `*.private.json`, `private/`)
- Git bundle backups (`*.bundle`)
- Raw and processed datasets (`datasets/raw/`, `datasets/processed/`)
- Model weights, checkpoints, exports, quantized files (`models/*/`,
  `*.safetensors`, `*.ckpt`, `*.pt`, `*.pth`, `*.gguf`, `*.ggml`, `*.onnx`, `*.bin`)
- Virtual environments (`.venv/`, `venv/`)
- Caches (`__pycache__/`, `*.py[cod]`, `.pytest_cache/`, etc.)
- Runtime job state and logs (`runs/`, `logs/`, `*.log`)
- Experiment raw outputs (`experiments/*/*` except metadata/README)
- Credentials/environment files (`.env`, `.env.*`, `*.pem`, `*.key`, `.credentials`, `.netrc`, `.aws/`)
- SSH keys/material (`id_rsa*`, `id_ed25519*`, `id_ecdsa*`, `id_dsa*`, `.ssh/`)
- Temporary files (`*.tmp`, `*.swp`, `.DS_Store`)

## Synchronized by default (remote → MacBook rsync)

Included: source, public docs, config template, infrastructure scripts, tests,
dataset manifests, sanitized reports, `README.md`, `AGENTS.md`, `.gitignore`.
Excluded: everything listed above plus `experiments/`, `.git/`, `.venv/`,
`datasets/raw/`, `datasets/processed/`, `models/base|checkpoints|exports/`,
`runs/`, `logs/`, local/private config, private audits, bundles.

## Private preservation locations

- Original detailed infrastructure audit, original P00 history bundle backups
  and private records are stored **outside the repository** in a user-private
  directory with mode `700` (files mode `600`). Paths are recorded in the private
  records file; they are not published.
- Local actual configuration (`configs/local.env`, mode `600`) lives inside each
  workspace but is ignored by Git and excluded from sync.
- Backup bundles and backup references must never be pushed or published.
- **KL-SEC-001:** Never store GitHub credentials, personal access tokens, private
  SSH keys, GitHub CLI credential stores or agent sockets on the remote
  workspace. All GitHub authentication/publication stays on the MacBook; SSH
  agent forwarding is disabled for project connections. Verify with
  `tests/infra/verify_kl_sec_001.sh`. See `SECURITY_POLICY.md`.

## Notes

- The global `*.bin` ignore rule may exclude legitimate small binary assets; use
  a governed admin override if ever required.
- Remote `.git/` is authoritative on the remote workspace; it is never
  rsync-copied. MacBook gets history through Git bundles only.
- Local `logs/sync/` manifests/logs are runtime artifacts and ignored by Git.
