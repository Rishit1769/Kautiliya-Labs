# KL-P01 — Comprehensive Research, Literature Review and Existing Model Analysis

- **Document ID:** KL-P01-README
- **Version:** 1.0
- **Status:** Owner-approved and closed — research completed (2026-12-21)
- **Research date:** 2026-12-21
- **Branch:** `phase/P01` (baseline `2aa85c9`, tag `kl-p00-complete`; first commit `37593e7` registers KL-SEC-001)

## Objective

Build a scientifically grounded, reproducible research foundation for a
specialized small coding model (initial target ~1.5B parameters, preferred upper
limit ~2B) covering problem definition, literature, model landscape, historical
experiments, datasets, training methods, evaluation, and hardware feasibility.

## Scope and restrictions honored

Research and documentation only. No training, fine-tuning, GPU benchmarks,
model-weight or dataset downloads, framework installation, system changes, or
GitHub publication/merge occurred. All consequential recommendations are
proposed and await explicit owner approval. Historical experiment numbers are
treated as unverified references because original artifacts were not found.

## Deliverables index

| File | Milestone |
|---|---|
| `RESEARCH_METHODOLOGY.md`, `PROBLEM_DEFINITION.md` | P01.01 |
| `LITERATURE_REVIEW.md`, `REFERENCES.md` | P01.02 |
| `MODEL_LANDSCAPE.md`, `MODEL_COMPARISON.csv` | P01.03 |
| `HISTORICAL_EXPERIMENT_REVIEW.md` | P01.04 |
| `DATASET_RESEARCH.md`, `DATASET_COMPARISON.csv` | P01.05 |
| `TRAINING_METHODOLOGIES.md` | P01.06 |
| `EVALUATION_RESEARCH.md` | P01.07 |
| `HARDWARE_FEASIBILITY.md` | P01.08 |
| `RESEARCH_SYNTHESIS.md`, `DECISION_MATRIX.md`, `RISK_REGISTER.md`, `OPEN_QUESTIONS.md` | P01.09 |
| `P01_VERIFICATION.md`, `P01_FINAL_REPORT.md` | P01.10 |

## Headline recommendations (OWNER-APPROVED 2026-12-21 — WITH AMENDMENTS)

1. **Base-model shortlist:** Qwen2.5-Coder-1.5B-Instruct (primary), Qwen3-1.7B
   (secondary), Yi-Coder-1.5B-Chat (code-focused alternative), with SmolLM3-3B /
   Qwen3.5-2B as evaluated references pending compatibility evidence.
2. **Training methodology:** parameter-efficient supervised fine-tuning (LoRA;
   DoRA as secondary) with curated, decontaminated, execution-checked code
   instructions and a general-capability retention mix; full-parameter SFT as
   experimental control where feasible; defer RLVR/GRPO and preference methods
   to later stages; reject full RLHF for initial work.
3. **Data strategy:** assemble a small, license-audited, deduplicated mixture of
   permissively licensed code instructions and verifiable tasks; do not download
   or process datasets in P01.
4. **Evaluation:** EvalPlus (HumanEval+/MBPP+), MultiPL-E, LiveCodeBench
   (time-windowed), BigCodeBench-instruct subset, CRUXEval, DS-1000, plus a
   private held-out practical suite and retention suite with statistical CIs.
5. **Hardware:** analytical memory estimates indicate 1.5B BF16 LoRA fits
   comfortably in the ~79 GiB available unified memory envelope, but ARM64/CUDA
   kernel support and measured throughput remain unverified and must be tested
   only in an approved later phase.

## Key limitations

Literature search was web-enabled and verified against official model/dataset
cards and arXiv/paper pages where retrieved. Vendor benchmark numbers are
self-reported and not independently reproduced. No historical experiment
artifacts were available in the repository; all historical interpretations are
explicitly labeled.


## Owner approval (2026-12-21)

All six decisions P01-D01–P01-D06 were explicitly approved by the project owner
with amendments recorded in `DECISION_MATRIX.md` and `docs/DECISIONS.md`.
Approval covers research closure only: no foundation model is finalized, no
training or dataset processing is authorized, and P02 (Gates A–E) is approved
as planning direction only without execution authorization.
