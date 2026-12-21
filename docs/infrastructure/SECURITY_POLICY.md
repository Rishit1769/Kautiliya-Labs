# KL-SEC-001 — Permanent Non-Negotiable Security Policy

**Status: PERMANENT — NON-NEGOTIABLE — APPLIES TO ALL PHASES**

This policy applies to all current and future Kautiliya Labs phases, scripts,
agents, contributors and automated workflows. It cannot be waived, overridden,
or weakened by any script, configuration, prompt, or workflow.

## Mandatory rules

1. **Never authenticate personal GitHub accounts on GB10.**
   No `gh auth login`, GitHub device/browser flow, GitHub credential entry,
   `git credential` approval, or any GitHub account login may occur on the GB10
   or in the remote workspace.
2. **Never transfer GitHub credentials to GB10.**
   Never copy or expose personal access tokens, OAuth tokens, private SSH keys,
   GitHub CLI credentials/config (`~/.config/gh/`), credential stores
   (`~/.git-credentials`, `~/.netrc`, keychains), agent sockets, or environment
   tokens (`GH_TOKEN`, `GITHUB_TOKEN`) to the GB10 or remote workspace.
3. **SSH agent forwarding is permanently disabled for project connections.**
   Project SSH host aliases must contain `ForwardAgent no`, and project scripts
   must pass `-o ForwardAgent=no` explicitly. The remote environment must not
   receive `SSH_AUTH_SOCK`.
4. **All GitHub authentication and publication occurs exclusively on the MacBook.**
   The MacBook is the only environment permitted to hold GitHub CLI credentials,
   authenticate to GitHub, configure GitHub remotes, or run `git push` /
   release publication. The remote workspace has no GitHub remote and never
   pushes.
5. **No exceptions.** If a task requires violating KL-SEC-001, stop, do not
   proceed, and report the issue to the project owner.

## Enforcement and verification

- **Verify compliance during P00 closure and during every subsequent phase
  verification.** Run:
  ```bash
  bash tests/infra/verify_kl_sec_001.sh
  ```
  It is also included automatically in `bash tests/infra/verify_end_to_end.sh`.
- Compliance checks cover:
  - policy registration in `AGENTS.md`, `docs/DECISIONS.md`, this document and
    infrastructure guides;
  - effective `ssh -G` `forwardagent no` for configured staging and remote aliases;
  - explicit `-o ForwardAgent=no` in project SSH helpers/scripts;
  - remote `SSH_AUTH_SOCK` unset;
  - remote workspace has zero Git remotes and no GitHub CLI credential config or
    Git credential stores;
  - no GitHub token environment variables in remote command environment;
  - all GitHub remotes/publication configuration exists only on the MacBook.
- Any failure blocks publication and phase completion. Do not publish, rewrite,
  or work around a failure. Stop and report to the project owner.

## Related decisions

- `docs/DECISIONS.md` — D-010 (interactive authentication only), D-011
  (sanitized public history/configuration), **D-013 (KL-SEC-001)**.
- `docs/infrastructure/SSH_SETUP.md`, `GIT_WORKFLOW.md`, `STORAGE_POLICY.md`,
  `REMOTE_WORKFLOW.md`, `TROUBLESHOOTING.md`.
