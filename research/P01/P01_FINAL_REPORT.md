# KL-P01 — Final Execution Report

- **Document ID:** KL-P01-FINAL
- **Version:** 1.0
- **Status:** **KL-P01: APPROVED — COMPLETED** (local closure; GitHub publication from MacBook verified separately in closure report)
- **Research date:** 2026-12-21
- **Baseline verified:** `main`/`phase/P00` at `2aa85c9596c21f59fff6f06dac8d4fbf88b30dd5`, tag `kl-p00-complete`; research branch `phase/P01` from baseline; KL-SEC-001 policy commit `37593e7`; no push/merge.
- **Objective / Methodology / Findings / Limitations / References / Open questions:** See linked P01 docs and `REFERENCES.md`.

## 1. Executive summary

P01 completed all ten research milestones for a specialized small coding model.
The primary proposed base model is **Qwen2.5-Coder-1.5B-Instruct**, with
**Qwen3-1.7B** and **Yi-Coder-1.5B-Chat** as shortlisted alternatives and 3B
models as references. The proposed method is **LoRA SFT** on curated,
license-audited, decontaminated code + retention data, with DoRA secondary,
QLoRA as a compatibility-dependent fallback, and full SFT as control. A
multi-tier evaluation framework and analytical hardware feasibility assessment
are provided. No training, installs, downloads, GPU benchmarks, push or merge
occurred. All recommendations are proposals awaiting owner approval.

## 2. Milestone completion table

| Milestone | Deliverable | Status |
|---|---|---|
| KL-P01.01 | PROBLEM_DEFINITION.md, RESEARCH_METHODOLOGY.md | Verified |
| KL-P01.02 | LITERATURE_REVIEW.md, REFERENCES.md (40 sources) | Verified |
| KL-P01.03 | MODEL_LANDSCAPE.md, MODEL_COMPARISON.csv | Verified |
| KL-P01.04 | HISTORICAL_EXPERIMENT_REVIEW.md | Verified with explicit unverified status for supplied historical numbers |
| KL-P01.05 | DATASET_RESEARCH.md, DATASET_COMPARISON.csv | Verified |
| KL-P01.06 | TRAINING_METHODOLOGIES.md | Verified |
| KL-P01.07 | EVALUATION_RESEARCH.md | Verified |
| KL-P01.08 | HARDWARE_FEASIBILITY.md | Verified analytical (compatibility unmeasured) |
| KL-P01.09 | RESEARCH_SYNTHESIS.md, DECISION_MATRIX.md, RISK_REGISTER.md, OPEN_QUESTIONS.md | Verified; six decisions OWNER-APPROVED with amendments |
| KL-P01.10 | P01_VERIFICATION.md, P01_FINAL_REPORT.md | Verified |

## 3. Research source inventory

40 sources (`REFERENCES.md`): foundational architecture/scaling/attention
(R1–R6), PEFT/alignment (R7–R14), official model reports/cards (R15–R25),
benchmarks/evaluation (R26–R34), code datasets (R35–R39) and EvalPlus tooling
(R40), all accessed 2026-12-21. Vendor-reported numbers are clearly labeled; no
fabricated papers/results.

## 4. Key scientific findings

- Data quality/quantity and recipe matter strongly at small scale; small models
  are often data-limited (R2,R3,R18,R19).
- Code-pretrained small models outperform general models of similar size on code
  tasks, while general small models often lead on broad instruction/reasoning
  (R15–R25).
- LoRA/DoRA/QLoRA reduce memory/forgetting vs full SFT; QLoRA and RLVR require
  kernel/verifier infrastructure not yet verified on GB10 (R7–R9,R12–R14).
- Benchmark saturation/contamination (HumanEval/MBPP) necessitates EvalPlus,
  LiveCodeBench time windows, private held-out suites and statistical reporting
  (R26–R34).

## 5. Ranked model candidate shortlist (OWNER-APPROVED WITH AMENDMENTS — P01-D01)

1. `Qwen/Qwen2.5-Coder-1.5B-Instruct` (1.54B, Apache-2.0, 32K ctx)
2. `Qwen/Qwen3-1.7B` (~2.03B actual, Apache-2.0, hybrid thinking; slightly >2B)
3. `01-ai/Yi-Coder-1.5B-Chat` (1.48B, Apache-2.0, 128K ctx, 52 languages)
4. `HuggingFaceTB/SmolLM3-3B` (3.08B reference, fully open recipe)
5. `Qwen/Qwen3.5-2B` (2.27B conditional, new hybrid architecture/multimodal, 262K ctx)

