# Git Workflow (KL-P00.09)

## Branch strategy

| Branch | Purpose |
|---|---|
| `main` | Approved stable code. Present on MacBook and GitHub. **Never auto-pushed; integration requires owner approval.** |
| `dev` | Active development branch on the remote workspace. |
| `phase/*` | Phase deliverables. P00 work is on `phase/P00` (kept after closure). |
| `experiment/*` | Isolated experiments where required. |

P00 deliverables were committed on `phase/P00` on the remote workspace and
transferred to the MacBook `phase/P00` branch via Git bundles. On owner approval,
the sanitized `phase/P00` was fast-forwarded into `main`, annotated tag
`kl-p00-complete` was created, and only `main` + tag were pushed to GitHub.

## KL-SEC-001 — GitHub authentication boundary (permanent, non-negotiable)

- **Never authenticate personal GitHub accounts on the remote workspace.**
- **Never transfer** personal access tokens, OAuth tokens, private SSH keys,
  GitHub CLI credentials/config, `.git-credentials`, `.netrc`, keychains or agent
  sockets to the remote workspace.
- **SSH agent forwarding is disabled** (`ForwardAgent no`, `-o ForwardAgent=no`).
- **All GitHub authentication and publication occurs exclusively on the
  MacBook.** The remote workspace has no GitHub remote and never runs `git push`.
- Applies to all current and future phases/scripts/agents/workflows; verify with
  `tests/infra/verify_kl_sec_001.sh` during P00 closure and every subsequent
  phase verification. Any failure blocks publication. Canonical policy:
  `docs/infrastructure/SECURITY_POLICY.md` (decision D-013).

## Repositories and identity

- **MacBook:** local repository with `origin` pointing to the GitHub repository;
  authentication handled by GitHub CLI keyring over HTTPS. Git identity is
  configured (published baseline commit unchanged; unpublished P00 commits use
  the owner's GitHub noreply identity for author and committer).
- **Remote workspace:** local Git history only. No remotes configured; no
  GitHub credentials; never pushes. Repo-local Git identity uses the owner's
  GitHub noreply identity.
- Local filesystem paths and personal email addresses are intentionally not
  recorded in public documentation.

## Transferring remote commits to the MacBook (Git bundle)

```bash
./scripts/git/fetch-remote.sh <branch>            # bundle download -> refs/remotes/gb10/<branch>
./scripts/git/review-remote.sh <branch>           # read-only commit/log/diffstat review
./scripts/git/integrate-remote.sh <branch> --yes  # ff-only integration; requires clean tree
```

Mechanism:
1. On the remote workspace: `git bundle create /tmp/kl-bundle.XXXXXX refs/heads/<branch>`.
2. `scp` the bundle to a local temp dir; remote temp bundle removed on exit.
3. `git fetch <bundle> refs/heads/<branch>:refs/remotes/gb10/<branch>`.
4. Compare local branch `<branch>`:
   - no local branch → new remote ref available (exit 0)
   - fast-forward possible → prints incoming commits (exit 0)
   - identical/ahead → up to date (exit 0)
   - **diverged** → prints left/right log and exits **3**
   - **unrelated histories** → exits **2**
5. `review-remote.sh` shows commit metadata, full stat and diffstat; warns on divergence.
6. `integrate-remote.sh <branch> --yes` requires current branch match, clean
   working tree, and remote ref descendant of HEAD. It runs
   `git merge --ff-only refs/remotes/gb10/<branch>`. No merge commits, no
   conflict auto-resolution, no pushes. Without `--yes` it refuses.

These scripts read `KL_REMOTE_HOST` / `KL_REMOTE_DIR` from `configs/local.env`
via `scripts/lib/common.sh`.

## Bootstrapping MacBook → remote workspace

```bash
git bundle create /tmp/kautiliya-labs-main.bundle main
# transfer bundle to the remote workspace, then:
git init && git fetch /tmp/kautiliya-labs-main.bundle refs/heads/main:refs/heads/main
git checkout main && git checkout -b dev
```

Preserves shared ancestry with the published baseline commit without copying
GitHub credentials.

## P00 sanitization and history rewrite

Before publication, the unpublished P00 history (descendant of baseline
`914a1db`) was reviewed for private infrastructure metadata. The original
history was backed up privately outside the repository (bundle + original
detailed audit + private record, restrictive permissions, never published).
The unpublished P00 history was then rebuilt from baseline with sanitized
content, preserving meaningful commit structure. The published baseline commit
was not modified; no force-push was needed because the rewritten commits had
never been published. `main` was fast-forwarded to the sanitized closure commit.
Private backup references/bundles are excluded from Git and rsync.

## Interaction with rsync synchronization

- Git carries commit history, source code and docs; rsync carries approved
  non-Git deliverables/artifacts only.
- Do not independently commit the same content twice. If a file arrives both via
  a Git bundle and sync, the Git commit is authoritative; review with
  `git status` before committing. Synced tracked files should be clean before
  integration (integrate refuses dirty trees).
- Runtime jobs record `GIT_COMMIT` to associate experiments with commits.
- Sync excludes `experiments/`; experiment metadata tracking is handled by Git
  ignore exceptions (`experiments/*/metadata.json`, `README.md`).

## Excluded artifacts

`.gitignore` excludes credentials/env files, SSH keys, `.venv/`, local/private
configuration, private audits/reports, bundle backups, raw/processed datasets,
model weights/checkpoints/exports, caches, `runs/`, `logs/`, experiment outputs
(except metadata/README), temp files. Verified via `git check-ignore` on the
remote workspace and privacy regression tests.

## Verification

`bash tests/infra/verify_git_workflow.sh` (15 checks): isolated remote commit
transfer, shared ancestry, review, `--yes` gating, fast-forward integration,
divergence detection/refusal, ignore rules, no remote/push.
`bash tests/infra/verify_config_and_privacy.sh` additionally scans every
unpublished commit and historical blob for private identifiers/secrets.
