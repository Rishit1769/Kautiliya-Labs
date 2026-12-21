# Decisions Log

Decisions recorded during KL-P00. Future phases should append here.

## D-001 — SSH jump architecture

- **Decision:** Use `ProxyJump` in `~/.ssh/config` for the remote workspace alias;
  keep host-key checking strict; use ControlMaster socket multiplexing
  (`~/.ssh/cm/`) with `ControlPersist 8h`.
- **Why:** Single-command access from MacBook to the remote GPU workspace through
  the staging VM, persistent non-interactive command execution for OpenCode, no
  password storage.
- **Trade-off:** If the 8-hour master expires or the network drops, the owner must
  re-authenticate interactively with `./scripts/infra/connect.sh`.
- **Sensitive details:** Hostnames, IP addresses, usernames and host-key material
  are intentionally not recorded in this public repository. Local SSH state is
  backed up privately.

## D-002 — Bootstrap remote history with a Git bundle

- **Decision:** Transfer `main` via `git bundle create … main`, then
  `git init` + `git fetch <bundle> refs/heads/main:refs/heads/main`.
- **Why:** Preserves shared ancestry with the MacBook repository without copying
  GitHub credentials. Plain `git clone <bundle>` produced an unborn HEAD warning,
  so explicit `init` + `fetch` was used.

## D-003 — P00 work on `phase/P00`, `main` untouched until approval

- **Decision:** Commit P00 deliverables on `phase/P00`; integrate to `main` only
  after explicit owner approval.
- **Why:** `main` is the approved stable branch. No automatic or force pushes.

## D-004 — Persistent jobs via detached tmux + metadata files

- **Decision:** One tmux session per job (`kl-<job_id>`), generated `run.sh` per
  job, key=value metadata under `runs/jobs/<job_id>/`.
- **Why:** tmux is pre-installed; jobs survive SSH disconnection; exact session
  names allow safe stop of only project-owned jobs. Metadata is sanitized for
  token/password patterns.

## D-005 — Synchronization scope and safety

- **Decision:** rsync over SSH with `--exclude-from=scripts/sync/exclude.txt`,
  no `--delete`, content-checksummed dry-run preview first, explicit
  `--yes`/interactive `APPROVE`, local conflict detection (exit 3), SHA-256
  manifest. Timestamp-only differences on Git-synced files are filtered.
- **Deviation:** `experiments/` is excluded from rsync by default. Approved
  experiment metadata is transferred via Git instead, so raw experiment outputs
  cannot leak through sync.

## D-006 — Git bundle transport and branch strategy

- **Decision:** `fetch-remote.sh` exports only a named branch into a temporary
  bundle, fetches to `refs/remotes/gb10/<branch>`, detects unrelated histories
  (exit 2) and divergence (exit 3). Integration is fast-forward only and requires
  `--yes`; no automatic merge, no push.
- **Branch strategy:** `main` stable; `dev` active development; `experiment/*`
  for isolated experiments; `phase/*` for phase deliverables (P00 uses
  `phase/P00`).

## D-007 — Python environment

- **Decision:** Create `<remote-workspace>/.venv` using the system Python 3.12
  (`python3 -m venv .venv`); install nothing.
- **Why:** Lightweight user-local environment available for future approved
  dependency installation. It is ignored by Git and excluded from sync.
- **Note:** ML frameworks were not installed during P00 (owner approval required).

## D-008 — Documentation layout

- **Decision:** Use `docs/ARCHITECTURE.md`, `docs/DECISIONS.md`, etc. and
  `docs/infrastructure/*.md` and `docs/phases/P00/*`. The illustrative tree's
  `docs/architecture/`, `docs/decisions/` subdirectories were replaced by these
  required deliverable paths; `docs/decisions/.gitkeep` remains for future use.

## D-009 — Shared shell/config libraries

- **Decision:** Add `scripts/lib/` (`common.sh`, `config.sh`) and `scripts/git/`.
- **Why:** Shared quoting/configuration/validation avoids duplicated risky code
  and keeps environment-specific values out of tracked scripts.