Weighted matrix: `DECISION_MATRIX.md`; scores are subjective judgments, not
measurements. Final selection requires P02 validation and owner approval.

## 6. Training methodology recommendations (OWNER-APPROVED — P01-D02, direction only)

Primary: **LoRA SFT** (BF16 frozen base, validation-selected rank/targets/LR,
curated code+retention data). Secondary: **DoRA** (or rank-stabilized LoRA);
**QLoRA** fallback only if NF4/ARM64 kernel support is validated. Experimental
control: unmodified base; full SFT if feasible. Defer: continued pretraining,
distillation, DPO, RLVR/GRPO, multi-stage curricula. Reject initially: RLHF/PPO.

## 7. Dataset recommendations (OWNER-APPROVED WITH AMENDMENTS — P01-D03; no downloads)

Audit licenses/provenance and decontaminate; use permissive code instruction
data (Magicoder-OSS-Instruct-75K, CodeFeedback-Filtered-Instruction) plus custom
execution-verified tasks; balanced multi-language coverage; ~20% general/retention
mixture (target hypothesis); exclude all benchmarks from training; create a
private held-out suite. The Stack v2/continued pretraining is out of initial
scope; APPS/CodeContests considered reference/optional after contamination review.
Dataset rows and license caveats: `DATASET_COMPARISON.csv`, `DATASET_RESEARCH.md`.

## 8. Evaluation framework recommendations (OWNER-APPROVED WITH AMENDMENTS — P01-D04)

Tier A public (EvalPlus HumanEval+/MBPP+, LiveCodeBench cutoff-filtered,
BigCodeBench subset, MultiPL-E subset, CRUXEval, DS-1000 subset); Tier B private
held-out practical suite (150–300 tasks); Tier C general retention; Tier D
efficiency. Primary metric pass@1 with pass@k, paired base-vs-candidate effects,
95% CIs, fixed prompt/chat templates, pinned revisions, contamination audits.
Provisional gates (owner to approve): ≥5 pp private practical pass@1 gain and
≤2 pp retention drop.

## 9. Preliminary hardware feasibility findings

GB10 P00 audit: 119 GiB unified (~79 GiB available at audit), driver 580.142,
CUDA toolkit 13.0.2, aarch64, ~850 GiB free. Analytical estimates: 1.5B BF16 LoRA
base ~3 GB + adapter states small + activations fits comfortably in memory
envelope; full AdamW states ≈16P bytes (~24 GB at 1.5B, ~32 GB at 2B, ~48 GB at
3B) plus activations makes full SFT feasible in theory but riskier; 3B tight.
**Compatibility of PyTorch/PEFT/bitsandbytes/FlashAttention on ARM64+GB10 is
unverified; no measured throughput claims.**

## 10. Historical experiment lessons

Historical numbers (v0.1 288/440 selection, 31/48 practical, combined 360;
retraining 303/440, 33/48, combined 352; v0.2 combined 367; prior rejection)
are unverified references because original artifacts were absent. Supported
inference: selection/practical rose while combined fell for retraining, showing
per-suite gates are essential; small samples require CIs. All config/dataset/
LoRA/layer-selection/schedule details are Unknown, not invented.

## 11. Owner-approved research decisions (2026-12-21)

P01-D01 (APPROVED WITH AMENDMENTS): candidate shortlist with base/instruct
    comparison; include Qwen2.5-Coder-1.5B base and instruct; defer final
    selection until baseline measurements. P01-D02 (APPROVED): BF16 LoRA primary
    methodology with frozen base, ablation protocol and base control; direction
    only, no training authorization. P01-D03 (APPROVED WITH AMENDMENTS):
    license-audited dataset strategy with mandatory provenance/teacher-term/
    contamination conditions; ~20% retention mix is hypothesis; no downloads.
    P01-D04 (APPROVED WITH AMENDMENTS): four-tier framework plus 12 mandatory
    evaluation amendments; provisional ≥5 pp/≤2 pp targets are not standalone
    release gates; final thresholds/tests/sample sizes require separate approval.
    P01-D05 (APPROVED): ~1.5B target, 2B preferred ceiling; larger only as
    references unless separately approved. P01-D06 (APPROVED WITH AMENDMENTS):
    sequential P02 Gates A–E as planning direction only; P02 NOT STARTED and not
    authorized. Full records: `docs/DECISIONS.md`, `DECISION_MATRIX.md`.

## 12. Technical and licensing risks

