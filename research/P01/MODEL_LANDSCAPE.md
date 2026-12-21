# KL-P01.03 — Existing Model Landscape Analysis

- **Document ID:** KL-P01-03
- **Version:** 1.0
- **Status:** Owner-approved candidate landscape (P01-D01 APPROVED WITH AMENDMENTS)
- **Research date:** 2026-12-21
- **Objective:** Identify and compare open-weight models around 0.5B–2B suitable for coding specialization (3B as comparison).
- **Methodology:** Official Hugging Face model cards/APIs, technical reports and launch blogs retrieved 2026-12-21; specs cross-checked; vendor benchmarks flagged and not independently reproduced. Full details in `MODEL_COMPARISON.csv` and `REFERENCES.md`.
- **Findings:** See ranking/matrix below.
- **Limitations:** Parameter counts from safetensors/config may be more precise than marketing names; context lengths conflict across sources for Qwen3-1.7B (32,768 card vs 40,960 config). No local benchmarking on GB10 was performed; ARM64/CUDA compatibility is unverified.
- **References:** R15–R25, R37–R39.
- **Unresolved questions:** Actual GB10 runtime support/throughput; tokenizer/chat-template behavior; true context quality; license constraints for derivative distribution.

## Candidate shortlist

| Rank | Model | Params | License | Why considered | Key caveat |
|---|---|---|---|---|---|
| 1 | `Qwen/Qwen2.5-Coder-1.5B-Instruct` | 1.54B (1.31B non-emb) | Apache-2.0 | Code-specialized, 32K ctx, 28 layers GQA, 5.5T tokens, mature ecosystem, near target size | Released 2024; vendor evals need independent verification; not newest family |
| 2 | `Qwen/Qwen3-1.7B` | ~2.03B actual | Apache-2.0 | Newer general model with hybrid thinking, strong small-model benchmark claims, mature Qwen tooling | Actual 2.03B slightly exceeds preferred 2B; not code-specialized; context reported inconsistently (32K card/40,960 config) |
| 3 | `01-ai/Yi-Coder-1.5B-Chat` | ~1.48B | Apache-2.0 | Code-specialized, 52 languages, 128K ctx, near target size | Smaller community/ecosystem; older 2024 release; long-context quality unverified |
| 4 | `HuggingFaceTB/SmolLM3-3B` | 3.08B | Apache-2.0 | Fully open weights+data+recipe, 64K/128K context, dual thinking mode, strong 3B-class claims | 3B exceeds preferred 2B; use as reference/scale comparison |
| 5 | `Qwen/Qwen3.5-2B` | 2.27B | Apache-2.0 | Newest (2026) small multimodal hybrid model, 262K ctx, Apache-2.0, large ecosystem | 2.27B >2B preferred; new Gated DeltaNet architecture, vision, tooling/GB10 support unverified; benchmark claims not independent |
| 6 | `HuggingFaceTB/SmolLM2-1.7B-Instruct` | ~1.71B | Apache-2.0 | Fully open 1.7B recipe, 11T curated tokens, near target size, strong openness | Only 8K context; less code-specialized (vendor HumanEval+ ~34%) |
| 7 | `deepseek-ai/deepseek-coder-1.3b-instruct` | 1.35B | DeepSeek License | Code-pretrained on 2T tokens, 16K ctx, near target | Older (2023), use-based license restrictions; superseded |
| 8 | `microsoft/Phi-4-mini-instruct` | 3.84B | MIT | Strong reasoning/instruction small model, 128K ctx, MIT | 3.8B significantly above target; synthetic data provenance cares |
| 9 | `google/gemma-3-1b-it` | 1.0B | Gemma Terms | Very small, 32K ctx, strong general/IFEval claims | Gated custom license; weak coding (vendor LiveCodeBench v4 1.9); text-only |
| 10 | `google/codegemma-2b` | 2.5B | Gemma Terms | Code completion/FIM model | Base-only (no instruction-tuned 2B); 8K ctx; older |
| 11 | `bigcode/starcoder2-3b` | 3.0B | BigCode OpenRAIL-M | Code-specialized base, 16K ctx, 17 langs, 3.3T tokens | 3B; base model not instruct; OpenRAIL use restrictions |

