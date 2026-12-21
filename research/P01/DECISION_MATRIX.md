# KL-P01.09 — Decision Matrix and Proposed Research Decisions

- **Document ID:** KL-P01-DM
- **Version:** 1.0
- **Status:** PROPOSED — AWAITING OWNER APPROVAL (none approved)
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

## C. Proposed research decisions (PROPOSED — AWAITING OWNER APPROVAL)

### P01-D01 — Base-model shortlist
- **Problem:** Which open-weight model(s) should be evaluated for code specialization?
- **Options:** See weighted matrix above.
- **Evidence:** R15–R25; model cards; license/context/size data.
- **Advantages of recommendation:** Qwen2.5-Coder-1.5B directly targets code, fits size, Apache-2.0, strong tooling; Qwen3-1.7B/Yi-Coder diversify alternatives.
- **Disadvantages/risks:** Vendor benchmark bias; older base for Qwen2.5-Coder; Qwen3-1.7B actual size >2B; ARM64 compatibility unverified.
- **Recommendation:** Shortlist Qwen2.5-Coder-1.5B-Instruct (#1), Qwen3-1.7B (#2), Yi-Coder-1.5B-Chat (#3); evaluate SmolLM3-3B/Qwen3.5-2B as conditional references.
- **Confidence:** Medium. **Required validation:** P02 base-model benchmark on EvalPlus + private suite + compatibility smoke test. **Approval:** PROPOSED — AWAITING OWNER APPROVAL.

### P01-D02 — Primary training methodology
- **Problem:** Which adaptation method maximizes evidence-based benefit per risk/cost?
- **Options:** LoRA, QLoRA, DoRA, full SFT, others (matrix B).
- **Evidence:** R7–R14; P00 hardware envelope.
- **Advantages/risks of LoRA:** low memory/forgetting risk, mature tooling; potential underfitting vs full SFT; adapter rank/LR unknown.
- **Recommendation:** LoRA SFT primary; DoRA secondary; QLoRA fallback; full SFT control.
- **Confidence:** Medium-high. **Required validation:** controlled LoRA vs base; kernel/memory/throughput validation. **Approval:** PROPOSED.

### P01-D03 — Dataset sourcing and decontamination
- **Problem:** Which data sources and pipeline can safely improve code capability without leakage/license risk?
- **Options:** Magicoder OSS-Instruct-75K, CodeFeedback-Filtered-Instruction, custom synthetic, APPS/CodeContests subsets, The Stack v2 continued pretraining.
- **Evidence:** R35–R39; synthetic provenance caveats.
- **Recommendation:** License/provenance audit + custom/curated mixture from Magicoder/CodeFeedback + generated execution-verified tasks; strict decontamination; no The Stack v2/continued pretraining initially.
- **Risks:** Teacher terms, synthetic bias, contamination. **Confidence:** Medium. **Required validation:** legal/provenance audit, decontamination report, small pilot. **Approval:** PROPOSED.

### P01-D04 — Evaluation framework and acceptance thresholds
- **Problem:** How to measure improvement and retention credibly?
- **Options:** single benchmark vs multi-tier framework; metrics pass@1 vs pass@k.
- **Recommendation:** adopt multi-tier framework in `EVALUATION_RESEARCH.md`; proposed provisional gates ≥5 pp private-suite pass@1 improvement and ≤2 pp retention drop (owner must approve/adjust).
- **Confidence:** Medium. **Required validation:** pilot variance/CIs, private suite design, contamination audit. **Approval:** PROPOSED.

### P01-D05 — Target parameter size
- **Problem:** Is ~1.5B (max 2B) optimal?
- **Evidence:** P01 literature/model landscape; no measured Kautiliya performance comparisons.
- **Recommendation:** Keep 1.5B as primary target for initial experiments; treat 2B as soft ceiling; retain 3B only as reference until measured evidence shows otherwise.
- **Confidence:** Medium-low (untested). **Required validation:** P02 base benchmark comparison across 0.5B/1.5B/2B/3B (no training required initially). **Approval:** PROPOSED.

### P01-D06 — P02 scope
- **Problem:** What should follow P01?
- **Recommendation:** P02 = approved environment compatibility validation + evaluation harness + baseline scoring + dataset license/decontamination preparation, before any fine-tuning; no P02 start until owner approves.
- **Confidence:** Medium-high. **Approval:** PROPOSED — AWAITING OWNER APPROVAL.
