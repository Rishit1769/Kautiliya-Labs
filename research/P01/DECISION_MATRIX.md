# KL-P01.09 — Decision Matrix and Proposed Research Decisions

- **Document ID:** KL-P01-DM
- **Version:** 1.0
- **Status:** OWNER-APPROVED DECISIONS (2026-12-21) — amendments recorded
- **Research date:** 2026-12-21
- **Objective:** Transparent weighted comparison and structured proposed decisions per P01 protocol.
- **Methodology:** Criteria/weights/1–5 subjective scores are explicitly judgments based on evidence in P01 docs/`REFERENCES.md`; sensitivity notes included. Not scientific measurements.
- **Findings / Limitations / References / Unresolved:** Below.

## A. Base-model weighted matrix

Weights (sum 100%): code specialization 25, benchmark evidence 20, license/redistribution 20, size fit to ≤2B 15, context 10, ecosystem 10. Scores 1–5.

| Model | Code (25) | Bench (20) | License (20) | Size (15) | Context (10) | Ecosystem (10) | Weighted total /5 |
|---|---|---|---|---|---|---|---|
| Qwen2.5-Coder-1.5B-Instruct | 5 | 4 | 5 | 5 | 4 | 5 | **4.65** |
| Qwen3-1.7B | 3 | 4 | 5 | 4 | 4 | 5 | 4.00 |
| Yi-Coder-1.5B-Chat | 4 | 3 | 5 | 5 | 5 | 3 | 4.05 |
| SmolLM3-3B | 3 | 4 | 5 | 2 | 4 | 4 | 3.55 |
| Qwen3.5-2B | 3 | 4 | 5 | 3 | 5 | 4 | 3.80 |
| SmolLM2-1.7B-Instruct | 3 | 3 | 5 | 5 | 2 | 4 | 3.55 |
| DeepSeek-Coder-1.3B-Instruct | 4 | 3 | 3 | 5 | 3 | 3 | 3.50 |
| Phi-4-mini-instruct | 3 | 4 | 5 | 2 | 5 | 4 | 3.55 |
| Gemma 3 1B IT | 1 | 2 | 3 | 5 | 4 | 4 | 2.55 |
| CodeGemma-2B | 3 | 2 | 3 | 3 | 2 | 3 | 2.65 |
| StarCoder2-3B | 4 | 3 | 3 | 2 | 3 | 3 | 3.05 |

**Sensitivity:** If code specialization and benchmark evidence weights double
(40/30, license 10, size 10, ctx 5, eco 5), Qwen2.5-Coder-1.5B remains #1;
Qwen3.5-2B rises if context weighted higher, but size/license/tooling
uncertainty remains. If size fit weight is zero, Qwen3.5-2B and SmolLM3-3B become
more competitive but still require measured evidence. Scores are not measurements.

## B. Training methodology weighted matrix

Weights: evidence/expected benefit 30, risk/forgetting 20, memory/compute 15, complexity/tooling 15, reproducibility 10, small-model suitability 10.

| Method | Benefit (30) | Risk (20) | Resources (15) | Complexity (15) | Repro (10) | Suit (10) | Total |
|---|---|---|---|---|---|---|---|
| LoRA SFT | 4 | 4 | 5 | 5 | 5 | 5 | **4.55** |
| DoRA | 4 | 4 | 4 | 3 | 4 | 4 | 3.85 |
| QLoRA | 4 | 3 | 5 | 3 | 4 | 4 | 3.85 |
| Full SFT (control) | 5 | 2 | 2 | 4 | 5 | 4 | 3.75 |
| Selective layers | 3 | 3 | 4 | 3 | 3 | 3 | 3.15 |
| Continued pretraining | 4 | 3 | 1 | 2 | 4 | 3 | 2.95 |
| Distillation | 4 | 3 | 2 | 3 | 3 | 4 | 3.30 |
| DPO (post-SFT) | 3 | 3 | 3 | 3 | 4 | 3 | 3.15 |
| RLVR/GRPO | 4 | 2 | 2 | 2 | 3 | 2 | 2.60 |
| RLHF/PPO | 3 | 2 | 1 | 1 | 2 | 2 | 1.95 |

Recommendation: LoRA primary; DoRA/QLoRA secondary/fallback; full SFT control;
DPO/RLVR defer; RLHF reject. Sensitivity: if memory were constrained below 8 GB,
QLoRA would become primary; here ~79 GiB available favors BF16 LoRA for stability
and simplicity, subject to kernel validation.

## C. Owner-approved research decisions (2026-12-21)

All six decisions below were explicitly approved by the project owner with the
recorded amendments. Approval authorizes registration and P01 closure only; it
does not authorize P02 execution, training, downloads or installations.

### P01-D01 — Candidate shortlist with base/instruct comparison
- **Status:** APPROVED WITH AMENDMENTS.
- **Problem:** Which open-weight model(s) should be evaluated for code specialization?
- **Options:** Weighted matrix in section A (judgment scores, not measurements).
- **Approved:** Retain researched shortlist; evaluate relevant pretrained base
  and instruction-tuned variants; include Qwen2.5-Coder-1.5B base and instruct
  variants in the candidate evaluation plan; compare candidates with a
  standardized evaluation framework; defer final foundation-model selection
  until baseline measurements are available.
- **Restrictions:** No model finalized during P01; literature rankings are not
  measured performance; models above the preferred parameter limit require
  separate justification and owner approval before becoming primary candidates.
- **Confidence:** Medium (research judgment). **Required validation:** P02 Gate C
  standardized baseline measurements. **Approval:** OWNER-APPROVED WITH AMENDMENTS 2026-12-21.