## D-010 — Interactive authentication only

- **Decision:** No passwords in SSH config, scripts, or repository. ControlMaster
  sessions require owner interactive authentication on refresh via `connect.sh`.
  No private keys were copied; no `authorized_keys` changed.

## D-011 — Sanitized public history and configuration externalization

- **Decision:** Retain the public GitHub repository and remove all private
  infrastructure metadata before publication. Unpublished P00 history was
  rewritten from the published baseline `914a1db`; the published baseline commit
  was not modified and no force-push occurred.
- **Configuration:** Infrastructure-specific values moved to ignored
  `configs/local.env`; a placeholder template `configs/kautiliya.env.example`
  is tracked. Scripts validate required keys, reject placeholders/relative paths,
  and allow environment overrides. Remote health checks validate configured
  expected username and hostname rather than hardcoded values.
- **Private preservation:** Original detailed audit and original P00 history
  bundle backups are stored privately outside the repository with restrictive
  permissions and are excluded from Git and rsync. Private records retain the
  original commit identifiers and backup locations.
- **Exclusions:** `.gitignore` and `scripts/sync/exclude.txt` exclude local
  configuration, private configs, private audits/reports, and bundle backups.
- **Verification:** Automated public-history sanitization, configuration loading,
  validation, missing-config, hostname-parameterization, and private-exclusion
  tests run in `tests/infra/verify_config_and_privacy.sh`; publication proceeds
  only if every check passes.

## D-012 — Formal P00 closure

- **Decision:** With owner approval, integrate the sanitized `phase/P00` into
  `main` via fast-forward only, tag the closure commit `kl-p00-complete`
  (annotated), and push only `main` and that tag from the MacBook.
- **Why:** Preserves shared history, keeps the P00 branch, and publishes exactly
  the reviewed references without publishing private backup refs.

## D-013 — KL-SEC-001: Permanent GitHub authentication isolation and no agent forwarding

- **Status:** PERMANENT — NON-NEGOTIABLE. Applies to all current and future
  phases, scripts, agents, contributors and automated workflows; cannot be waived
  or overridden.
- **Decision:**
  - Never authenticate personal GitHub accounts on the GB10.
  - Never transfer personal access tokens, OAuth tokens, private SSH keys,
    GitHub CLI credentials/configuration or credential stores to the GB10.
  - Disable SSH agent forwarding for all project connections: host aliases use
    `ForwardAgent no`; scripts pass `-o ForwardAgent=no`; remote
    `SSH_AUTH_SOCK` must be unset.
  - All GitHub authentication and publication must occur exclusively on the
    MacBook. The remote workspace has no GitHub remote and never pushes.
- **Enforcement:** `bash tests/infra/verify_kl_sec_001.sh` (also invoked by
  `verify_end_to_end.sh`) must pass during P00 closure and every subsequent
  phase verification. Any violation blocks publication/phase completion and must
  be stopped and reported to the owner.
- **Canonical reference:** `docs/infrastructure/SECURITY_POLICY.md`.

## KL-P01 Owner-Approved Research Decisions (2026-12-21)

The project owner explicitly approved all six KL-P01 research decisions with the
amendments below. Approval authorizes registration and P01 closure only; it does
not authorize P02 execution, training, dataset/model downloads or dependency
installation. Literature rankings and analytical estimates remain unmeasured.

### P01-D01 — Candidate shortlist with base/instruct comparison
- **Status:** APPROVED WITH AMENDMENTS.
- **Approved:** Retain researched shortlist; evaluate relevant pretrained base
  and instruction-tuned variants; include Qwen2.5-Coder-1.5B base and instruct
  variants in the candidate evaluation plan; compare candidates with a
  standardized evaluation framework; defer final foundation-model selection
  until baseline measurements exist.
- **Restrictions:** No foundation model finalized during P01; literature-based
  rankings are not experimentally measured performance; models above the
  preferred parameter limit require separate justification and owner approval
  before becoming primary candidates.

