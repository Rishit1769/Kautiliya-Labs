# KL-P01.09 — Open Questions and Unresolved Issues

- **Document ID:** KL-P01-OQ
- **Version:** 1.0
- **Status:** Open research register updated after owner approval
- **Research date:** 2026-12-21
- **Objective:** Track unresolved questions and assumptions that require artifacts, owner decisions or future experiments.
- **Methodology:** Consolidated from all P01 milestones; classified by required resolution path; no invented answers.
- **Findings / Limitations / References / Unresolved:** Below.

| ID | Question / Unknown | Why it matters | Resolution path | Status |
|---|---|---|---|---|
| OQ-01 | Where are the original Kautiliya v0.1/retraining/v0.2 artifacts (base models, configs, LoRA ranks, layer selection, schedules, datasets, per-task outputs, acceptance gates)? | Cannot verify historical figures or reuse evidence safely | Owner provides archived records; place metadata in tracked experiment metadata, bulk artifacts private | Open — blocker for historical reuse only |
| OQ-02 | Which base model / exact size should be tried first (Qwen2.5-Coder-1.5B vs Qwen3-1.7B vs Yi-Coder-1.5B vs 3B)? | Determines data/training plan and compute | P02 baseline evaluation on fixed public+private suites; owner selection | Open — proposal D01 |
| OQ-03 | Is 1.5B optimal vs 0.5B/2B/3B? | Size changes feasibility/cost/quality | Measure base models across sizes before training; owner review | Open |
| OQ-04 | Which candidate models/tokenizers load/run on GB10 aarch64/CUDA 13 after approved install? | Compatibility could block candidates | P02 approved dependency/environment smoke test; record versions/errors | Open — unverified |
| OQ-05 | Do PyTorch BF16, gradient checkpointing, PEFT LoRA/DoRA, and optional bitsandbytes NF4 work on GB10? | Core training stack and memory estimates depend on it | P02 compatibility validation and micro-benchmarks | Open — unverified |
| OQ-06 | What actual memory/throughput do models/optimizers achieve on GB10 under shared load? | Analytical estimates are not measurements | Approved P02 profiling with lightweight test jobs | Open |
| OQ-07 | Which exact public datasets pass license/provenance review for derivative distribution? | Legal risk of generated datasets/teacher terms | Legal/provenance audit; prefer Apache/MIT/CC-BY; document exceptions | Open |
| OQ-08 | What is the final balanced language/data mixture and retention mix? | Strongly affects specialization vs forgetting | Pilot ablations in approved later phase; pre-register ratios | Open |
| OQ-09 | How large/representative should private held-out practical suite be, and who authors it? | Needed for credible non-public evaluation | Design 150–300 tasks across capabilities; internal review; keep private | Open |
| OQ-10 | What acceptance thresholds are appropriate (pass@1 gain, retention drop, efficiency)? | Provisional ±5pp/≤2pp are proposals only | Owner approves after P02 variance study | Open |
| OQ-11 | Are unverified 2026 small models (Granite 4.2 3B, Ministral 3 3B, LFM3 1.7B, etc.) relevant candidates? | Might be competitive but not primary-source verified here | Official card/spec verification in update pass | Open |
| OQ-12 | Does Qwen3-1.7B context equal 32,768 or 40,960? | Affects long-context planning | Inspect exact pinned revision config/model card in P02 | Open — source discrepancy noted |
| OQ-13 | What are effective vs advertised context quality for 128K/262K candidates? | Long context may be marketing-limited | Evaluate long-context tasks in P02/later; do not assume advertised=effective | Open |
| OQ-14 | What are OpenAI usage-policy implications of Magicoder/CodeFeedback subsets? | Could restrict commercial use/derivatives | Legal review; consider self-generated/permissive-only data | Open |
| OQ-15 | Should P02 include a tiny base-model benchmark before any dataset download? | Minimizes wasted downloads/work | Owner approves P02 scope; likely yes | Awaiting owner |

## Explicit assumptions

- P00 hardware audit values are historical snapshots; live resource availability may differ.
- Target 1.5B and preferred max 2B are working constraints, not proven optimum.
- Vendor-reported model benchmarks are unverified locally and may use different evaluators.
- No original historical experiment files exist in the current repo until provided.

## Items intentionally not fabricated

Missing historical details (base model, dataset composition, LoRA rank/targets,
training time, schedules, checkpoint selection, contamination findings) are
marked Unknown in `HISTORICAL_EXPERIMENT_REVIEW.md`.


## Closure update after owner approval (2026-12-21)

- **OQ-02 (model selection):** resolved as defer final selection until P02
  baseline measurements; include base/instruct variants (P01-D01).
- **OQ-03 (size optimality):** size constraint approved (P01-D05: ~1.5B target,
  2B ceiling); empirical optimality still to be tested in P02.
- **OQ-04/OQ-05/OQ-06 (GB10 compatibility/throughput):** remain open; addressed
  in P02 Gate A, not executed during P01.
- **OQ-07/OQ-08/OQ-14 (licenses, mixture, teacher terms):** mandatory audit
  conditions approved (P01-D03); remain open until Gate D.
- **OQ-09/OQ-10 (private suite/thresholds):** framework and 12 amendments
  approved (P01-D04); suite and numerical thresholds remain to be proposed and
  approved before fine-tuning.
- **OQ-15 (P02 scope):** planning direction approved with Gates A–E (P01-D06);
  execution still requires explicit owner authorization. P02 NOT STARTED.
- OQ-01 (historical artifacts), OQ-11 (unverified 2026 models), OQ-12 (context
  discrepancy), OQ-13 (effective vs advertised context) remain open.
