# KL-P01.09 — Research Synthesis and Recommendations

- **Document ID:** KL-P01-09
- **Version:** 1.0
- **Status:** Owner-approved synthesis and decisions (2026-12-21)
- **Research date:** 2026-12-21
- **Objective:** Consolidate findings into shortlists, strategy, feasibility, risks, hypotheses and future acceptance criteria.
- **Methodology:** Cross-milestone synthesis; weighted decision matrices in `DECISION_MATRIX.md`; evidence references R1–R40. Scores are subjective judgments, not measurements.
- **Findings / Limitations / References / Unresolved:** See summary and linked registers.

## 1. Ranked base-model shortlist (OWNER-APPROVED WITH AMENDMENTS — P01-D01)

1. **Qwen2.5-Coder-1.5B-Instruct** — code-specialized, 1.54B, Apache-2.0, 32K ctx, mature ecosystem; best size/specialization fit; older than 2026/2025 models but direct task match.
2. **Qwen3-1.7B** — newer general small model with hybrid thinking and strong small-model ecosystem; ~2.03B actual slightly exceeds preferred max; needs code-specific evaluation.
3. **Yi-Coder-1.5B-Chat** — code-specialized 1.48B, 128K ctx, 52 languages, Apache-2.0; smaller ecosystem than Qwen.
4. **SmolLM3-3B** — fully open recipe/checkpoints; 3.08B comparison reference (over target).
5. **Qwen3.5-2B** — newest 2.27B hybrid multimodal, Apache-2.0; conditional pending architecture/framework compatibility and owner decision on >2B size.
Not shortlisted for primary: SmolLM2-1.7B (8K ctx, less code-specialized), DeepSeek-Coder-1.3B (older/license), Phi-4-mini (3.8B), Gemma 3 1B (weak coding/license), CodeGemma-2B (base-only), StarCoder2-3B (3B base-only).

## 2. Training methodology candidates (OWNER-APPROVED — P01-D02, direction only)

- Primary: **LoRA SFT** with frozen BF16 base, curated decontaminated code+retention mixture, validation-selected rank/target modules/LR.
- Secondary: **DoRA** (or rank-stabilized LoRA) if LoRA quality insufficient; **QLoRA** only as memory fallback after kernel validation.
- Control: base model unchanged; optionally full-parameter SFT if compute permits for comparison.
- Defer: continued pretraining, distillation, DPO, RLVR/GRPO, multi-stage curricula.
- Reject initially: full RLHF/PPO.

## 3. Preliminary dataset strategy (OWNER-APPROVED WITH AMENDMENTS — P01-D03)

Audit and decontaminate permissive code instruction corpora (Magicoder OSS-Instruct-75K, CodeFeedback-Filtered-Instruction) plus self-generated execution-verified debugging/unit-test tasks; balanced multi-language coverage with Python+JS/TS+Java+C/C+++SQL; 20% general/retention mix; strict no-benchmark-training and private held-out suite creation. No datasets downloaded.

## 4. Evaluation framework (OWNER-APPROVED WITH AMENDMENTS — P01-D04)

Tier A public: EvalPlus (HumanEval+/MBPP+), LiveCodeBench time-windowed, BigCodeBench subset, MultiPL-E subset, CRUXEval, DS-1000 subset. Tier B private held-out practical suite (150–300 tasks). Tier C general retention (IFEval-style/math/logic/general QA). Tier D efficiency metrics. Report pass@1/pass@k with 95% CIs, paired base-vs-candidate deltas, contamination audits, fixed prompts/templates/versions.

## 5. Preliminary hardware feasibility assessment

Analytical estimates: 1.5B BF16 LoRA weights+adapter states ~3–4 GB plus activations fits the ~79 GiB available-based envelope with margin; full SFT states ~24–32 GB at 1.5B–2B plus activations is plausible but riskier; 3B full SFT tight. GB10 ARM64/CUDA 13 kernel compatibility for PyTorch/PEFT/bitsandbytes/FlashAttention is **Unverified** and is the primary risk, not raw memory. No measured throughput exists; actual training performance must be measured in an approved later phase.

## 6. Historical experiment lessons

Historical scores are unverified references. Learnings: combined scores can hide per-suite regression; acceptance gates need explicit per-suite floors and retention metrics; small deltas require statistical rigor; recover all original configs/artifacts before reusing any recipe. No invented explanations.

## 7. Research gaps

- No original Kautiliya experiment artifacts/configs/labels.
- No local GB10 hardware/software compatibility or throughput measurements.
- Private practical benchmark and retention suite not yet built.
- Dataset licensing/provenance audit and exact mixture not finalized.
- Insufficient evidence to select final base model or LoRA hyperparameters.

## 8. Proposed future acceptance criteria (for owner approval in P02)

1. Base comparison on fixed eval protocol including public + private suites with CIs.
2. Candidate improvement over its base on private practical code suite ≥5 pp absolute pass@1 (proposed; owner to set) and no regression >2 pp on retention suite (proposed).
3. No benchmark contamination above audited threshold; decontamination report.
4. Reproducible configs, pinned revisions, seeds, logs, and clean security compliance (KL-SEC-001/verify suite pass).
5. Deterministic checkpoint selection and documented failure modes.
6. Owner-approved license/data provenance review before any training.

## 9. Recommended KL-P02 scope (proposed)

Only after explicit approval: environment compatibility feasibility (install approved dependencies into remote `.venv`), finalize candidate shortlist and evaluation harness, acquire license-cleared small datasets/private task suite, run baseline evaluations (no fine-tuning until dependencies/benchmarks validated), then pilot LoRA vs base under controlled protocol. Do not begin P02 now.

## Technical and legal risks

See `RISK_REGISTER.md`. Unresolved items: `OPEN_QUESTIONS.md`. Decisions: `DECISION_MATRIX.md`.


## Owner approval amendment summary (2026-12-21)

- **P01-D01 (APPROVED WITH AMENDMENTS):** retain shortlist; include base and
  instruct variants (including Qwen2.5-Coder-1.5B base + instruct); standardized
  evaluation; defer final selection until baseline measurements; rankings are
  not measured performance; >2B primary candidates need separate approval.
- **P01-D02 (APPROVED):** BF16 LoRA primary, frozen base, controlled
  hyperparameter ablations, base model control; DoRA/rank-stabilized secondary;
  QLoRA conditional fallback; full SFT optional separately authorized; deferred
  continued pretraining/distillation/DPO/RLVR/GRPO/multi-stage. Direction only,
  not execution authorization.
- **P01-D03 (APPROVED WITH AMENDMENTS):** license/provenance audits, teacher
  terms review, redistribution restriction tracking, exclusion of unresolved
  data, reproducible manifests/revisions, private eval isolation; 20% retention
  mix remains hypothesis; no downloads/processing in P01 closure.
- **P01-D04 (APPROVED WITH AMENDMENTS):** 12 mandatory amendments recorded in
  `EVALUATION_RESEARCH.md`; provisional ≥5 pp practical gain / ≤2 pp retention
  drop targets are not standalone release gates; final thresholds/tests/sample
  sizes require approval before fine-tuning.
- **P01-D05 (APPROVED):** ~1.5B target, 2B soft ceiling; larger only as
  references; >2B primary candidates require separate approval.
- **P01-D06 (APPROVED WITH AMENDMENTS — planning only):** sequential Gates A–E
  approved as planning direction; P02 is **NOT STARTED** and no gate may be
  executed without explicit authorization.
