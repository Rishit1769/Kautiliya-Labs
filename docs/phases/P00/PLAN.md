# KL-P00 Plan — Remote Development Infrastructure and Execution Pipeline

## Objective

Implement, test, document, and validate a reliable, reproducible remote-first
development pipeline between the MacBook, staging VM jump host, NVIDIA GB10
workspace, and the GitHub repository. P00 is the only authorized phase.

## Approach (sequential, dependency-respecting)

1. **Verify repository & identity (P00.01–02):** read-only inspection of Git root,
   branch, remote, commit history, status, GitHub reachability, and configured
   identity/auth. Preserve existing work.
2. **Persistent SSH (P00.03):** configure aliases with `ProxyJump`, strict
   host-key checking, keepalives, ControlMaster persistence; validate permissions
   and non-interactive commands; no credential storage.
3. **GB10 audit (P00.04):** read-only hardware/software/permission/network audit;
   document verified values and unverified items; no installs/sudo/training.
4. **Remote workspace (P00.05):** initialize user-owned workspace; bootstrap
   shared Git history from existing MacBook `main` via Git bundle; create
   structure, `.gitignore`, `.venv` from system Python; commit on `phase/P00`.
5. **Remote execution scripts (P00.06):** local `scripts/infra/*`, config
   loader/template, remote health script + `AGENTS.md`; safe quoting, exit code
   preservation, transport vs remote failure separation.
6. **Persistent jobs (P00.07):** tmux-based project job runner with metadata,
   logs, status, attach, stop-only-own-job, secret redaction; CPU-only tests.
7. **Synchronization (P00.08):** rsync over SSH preview/approved pull/verify,
   excludes, no delete, conflict detection, checksum manifest, transfer log.
8. **Git workflow (P00.09):** remote local commits, bundle transfer scripts,
   review, ff-only integration with explicit approval, divergence detection.
9. **End-to-end verification (P00.10):** run all isolated suites and hygiene
   checks; record results; clean only own test artifacts; produce reports.
10. **Closure (owner-approved):** security review, sanitize unpublished history,
    externalize configuration, add privacy regression tests, mark P00 approved,
    fast-forward `main`, tag `kl-p00-complete`, publish approved refs only.

## Constraints and safety

- No sudo, no software installation, no system/config modifications (staging VM untouched).
- No model training, weight downloads, large dataset downloads, or architecture work.
- No destructive actions, no termination of unrelated processes, no interference
  with shared users; no credential exposure.
- No disabling SSH host-key verification; no hardcoded passwords; no private keys copied.
- No force pushes, no automatic pushes; no changes to `main`/GitHub without owner approval.
- Temporary isolated test artifacts authorized; only self-created artifacts cleaned up.
- Private infrastructure metadata must not appear in published history; original
  history backups stay private outside the repository.

## Out of scope

- Any ML framework installation, model work, dataset engineering.
- Phases P01–P15 (undefined; require separate approval).
- Modifying staging VM services or shared system configuration.

## Risks and mitigations

| Risk | Mitigation |
|---|---|
| Shared host resource contention | Read-only audit, CPU-only test jobs, no GPU work |
| SSH password auth expiring | ControlMaster persistence + interactive `connect.sh`; no stored secrets |
| Accidental local overwrite via sync | Dry-run required, conflict exit 3, no `--delete`, approval gate |
| Divergent Git histories | Bundle-only transfer with merge-base checks, exit 3, ff-only integration |
| Secret/private metadata leakage | Local config externalization, ignore/exclude rules, history sanitization scan, private backups |
| Accidental execution on MacBook | Scripts always target configured SSH alias and fail with 255 on transport failure |