### P01-D02 — BF16 LoRA primary methodology
- **Status:** APPROVED.
- **Approved:** BF16 LoRA supervised fine-tuning as primary candidate
  methodology with frozen pretrained base weights; controlled ablations for
  rank, target modules, learning rate and other consequential hyperparameters;
  unmodified foundation model as mandatory experimental control; DoRA or
  rank-stabilized LoRA as secondary candidates; QLoRA conditional fallback
  after compatibility validation; full-parameter SFT as optional comparison only
  if separately justified and authorized.
- **Deferred:** continued pretraining, knowledge distillation, DPO, RLVR/GRPO,
  multi-stage training curricula. This approves methodology direction, **not**
  execution of training.

### P01-D03 — License-audited dataset strategy
- **Status:** APPROVED WITH AMENDMENTS.
- **Approved:** High-quality curated code/instruction data; execution-verified
  examples where applicable; language/task diversity; deduplication and
  near-duplicate detection; public and private benchmark decontamination;
  general capability retention data; provenance tracking.
- **Mandatory conditions:** Audit dataset licenses and underlying source-code
  licenses/provenance; review synthetic-data teacher-model terms and usage
  restrictions; track redistribution/derivative restrictions; exclude data with
  unresolved legal/provenance concerns from approved mixtures; maintain
  reproducible manifests and revision IDs; keep private evaluation data isolated
  from training pipelines. The ~20% retention mixture remains an experimental
  hypothesis. No dataset downloads or processing during P01 closure.

### P01-D04 — Evaluation framework with stricter acceptance gates
- **Status:** APPROVED WITH AMENDMENTS.
- **Framework:** Four tiers retained — Tier A public coding/reasoning
  benchmarks; Tier B private held-out practical tasks; Tier C general
  capability/instruction retention; Tier D computational efficiency.
- **Mandatory amendments:** Pin model revisions, prompts, tokenizers, generation
  settings and benchmark versions; establish reproducible base-model baselines;
  use paired base-vs-candidate comparisons where appropriate; report confidence
  intervals/uncertainty; predefine statistical tests and significance criteria;
  report per-benchmark and task-category results; prevent aggregates hiding
  per-suite regressions; set explicit per-suite regression limits; separate
  validation, model selection and final held-out testing; prevent repeated
  optimization against final private test suite; record contamination checks;
  require reproducibility of material improvements.
- **Provisional targets:** ≥5 pp private practical pass@1 improvement and ≤2 pp
  aggregate general-retention degradation — provisional research targets, not
  standalone release gates. Final per-suite thresholds, statistical procedures,
  sample sizes and release criteria must be proposed/approved before fine-tuning.
  No additional numerical thresholds are invented.

### P01-D05 — Preferred model size constraint
- **Status:** APPROVED.
- **Approved:** Primary target ~1.5B parameters; preferred upper limit 2B;
  larger models may be investigated as comparison references; final selection
  must consider measured performance, compute, inference efficiency and
  licensing. Do not silently relax the limit; any primary candidate above 2B
  requires separate owner approval.

### P01-D06 — Sequential P02 validation scope
- **Status:** APPROVED WITH AMENDMENTS (planning direction only; P02 NOT authorized).
- **Gates:** Gate A environment compatibility (GB10 resources, isolated
  reproducible ML environment, approved ARM64/CUDA/PyTorch validation, loading/
  inference capability); Gate B evaluation infrastructure (approved harness,
  secure execution isolation, pinned benchmark revisions/configs, private
  held-out controls); Gate C candidate baseline evaluation (base + instruct
  candidates, coding/retention/efficiency, consistent conditions, propose final
  model); Gate D dataset feasibility/preparation planning (license/provenance
  audits, decontamination validation, preparation/QC procedures); Gate E
  readiness review (consolidate findings/blockers, request owner approval for
  subsequent development).
- **Authorization boundary:** Approving P02 scope does **not** authorize
  starting P02 or executing any gate during P01 closure.
