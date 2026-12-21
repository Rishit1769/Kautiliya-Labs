# KL-P01.05 — Dataset Research and Preliminary Data Strategy

- **Document ID:** KL-P01-05
- **Version:** 1.0
- **Status:** Owner-approved data strategy (P01-D03 APPROVED WITH AMENDMENTS) — no data downloaded
- **Research date:** 2026-12-21
- **Objective:** Survey code/reasoning datasets, licensing, contamination risks and propose a preliminary data strategy.
- **Methodology:** Official dataset cards/papers retrieved 2026-12-21; facts recorded in `DATASET_COMPARISON.csv`; no data access/download performed.
- **Findings / Limitations / References / Unresolved:** Below; references R35–R39, R15–R25.
- **Limitations:** Sizes/licenses reflect cards retrieved on date; upstream availability/revisions can change. Many code instruction datasets are synthetic and inherit teacher/upstream terms.

## Landscape

| Category | Datasets / sources | Observations |
|---|---|---|
| Code pretraining corpora | The Stack v2 [R39], Stack v1/StarCoderData, FineWeb-Edu/Stack-Edu (SmolLM2) [R18] | Massive (The Stack v2 67.5TB raw/32.1TB dedup/~900B train tokens); mixed permissive/no-license; gated access; license attribution imperfect; not for naive download. |
| Algorithmic / competitive programming | APPS [R35], CodeContests [R36], LiveCodeBench (eval only) [R29] | APPS 10,000 Python problems, 5k train/test, 131,777 test cases; CodeContests CC BY 4.0, overlapping APPS test; strong contamination/leakage risks; high difficulty. |
| Code instruction / synthetic | Magicoder OSS-Instruct 75K [R37], Magicoder Evol-Instruct-110K, CodeFeedback-Filtered-Instruction 156K [R38], Evol-Instruct-Code, ShareGPT-Python (upstream) | Good size for SFT research; synthetic/teacher outputs; OpenAI usage-policy caveats; filtering/decontamination required; multi-language mix. |
| Evaluation suites | HumanEval/HumanEval+ [R26,R28], MBPP/MBPP+ [R27,R28], MultiPL-E [R31], DS-1000 [R32], CRUXEval [R33], BigCodeBench [R30], LiveCodeBench [R29], SWE-bench [R34] | Use for evaluation (and contamination audits), not training; licenses vary (MIT/Apache-2.0 etc). |

## Gaps against desired capabilities

- **Debugging/repair and code explanation:** present informally in instruction
  corpora but not neatly isolated; need curated/held-out tasks.
- **Unit-test generation and execution-verified code:** synthesized tasks with
  executed unit tests are needed; no unvetted dataset should be trusted blindly.
- **SQL / Java / JS / TS / C / C++:** Magicoder/CodeFeedback and The Stack cover
  these, but balance is Python-heavy; need language-stratified sampling.
- **Repository-level reasoning:** large-context code corpora exist in Qwen2.5-
  Coder/DeepSeek pretraining but open repo-level instruction datasets were not
  deeply verified in this pass; mark Unknown.

## Preliminary data strategy (proposed)

1. **Do not train on benchmarks.** Exclude HumanEval/MBPP/EvalPlus/LiveCodeBench/
   BigCodeBench/MultiPL-E/DS-1000/CRUXEval from training; generate exact/near-
   duplicate matches against all evaluation tasks and remove.
2. **Stage 0 (future approved phase):** audit licenses/provenance for candidate
   sources; prefer Apache-2.0/MIT/CC-BY data with clear terms; flag teacher-
   generated OpenAI-derived data for policy review; record dataset commit SHAs.
3. **Assemble a balanced SFT mixture** (target composition hypothesis, to be
   validated in P02): ~40% code instruction (multi-language, debugging, tests),
   ~20% execution-verified/synthetic unit-test tasks, ~20% code comprehension/
   explanation, ~20% general instruction/reasoning retention and math logic.
4. **Language coverage:** oversample JS/TS, Java, C/C++, SQL alongside Python;
   retain language tags; avoid overwhelming low-resource languages.
5. **Quality pipeline:** exact hash dedup, MinHash/SimHash near-dup, syntax
   parsing, sandboxed execution checks for tasks with tests, secret/PII removal,
   difficulty classification, rejected-sample logging.
6. **Decontamination:** compare n-gram/embedding similarity against all public
   benchmarks and private held-out suites; keep audits; reserve private test set
   from public data from the start.
7. **Splits:** train/validation/private-test by source/repo/time; never random-
   split near-duplicates across splits.

## Recommended datasets for P02 exploration (not downloaded)

- **Code instruction seeds:** Magicoder-OSS-Instruct-75K and CodeFeedback-
  Filtered-Instruction (license/provenance audit first; decontaminate).
- **Curated synthetic generation:** generate our own smaller instruction/debug/
  test tasks from permissive code using approved local/licensed teachers (avoid
  unapproved external model terms).
- **Execution data (optional):** APPS train split or self-generated executable
  tasks with verified tests, only after license/contamination review.
- **Retention mix:** general instruction and math data (source TBD; verify
  licenses/permissions before use).
- **No continuation pretraining** in initial plan; The Stack v2 is out of scope
  due to scale, license attribution and gating.

## Risks

Contamination, synthetic data homogeneity, teacher-output license restrictions,
imbalanced language coverage, benchmark overfitting, PII/security leaks in code,
and evaluation leakage. Mitigations in pipeline above.


## Owner-approved amendments — P01-D03 (2026-12-21)

Owner-approved strategy with **mandatory conditions**: audit dataset-level
licenses; audit underlying source-code licenses and provenance; review
synthetic-data teacher-model terms and usage restrictions; track redistribution
and derivative-use restrictions; exclude data with unresolved legal/provenance
concerns from approved training mixtures; maintain reproducible dataset
manifests and revision identifiers; keep private evaluation data isolated from
training pipelines. The ~20% retention-data mixture remains an experimental
hypothesis, not a finalized configuration. No dataset downloads or processing
are authorized during P01 closure.
