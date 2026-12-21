# KL-P01.01 — Formal Problem Statement and Research Methodology

- **Document ID:** KL-P01-01
- **Version:** 1.0
- **Status:** Owner-approved phase basis — completed research
- **Research date:** 2026-12-21
- **Objective:** Define the research problem, boundary conditions, hypotheses and methodology for a specialized small coding model.
- **Methodology:** Structured research protocol combining primary-source review, official model/dataset card verification, analytical reasoning, historical artifact audit and weighted decision analysis.
- **Findings / Limitations / References / Unresolved:** Summarized below; full citations in `REFERENCES.md`.

## 1. Problem statement

Can a roughly 1.5B-parameter (preferred max 2B), openly licensed decoder-only
language model be specialized for software-engineering tasks — code generation,
code comprehension, debugging, instruction following and practical programming —
such that it improves materially over its own base model on code benchmarks and
practical tasks **without unacceptable degradation in general capabilities,
with reproducible evaluation and feasible training on the approved GB10
environment?**

The 1.5B target is a **hypothesis, not a conclusion**. P01 evaluates whether the
target is justified relative to 0.5B–3B alternatives and whether specialization
benefits are limited more by data/method than parameter count.

## 2. Intended capabilities and target users

- **Capabilities:** Python/Java/JavaScript/TypeScript/C/C++/SQL code generation;
  code explanation and comprehension; debugging/repair; unit-test generation;
  repository-aware reasoning within context limits; instruction following;
  computational efficiency.
- **Users:** individual developers and researchers using local/offline or
  self-hosted assistance, students, and engineers needing compact coding models.
- **Specialization boundary:** the model is a coding assistant, not a general
  knowledge or tool-using agent. General chat/math knowledge is retained as a
  regression guard, not an optimization target.

## 3. Distinctions that structure the research

| Phenomenon | Definition | Observable | Risk |
|---|---|---|---|
| Knowledge acquisition | New facts/APIs learned | Gain on held-out knowledge probes | Hallucination, contamination |
| Behavioral adaptation | Learning instruction/response format | Format adherence, instruction following | Style over substance |
| Reasoning improvement | Better multi-step problem solving | Gains on unseen problems/execution tasks | Reward hacking on public tests |
| Instruction-following improvement | Following constraints precisely | IFEval-style checks | Degradation under distribution shift |
| Memorization | Reproducing training examples/benchmarks | Exact/near-match probes | Benchmark leakage |
| Benchmark overfitting | Optimizing to public tests | Gap between public and private held-out scores | Misleading claims |

## 4. Research questions and testable hypotheses

- **RQ1:** How do contemporary 0.5B–2B code/general models compare on code
  generation, execution reasoning and general retention?
  - **H1:** A code-pretrained 1.5B-class model outperforms general 1.5B-class
    models on code tasks but may underperform on general reasoning/instruction
    retention.
- **RQ2:** Does parameter-efficient specialization improve code performance over
  the base model while limiting forgetting?
  - **H2:** LoRA/DoRA SFT improves practical held-out code pass@1 by a
    pre-registered meaningful margin (e.g., ≥5 percentage points absolute) with
    ≤2 percentage points drop on retention suite.
- **RQ3:** Is the 1.5B target optimal within a 0.5B–3B budget?
  - **H3:** Performance gains from 1.5B→3B on practical tasks are larger than
    1.5B→2B, but training/inference cost favors 1.5B for the target use case.
- **RQ4:** Which data composition and decontamination strategy gives the best
  improvement per unit compute?
- **RQ5:** Do vendor benchmark claims reproduce on a local, version-pinned
  harness with statistical uncertainty?

## 5. Evaluation criteria

Primary: execution-based pass@1 on private held-out practical tasks and
EvalPlus/selected public benchmarks; secondary: code comprehension/repair,
compile/execution success, instruction adherence, general retention, latency,
memory, reproducibility. All claims require paired comparisons vs. base model,
multiple seeds/samples, and confidence intervals. Public benchmark scores are
never the only evidence.

## 6. Methodology

1. **Source hierarchy:** peer-reviewed papers and arXiv preprints → official
   model/dataset cards and technical reports → official framework docs →
   independent evaluations. Retrieval date recorded (2026-12-21).
2. **Evidence grading:** A = peer-reviewed/primary paper + official card;
   B = authoritative technical report/model card; C = independent reproducible
   evaluation; D = secondary analysis (used only for context).
3. **Verification:** model identifiers, parameter counts, context length,
   licenses and dataset sizes cross-checked across official Hub/API/project
   pages where accessible; conflicts recorded rather than resolved silently.
4. **Contamination vigilance:** time-stamped benchmarks (LiveCodeBench), private
   held-out tests, deduplication against evaluation sets, and exact/near-match
   checks.
5. **Reproducibility:** pin commits/tags, dataset revisions, evaluation harness
   versions, decoding parameters, seeds, hardware/software versions; store sanitized
   reports; never fabricate missing numbers.
6. **Decision protocol:** recommendations are proposed decisions with evidence,
   alternatives, confidence, required validation and explicit owner approval.

## 7. Inclusion / exclusion criteria

- **Include:** accessible official sources; models 0.5B–2B (3B as reference);
  datasets/benchmarks relevant to code and retention; methods feasible on
  aarch64/CUDA-class hardware.
- **Exclude:** inaccessible or unverifiable claims; models outside scope used
  only as reference; unlicensed/ambiguous data for training; benchmarks used as
  training data without decontamination; speculative future capabilities.

## 8. Limitations and unresolved questions

Vendor benchmark numbers were not independently reproduced; no experiments were
run in P01. Historical experiment artifacts are absent. ARM64/Blackwell-class
kernel support for training/quantization libraries is unverified.

## References

`REFERENCES.md` (R1–R38). Key methodological anchors: R1–R6 architecture/scaling,
R7–R14 adaptation/alignment, R26–R34 evaluation.