### P01-D02 — BF16 LoRA primary methodology
- **Status:** APPROVED.
- **Problem:** Which adaptation methodology should be primary?
- **Options:** Methods compared in section B and `TRAINING_METHODOLOGIES.md`.
- **Approved:** BF16 LoRA supervised fine-tuning as primary candidate
  methodology with frozen pretrained foundation weights; controlled ablations
  for LoRA rank, target modules, learning rate and other consequential
  hyperparameters; unmodified foundation model as mandatory experimental
  control; DoRA or rank-stabilized LoRA as secondary candidates; QLoRA as
  conditional fallback after compatibility validation; full-parameter SFT as
  optional comparison only if separately justified and authorized.
- **Deferred:** Continued pretraining, knowledge distillation, DPO, RLVR/GRPO,
  multi-stage training curricula.
- **Authorization:** Approves methodology direction only, not execution of training.
- **Confidence:** Medium-high (evidence-based). **Required validation:** P02 Gate A
  compatibility and controlled ablations before any training authorization. **Approval:** OWNER-APPROVED 2026-12-21.

### P01-D03 — License-audited dataset strategy
- **Status:** APPROVED WITH AMENDMENTS.
- **Problem:** Which data sources, licensing controls and quality pipeline are acceptable?
- **Options:** Dataset comparison in `DATASET_RESEARCH.md` / `DATASET_COMPARISON.csv`.
- **Approved:** High-quality curated code and instruction data; execution-verified
  examples where applicable; programming-language and task diversity;
  deduplication and near-duplicate detection; public and private benchmark
  decontamination; general capability retention data; dataset provenance tracking.
- **Mandatory conditions:** Audit dataset-level licenses; audit underlying
  source-code licenses and provenance; review synthetic-data teacher-model terms
  and usage restrictions; track redistribution and derivative-use restrictions;
  exclude data with unresolved legal or provenance concerns from approved
  training mixtures; maintain reproducible dataset manifests and revision
  identifiers; keep private evaluation data isolated from training pipelines.
- **Note:** ~20% retention mixture remains an experimental hypothesis; no
  dataset downloads/processing during P01 closure.
- **Confidence:** Medium. **Required validation:** P02 Gate D audits/decontamination/QC. **Approval:** OWNER-APPROVED WITH AMENDMENTS 2026-12-21.

### P01-D04 — Evaluation framework with stricter acceptance gates
- **Status:** APPROVED WITH AMENDMENTS.
- **Problem:** How to measure improvements/retention credibly without leaderboard overfitting?
- **Options:** Multi-tier framework in `EVALUATION_RESEARCH.md`.
- **Approved:** Retain four tiers — A public benchmarks, B private held-out
  practical tasks, C general capability/instruction retention, D computational efficiency.
- **Mandatory amendments:** (1) pin model revisions, prompts, tokenizers,
  generation settings and benchmark versions; (2) establish reproducible
  foundation-model baselines; (3) paired base-versus-candidate comparisons where
  appropriate; (4) confidence intervals/statistical uncertainty; (5) define
  statistical tests and significance criteria before evaluating trained
  candidates; (6) report per-benchmark/task-category results; (7) prevent
  aggregates concealing per-suite regressions; (8) explicit per-suite regression
  limits; (9) separate development validation, model selection and final
  held-out testing; (10) prevent repeated optimization against final private
  test suite; (11) record benchmark contamination checks; (12) require
  reproducibility of material improvements.
- **Provisional targets:** ≥5 pp private practical pass@1 improvement and ≤2 pp
  aggregate general retention degradation — provisional research targets, not
  standalone release gates. Final per-suite thresholds, statistical procedures,
  sample sizes and release criteria require separate proposal/owner approval
  before fine-tuning; no additional thresholds invented.
- **Confidence:** Medium. **Required validation:** P02 Gate B harness/private
  suite design, variance/power analysis, approved thresholds. **Approval:** OWNER-APPROVED WITH AMENDMENTS 2026-12-21.

### P01-D05 — Preferred model size constraint
- **Status:** APPROVED.
- **Approved:** Primary target approximately 1.5B parameters; preferred upper
  limit 2B; larger models may be investigated as comparison references; final
  candidate selection must consider measured performance, computational
  requirements, inference efficiency and licensing. Larger models require
  separate owner approval before becoming primary candidates; do not silently relax.
- **Confidence:** Medium (research rationale; empirical optimality untested).
  **Required validation:** P02 Gate C baseline comparisons across sizes. **Approval:** OWNER-APPROVED 2026-12-21.

### P01-D06 — Sequential P02 validation scope
- **Status:** APPROVED WITH AMENDMENTS — planning direction only; **P02 NOT STARTED/NOT AUTHORIZED**.
- **Approved planning gates:** Gate A Environment compatibility (GB10 resource
  availability, isolated reproducible ML environment, approved ARM64/CUDA/PyTorch
  dependencies, model loading/inference capability). Gate B Evaluation
  infrastructure (approved harness, secure execution isolation, pinned
  benchmark revisions/configs, private held-out controls). Gate C Candidate
  baseline evaluation (base + instruction-tuned candidates, coding/retention/
  efficiency results, consistent conditions, propose final selection). Gate D
  Dataset feasibility and preparation planning (license/provenance audits,
  decontamination validation, preparation/QC procedures). Gate E Readiness
  review (consolidate findings, report blockers, request owner approval for
  subsequent development).
- **Authorization:** Approval of scope does not authorize starting P02 or
  executing any gate during P01 closure.
- **Approval:** OWNER-APPROVED WITH AMENDMENTS 2026-12-21.
