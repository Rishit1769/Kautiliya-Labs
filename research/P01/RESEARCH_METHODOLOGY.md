# KL-P01.01 — Research Methodology Standard

- **Document ID:** KL-P01-01M
- **Version:** 1.0
- **Status:** Approved research methodology standard — owner-approved P01 closure
- **Research date:** 2026-12-21
- **Objective:** Establish a repeatable, auditable method for P01 research and later phases.
- **Methodology:** Evidence hierarchy, verification workflow, uncertainty handling, decision protocol, reproducibility checklist.
- **Findings:** Protocol below.
- **Limitations:** Web access was used; some publisher-hosted PDFs/API pages were not exhaustively parsed. No systematic meta-analysis or paid databases.
- **References:** `REFERENCES.md`; P00 docs.
- **Unresolved questions:** Final benchmark suite weights, acceptance thresholds and compute budget require owner approval in P02.

## 1. Evidence hierarchy

1. Peer-reviewed papers / original preprints (arXiv with DOI/arXiv ID).
2. Official technical reports.
3. Official model cards and dataset cards (Hugging Face/official repositories).
4. Official framework/documentation pages.
5. Independent reproducible evaluations.
6. Secondary analyses (only context, flagged D-grade).

## 2. Source verification workflow

- Confirm title/authors/year and arXiv ID or official URL via retrieval.
- For models: verify exact Hub ID, parameter count, architecture family,
  tokenizer/context, release date, license/gating, base vs instruct variants.
- For datasets: verify source, size, format, license, gating, provenance
  (human/synthetic), duplication/contamination notes.
- For benchmarks: verify task count, evaluation methodology, license, limitations.
- Record retrieval date for all online sources (2026-12-21).
- Where sources disagree (e.g., Qwen3-1.7B context 32,768 in model card vs
  40,960 in config; parameter count 1.7B nominal vs ~2.03B safetensors), record
  both and treat the official config/safetensors as primary for memory planning.

## 3. Uncertainty and claim labels

Every conclusion in P01 is labeled: **Verified** (checked in primary/official
source), **Supported inference** (logical implication from verified data),
**Hypothesis** (testable but untested), or **Unknown** (no artifact/evidence).
No measured performance claim is made from analytical estimates.

## 4. Reproducibility requirements (for later execution phases)

- Pin model revision SHA, dataset revision SHA, code commit, environment lockfile.
- Record hardware/driver/CUDA/Python/library versions; keep raw logs and seeds.
- Evaluate with fixed prompts/chat templates, decoding parameters and test
  harness versions; report pass@1 and pass@k with sample counts and CIs.
- Separate public benchmark results from private held-out evaluations.
- Decontaminate training data against every public benchmark used for reporting.
- Keep experiments tracked via job metadata and Git commits; do not commit
  weights/datasets.

## 5. Research decision protocol

For each proposed decision record: ID, problem, options, evidence, advantages,
disadvantages, risks, recommendation, confidence, required validation and
approval status. Owner approval is required before model selection, dataset
acquisition, training, installation or publication. (For P01, P01-D01–D06 were
owner-approved with amendments on 2026-12-21; see `DECISION_MATRIX.md`.)

## 6. Inclusion/exclusion and quality gates

- Use 0.5B–2B models as candidates; 3B+ only as comparison references.
- Prefer permissive licenses (Apache-2.0/MIT); flag conditional/OpenRAIL/DeepSeek
  licenses and gating.
- Evaluation must include paired base-model comparison, retention check, private
  held-out suite and contamination audit.
- Any unsupported claim, missing source, or unresolved critical security issue
  fails verification.
