# KL-P01.04 — Historical Kautiliya Experiment Review

- **Document ID:** KL-P01-04
- **Version:** 1.0
- **Status:** Historical references only — original artifacts NOT located
- **Research date:** 2026-12-21
- **Objective:** Review supplied historical Kautiliya experiment results and extract traceable lessons.
- **Methodology:** Repository/documentation search for prior experiment records; arithmetic comparison of supplied scores; no original logs, configs, datasets, checkpoints or evaluation scripts were found in the approved P00 repository or workspace docs.
- **Findings / Limitations / References / Unresolved:** Below. No explanations are invented for missing records.

## Traceability status

**UNKNOWN / UNVERIFIED:** The following numbers were supplied as historical
references but cannot be verified against original artifacts in this repository:
- v0.1 selection benchmark: 288/440 (65.45%)
- v0.1 practical benchmark: 31/48 (64.58%)
- v0.1 combined HumanEval+ & MBPP+ result: 360
- Retraining candidate selection: 303/440 (68.86%)
- Retraining candidate practical: 33/48 (68.75%)
- Retraining candidate combined: 352
- v0.2 candidate combined: 367
- Rejection of a previous candidate due to failure to satisfy all acceptance gates

No original logs, dataset manifests, configs, LoRA ranks/target modules,
layer-selection scripts, learning-rate schedules, training durations, evaluation
harness versions, checkpoint lists, or contamination audits were located. Any
statement about those specifics is **Unknown** and must not be fabricated.

## Verified arithmetic / supported inference

| Comparison | Observation | Label |
|---|---|---|
| v0.1 → Retraining selection | +15/440 = +3.41 pp | Supported inference from supplied numbers (unverified source) |
| v0.1 → Retraining practical | +2/48 = +4.17 pp | Supported inference from supplied numbers (unverified source) |
| v0.1 → Retraining combined | 360 → 352 = −8 (−2.22%) | Supported inference; selection/practical rose while combined fell — suggests benchmark/suite mismatch or variance |
| Retraining → v0.2 combined | 352 → 367 = +15 (+4.26%) | Supported inference from supplied numbers (unverified) |
| v0.1 → v0.2 combined | 360 → 367 = +7 (+1.94%) | Supported inference from supplied numbers (unverified) |

**No selection/practical scores were supplied for v0.2**, so its combined gain
cannot be decomposed into code vs practical generalization.

## Lessons-learned (hypotheses pending artifact verification)

- **H-L1:** Combined score direction can conflict with per-suite improvements;
  acceptance gates must predefine per-suite floors, not just a combined total.
- **H-L2:** A candidate can fail acceptance on regression/general-capability
  gates even with a higher combined score; gate composition must be explicit and
  logged (the reported rejection reason lacks details → Unknown).
- **H-L3:** "Selection" and "practical" suites appear to measure different
  behaviours; track both plus retention and held-out private tasks.
- **H-L4:** Small benchmark deltas (2–15 points on 48–440 items) require
  confidence intervals and multi-sample evaluation; single-run differences may
  be noise. This is a methodology hypothesis, not a claim that earlier results
  were statistically invalid.
- **H-L5:** Prior work likely used parameter-efficient/selective tuning (terms
  "LoRA rank", "layer selection" appear in project context), but exact
  configurations are Unknown until artifacts are provided.

## What to recover before P02 experiments

Original experiment configs, dataset/version manifests, prompt/eval harnesses,
per-problem outputs, random seeds, training logs, LoRA adapter configs,
checkpoint/eval linkage, and acceptance-gate definitions. Place them in a
versioned experiment metadata location without committing weights/datasets.

## Classification table

| Item | Status |
|---|---|
| Supplied aggregate scores | Historical reference supplied by owner; unverified in repo |
| Base model(s) used | Unknown |
| Training dataset composition | Unknown |
| LoRA rank / target modules | Unknown |
| Layer-selection methodology | Unknown |
| Training duration / LR schedule | Unknown |
| Evaluation methodology / harness | Unknown |
| Checkpoint selection | Unknown |
| Regression patterns / contamination | Unknown |
| Rejection acceptance-gate details | Unknown (reason stated only generally) |

## References

Owner-supplied historical figures (this prompt); no repository artifact citations
available. P00 docs confirm no prior experiment artifacts were part of P00.