Top risks: ARM64/GB10 kernel incompatibility; shared unified memory contention;
dataset/teacher license restrictions (OpenAI policy, DeepSeek, OpenRAIL, Gemma
terms, mixed Stack v2); benchmark contamination; forgetting/regression;
vendor benchmark non-reproducibility; missing historical artifacts; synthetic
data homogeneity; untrusted code execution. Full H/M/L register in `RISK_REGISTER.md`.

## 13. Unresolved questions

15 items in `OPEN_QUESTIONS.md`: historical artifacts location, final model/size
selection, GB10 compatibility/throughput measurement, dataset license audit,
mixture/ratios, private suite design/thresholds, Qwen3 context discrepancy,
unverified 2026 small models, OpenAI usage-policy implications, P02 scope approval.

## 14. Verification results

`P01_VERIFICATION.md`: all 10 milestones present/consistent; 40 verified source
entries; CSV validation (model 11×17, dataset 16×15); no fabricated results;
sensitive scan 0 hits; KL-SEC-001 11/11; full E2E suite PASS (109 checks + 2
hygiene). No critical blockers; major limitations explicitly documented.

## 15. Files created or modified

Created under `research/P01/`: README, RESEARCH_METHODOLOGY,
PROBLEM_DEFINITION, LITERATURE_REVIEW, REFERENCES, MODEL_LANDSCAPE,
MODEL_COMPARISON.csv, HISTORICAL_EXPERIMENT_REVIEW, DATASET_RESEARCH,
DATASET_COMPARISON.csv, TRAINING_METHODOLOGIES, EVALUATION_RESEARCH,
HARDWARE_FEASIBILITY, RESEARCH_SYNTHESIS, DECISION_MATRIX, RISK_REGISTER,
OPEN_QUESTIONS, P01_VERIFICATION, P01_FINAL_REPORT.
Also commit `37593e7` on `phase/P01` registers KL-SEC-001 policy docs/scripts/tests
from the separate security-policy instruction (not pushed/merged).

## 16. Git commit history (phase/P01, local only)

`a08202d` methodology/problem → `6b54dd0` literature/refs → `b67f0fd` models/
historical → `dc22d62` datasets → `d6eabc0` training/eval/hardware → `464d6da`
synthesis/decisions/risks → final docs commit for verification/final report.
Baseline `2aa85c9` (tag `kl-p00-complete`) unchanged; `main`/`origin/main` untouched;
no push, merge, or completion tag.

## 17. Security compliance results

- KL-SEC-001: no GitHub auth/credentials on remote workspace, agent forwarding
  disabled, all GitHub auth/publication on MacBook only — 11/11 checks pass.
- Research tree denylist/secret scan: 0 hits; no credentials/private infra info.
- Approved P00 artifacts intact; no weights/datasets/checkpoints tracked.
- No installs, sudo, training, GPU benchmarks, downloads, or system changes.

## 18. Deviations from original plan

None material. Research structure follows proposed `research/P01/` layout.
Added a dedicated KL-SEC-001 policy registration commit at branch start from a
separate owner instruction; it modifies policy docs/scripts only and not P00
approved artifacts' meaning. Extra source register extended to 40 entries (≥30).

## 19. Blockers and limitations

No critical blockers for research completion. Major limitations: unavailable
original Kautiliya experiment artifacts; unverified GB10 ARM64/CUDA13 ML stack;
no measured training throughput; no private suite yet; vendor-reported model
benchmarks not reproduced; dataset licensing/provenance needs audit.

## 20. Approved KL-P02 planning scope (P01-D06 — planning only; execution NOT authorized)

Gates A–E (environment compatibility; evaluation infrastructure; candidate
baseline evaluation; dataset feasibility/preparation planning; readiness review)
are approved as planning direction only. P02 execution and every gate remain
unauthorized until explicit owner authorization. Do not begin P02 now.

**Final status: KL-P01: APPROVED — COMPLETED** (owner-approved 2026-12-21; GitHub publication from the MacBook is performed after local closure and verified in the final closure report).


## Closure addendum (2026-12-21)

The owner approved all six amended research decisions (P01-D01–P01-D06) and
authorized P01 closure, secure synchronization, MacBook fast-forward merge,
annotated tag `kl-p01-complete`, and publication of `main` + tag from the
MacBook only. P01-D01–D06 are registered in `docs/DECISIONS.md` and
`DECISION_MATRIX.md`; `docs/PROGRESS.md` and `docs/ROADMAP.md` are reconciled.
P02 remains **NOT STARTED — AWAITING EXECUTION AUTHORIZATION**. Verified
remote publication details are recorded in the final closure report; public
docs do not claim publication before it occurs.