## Exclusion/reference notes

- Models above 3B (7B/8B/14B/32B variants of Qwen, DeepSeek, StarCoder2, CodeLlama,
  Llama, Gemma 4/12/27B) are out of scope for target selection and only context.
- Llama 3.2 3B is a 3B reference with a custom community license; not shortlisted.
- Some 2026 small models surfaced in secondary comparisons (e.g., Granite 4.2 3B,
  Ministral 3 3B, LFM3 1.7B) were not independently verified in official primary
  cards during this pass and are listed in `OPEN_QUESTIONS.md` for follow-up, not
  ranked.

## Comparative observations

- **Code specialization matters:** Code-pretrained families (Qwen2.5-Coder,
  Yi-Coder, DeepSeek-Coder, StarCoder2) provide stronger code prior than
  general-purpose 1–2B models at similar size, but general models (Qwen3,
  SmolLM3, Phi-4-mini) may offer better instruction-following/reasoning.
- **Target-size critical evaluation:** 1.5B offers a favorable balance of
  capability and inference/training cost; 2B is a soft ceiling and 2.27–2.03B
  models (Qwen3.5-2B, Qwen3-1.7B) slightly exceed it. A 3B model may outperform
  on raw code benchmarks but doubles memory/compute and is not automatically
  preferable; only measured P02 evidence should change target size.
- **Context:** 32K is sufficient for many function/repo tasks; 128K/262K claims
  are marketing vs effective-context uncertainty; training long context is costly.
- **License:** Apache-2.0/MIT models are strongly preferred for redistribution
  and derivative flexibility. Gemma Terms, DeepSeek License and OpenRAIL-M add
  restrictions/attribution and should be treated as higher legal friction.
- **ARM64/CUDA compatibility:** Transformers-based models are architecturally
  plausible on aarch64 but kernel/library availability on GB10 (CUDA 13,
  driver 580.142) is unverified for all candidates; treat as required P02 check.
- **Fine-tuning/quantization compatibility:** Decoder-only Llama/Qwen families
  are broadly supported by PEFT/bitsandbytes/TRL ecosystems in general, but no
  ARM64/GB10 compatibility claim is made without testing.
- **Community/ecosystem:** Qwen2.5-Coder/Qwen3/Qwen3.5 and SmolLM have active
  tooling, quantizations and derivative models; DeepSeek-Coder 1.3B and Yi-Coder
  are older with smaller contemporary momentum.

## Proposed ranking (weighted; subjective scores disclosed)

Weights: code specialization 25%, benchmark evidence 20%, license/redistribution
20%, size fit 15%, context 10%, ecosystem 10%. Scores 1–5 and weighted totals are
in `DECISION_MATRIX.md`; they are **judgment scores, not measured results**.

Top shortlist: **Qwen2.5-Coder-1.5B-Instruct > Qwen3-1.7B > Yi-Coder-1.5B-Chat**;
**SmolLM3-3B** and **Qwen3.5-2B** as evaluation references/conditional options.
Final selection requires P02 compatibility/benchmark pilots and owner approval.


## Owner-approved amendments — P01-D01 (2026-12-21)

- Retain the researched candidate shortlist and evaluate relevant pretrained
  base and instruction-tuned variants.
- Include Qwen2.5-Coder-1.5B **base and instruct** variants in the candidate
  evaluation plan.
- Compare competing candidates using a standardized evaluation framework.
- Defer final foundation-model selection until baseline measurements are available.
- No foundation model is finalized during P01. Literature-based rankings above
  are subjective judgments, not experimentally measured performance.
- Any model exceeding the preferred 2B parameter limit requires separate
  justification and owner approval before becoming a primary candidate.
