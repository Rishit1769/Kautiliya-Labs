# KL-P01.07 — Evaluation and Benchmark Research Framework

- **Document ID:** KL-P01-07
- **Version:** 1.0
- **Status:** Owner-approved framework (P01-D04 APPROVED WITH AMENDMENTS)
- **Research date:** 2026-12-21
- **Objective:** Research benchmarks/metrics and design a reproducible, contamination-aware evaluation framework for sub-2B code models.
- **Methodology:** Primary benchmark papers/official repos retrieved 2026-12-21; suitability assessed for <2B models; no benchmark code executed.
- **Findings / Limitations / References / Unresolved:** Below; references R26–R36.

## Benchmark inventory

| Benchmark | Purpose / tasks | Method | Metrics | Availability/license | Limitations / contamination | <2B suitability |
|---|---|---|---|---|---|---|
| HumanEval [R26] | 164 Python function synthesis | Execution against unit tests | pass@1/pass@k | MIT | Small, saturated, training leakage rampant | Keep as reference, not primary |
| HumanEval+ [R28] | Same 164 with ~80× tests | Rigorous execution | pass@1/pass@k | Apache-2.0 | Still fixed/training overlap | Good core public |
| MBPP / MBPP+ [R27,R28] | Python basic programming; MBPP+ 378 cleaned tasks with ~35× tests | Execution | pass@1 | CC BY 4.0 / check card | Prompt sensitivity, contamination | MBPP+ good |
| EvalPlus [R28,R40] | Harness/package for HumanEval+/MBPP+ | Execution with sanitization | pass@1; optional EvalPerf efficiency | Apache-2.0 | Version pinning needed; sandbox safety | Core |
| LiveCodeBench [R29] | Time-windowed contest problems; generation/execution/test-output/self-repair | Execution + snippets; filter by date window | pass@1/pass@5 | MIT (repo) | Contest style; version-dependent counts; needs date cutoff | Very good contamination control |
| BigCodeBench [R30] | 1,140 practical Python tasks with library calls (148 hard) | Execution after sanitization/calibration | pass@k (report task-level) | Apache-2.0; archived repo | Complex env/dependencies; fixed 2024; heavy | Good subset (Instruct/Hard) |
| MultiPL-E [R31] | HumanEval/MBPP translated to 18 languages | Per-language execution | pass@1 | MIT | Translation artifacts; toolchains heavy | Good for language breadth |
| DS-1000 [R32] | 1,000 data-science Python API problems | Execution with constraints | pass@1 | MIT/check card | Narrow API focus; contamination | Good secondary |
| CRUXEval [R33] | 800 short Python functions; input/output prediction | Execution/reasoning accuracy | accuracy | MIT | Small; synthetic origin; limited difficulty | Good code reasoning |
| SWE-bench [R34] | Real repo issue resolution | Tests in repo envs | resolve rate | Verify license | Heavy env; long horizon; likely too hard for 1.5B | Defer/watch; not initial gate |

## Metrics

- **Correctness:** pass@1 (primary, greedy and sampled n samples), pass@k for
  pass@1<0.5 cases; report counts and 95% confidence intervals (Wilson/binomial
  or bootstrap over problems). Do not compare single-run noisy scores.
- **Execution:** compile/build success, unit-test execution success, runtime
  errors; track separately so syntax vs semantics is visible.
- **Instruction/format adherence:** rubric-based automatic checks and human
  spot-audit; report exact prompt/chat template.
- **Efficiency:** tokens/sec, latency p50/p95, peak memory, tokens generated;
  note hardware/shared-load variability.
- **Retention:** general coding-free tasks (IFEval-style instruction adherence,
  math/logic, general knowledge/coding-adjacent comprehension) as regression suite.
- **Regression:** catastrophic forgetting measured as paired drop vs base on
  retention suite; predefine unacceptable threshold (proposed ≤2 pp drop,
  owner approval required).

## Proposed evaluation framework

1. **Tier A — Public reproducible:** EvalPlus (HumanEval+, MBPP+), LiveCodeBench
   (cutoff-filtered release pinned), BigCodeBench-Instruct subset, MultiPL-E
   subset (Python/JS/Java/C++/SQL where feasible), CRUXEval, DS-1000 subset.
2. **Tier B — Private held-out practical suite:** 150–300 versioned tasks across
   debugging, repo snippet comprehension, unit-test generation, API usage,
   SQL, multi-language, and instruction constraints; never public; kept private
   under ignored path. Requires P02 creation/approval.
3. **Tier C — Retention/general capability:** IFEval-like instruction following,
   basic math/logic, general knowledge QA; compare base vs candidate.
4. **Tier D — Cost/efficiency:** latency/tokens-per-second/memory on GB10; must
   be measured only in approved benchmarking phase.
5. **Human review sample:** blind pairwise rating of base vs fine-tuned on
   practical tasks to check automatic metric alignment.

## Statistical and reproducibility protocol

- Fix prompt templates, chat template, stop tokens, sampling seeds; report greedy
  pass@1 plus recommended repeated-sample pass@k for low-pass tasks.
- Paired comparison across identical problem sets with bootstrap CIs; report
  absolute deltas and uncertainty; pre-register acceptance thresholds.
- Deduplicate training vs eval at multiple n-gram/embedding thresholds; maintain
  decontamination log; evaluate on private suite to detect public-test overfitting.
- Pin harness/model/dataset revisions and record hardware/software environment.
- No benchmark execution in P01; no fabricated scores.


## Owner-approved amendments — P01-D04 (2026-12-21)

The four-tier framework (Tier A public benchmarks, Tier B private held-out
practical tasks, Tier C general capability/instruction retention, Tier D
efficiency) is retained. **Mandatory amendments:** (1) pin model revisions,
prompts, tokenizers, generation settings and benchmark versions; (2) establish
reproducible base-model baselines; (3) use paired base-versus-candidate
comparisons where appropriate; (4) report confidence intervals/statistical
uncertainty; (5) predefine statistical tests and significance criteria before
evaluating trained candidates; (6) report per-benchmark and task-category
results; (7) prevent aggregates from concealing material per-suite regressions;
(8) set explicit per-suite regression limits; (9) separate development
validation, model selection and final held-out testing; (10) prevent repeated
optimization against the final private test suite; (11) record benchmark
contamination checks; (12) require reproducibility of material improvements.

Provisional targets retained: ≥5 pp improvement in private practical pass@1 and
≤2 pp aggregate general-capability retention degradation. These are provisional
research targets, **not standalone release gates**. Final numerical per-suite
thresholds, statistical testing procedures, sample sizes and release criteria
must be proposed and approved before fine-tuning experiments; no additional
numerical thresholds are invented here.
