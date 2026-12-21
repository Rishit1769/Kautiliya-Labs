# KL-P01.09 — Technical, Legal and Research Risk Register

- **Document ID:** KL-P01-RISK
- **Version:** 1.0
- **Status:** Research risk assessment — updated for owner-approved closure (risks remain open)
- **Research date:** 2026-12-21
- **Objective:** Identify and classify technical, legal/licensing and research risks with mitigations/owners.
- **Methodology:** Evidence review across P01 docs; likelihood/impact H/M/L; no fabricated risk measurements.
- **Findings / Limitations / References / Unresolved:** Below.

| ID | Category | Risk | Likelihood | Impact | Evidence / trigger | Mitigation | Residual |
|---|---|---|---|---|---|---|---|
| R-01 | Security | GitHub credentials/agent forwarded to remote host | Low (policy enforced) | Critical | KL-SEC-001; verify test | Never auth GitHub on GB10, no tokens/keys; `ForwardAgent no`; E2E `verify_kl_sec_001.sh` | Low |
| R-02 | Security/Privacy | Sensitive infra details committed | Low | High | P00 sanitization tests | Keep local config/private dirs ignored; run privacy suite before commits | Low |
| R-03 | Hardware/Software | PyTorch/PEFT/bitsandbytes/FlashAttention not compatible with aarch64/CUDA13/GB10 | Medium-High | High | No GB10 ML stack installed; P00 audit | Verify in approved P02; consider SDPA fallback; avoid QLoRA if NF4 unsupported | Medium |
| R-04 | Resource | Unified memory shared with other workloads; OOM/contention | Medium | High | P00 audit showed shared GPU processes, ~79GiB available at snapshot | Check `nvidia-smi`/`free` before jobs; prefer LoRA; batch/seq controls; coordinate owner | Medium |
| R-05 | Legal/Licensing | Training on datasets with unclear/restrictive terms (teacher OpenAI outputs, DeepSeek/OpenRAIL/Gemma terms, Stack v2 mixed licenses) | Medium | High | R20-R25,R35-R39 | License audit before download; prefer Apache-2.0/MIT; document provenance; owner legal approval | Medium |
| R-06 | Data contamination | Public benchmark leakage in training data | High if naive | High | HumanEval/MBPP widely in pretraining; synthetic sets may contain overlaps | Decontaminate all training vs all benchmarks; use LiveCodeBench time-window, private held-out suite | Medium |
| R-07 | Research validity | Vendor benchmark claims don't reproduce locally | High | Medium | Benchmark scaffolding differences documented | Independent harness, pinned versions, CIs, paired comparisons | Medium |
| R-08 | Training | Catastrophic forgetting/general ability regression | Medium | High | LoRA/adaptation literature; limited 1.5B-specific evidence | Low LR, LoRA/DoRA, retention mix + retention suite, early stopping | Medium |
| R-09 | Evaluation | Small sample/noisy benchmarks mislead decisions | Medium | Medium | Small suites (48/440 historical; 164 HumanEval) | Report CIs, multi-sample pass@k, private suite ≥150 tasks, pre-register thresholds | Low-Medium |
| R-10 | Historical | Missing original experiment artifacts prevents valid reuse | High (currently missing) | Medium | P01.04 Unknown fields | Recover logs/configs from owner; never assume hyperparameters; rerun baselines | Medium |
| R-11 | Model choice | 1.5B target suboptimal vs 2B/3B or 0.5B | Medium | Medium | No local measurements; vendor trends suggest data/method matters | P02 baseline comparison across sizes; owner re-evaluates target | Medium |
| R-12 | Tooling | New architectures (Qwen3.5 Gated DeltaNet, multimodal) unsupported | Medium for Qwen3.5 | Medium | Very recent 2026 model, transformers version dependency | Prefer mature architecture initially; verify support before selecting | Medium |
| R-13 | Data quality | Synthetic instruction homogeneity/bias | High | Medium | R37/R38 teacher-generated, filtered/evolved | Diversity sampling, execution verification, decontam, held-out human review | Medium |
| R-14 | Security of code execution | Evaluation/training executes untrusted generated code | Medium | High | Benchmarks/datasets run code | Sandboxed isolated runner, resource limits, no host secrets/network; deferred to approved phase | Medium |
| R-15 | Scope/timeline | Over-broad scope delays learning | Medium | Medium | Many methods/datasets/benchmarks | Start with shortlist + LoRA + private suite; stage methods | Low |

## Legal/license watchlist

- **Qwen2.5-Coder/Qwen3/Qwen3.5/Yi-Coder/SmolLM:** Apache-2.0 (permissive; attribution/NOTICE).
- **Gemma/CodeGemma:** Gemma Terms + Prohibited Use Policy (custom, gated); legal review before derivatives/distribution.
- **DeepSeek-Coder:** DeepSeek Model License with use-based restrictions (pass-through).
- **StarCoder2:** BigCode OpenRAIL-M v1 with attachment use restrictions; not OSI-approved.
- **Phi-4-mini:** MIT code/weights; synthetic data provenance terms should be reviewed.
- **Magicoder/CodeFeedback/CodeContests/APPS:** dataset card licenses are not the whole story (teacher/upstream terms); APPS data CC BY-SA 3.0 (share-alike), CodeContests CC BY 4.0, Magicoder MIT metadata + OpenAI policy, CodeFeedback Apache-2.0 + OpenAI subset caveat.
- **The Stack v2:** mixed permissive/no-license files, original licenses apply, gated Software Heritage terms; high legal/ops risk.


## Owner approval note (2026-12-21)

Risks above remain open and are not resolved by research approval. P01-D01–D06
approve the research direction and planning gates only; Hardware/kernel
compatibility, dataset/license audits, private evaluation construction,
historical artifact recovery and statistical gate definition must still be
validated in P02 Gates A–E before any training. KL-SEC-001 remains mandatory.
