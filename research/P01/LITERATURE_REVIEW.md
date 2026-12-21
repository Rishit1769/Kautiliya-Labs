# KL-P01.02 — Comprehensive Scientific Literature Review

- **Document ID:** KL-P01-02
- **Version:** 1.0
- **Status:** Completed research review — owner-approved P01 phase
- **Research date:** 2026-12-21
- **Objective:** Synthesize foundational and contemporary evidence across architecture, small models, code models, adaptation, alignment, stability and evaluation.
- **Methodology:** Organized by theme; primary sources prioritized; all citations map to `REFERENCES.md`. Vendor-reported numbers are marked vendor and not treated as independent measurements.
- **Findings / Limitations / References / Unresolved:** Per section below; global limitations in `RESEARCH_METHODOLOGY.md`.

## 1. Architecture and scaling

The decoder-only Transformer with self-attention [R1] is the standard basis for
modern LLMs. Scaling-law studies relate loss to parameters, data and compute
[R2], and compute-optimal analysis shows parameters and training tokens should
scale together (Chinchilla: ~20 tokens/parameter for compute-optimal training)
[R3]. Architectural efficiency choices relevant to small-model cost include
grouped-query attention (GQA), which shares KV heads to reduce KV-cache memory
[H4→R4], rotary positional embeddings (RoPE) [R5], SwiGLU/RMSNorm (used by Qwen
and others per model cards), and IO-aware exact attention (FlashAttention) [R6]
whose practical availability depends on kernels/hardware.

**Implication:** smaller models are usually data-limited, not just
parameter-limited; data quality/quantity and training recipe matter strongly.
**Limitation:** scaling laws are empirical and may not transfer exactly to
specialization or small-model instruction tuning.

## 2. Small language models

Small-model literature emphasizes data quality, staged curation and full
openness. SmolLM2 (135M/360M/1.7B) used ~11T tokens of curated data
(FineWeb-Edu, DCLM, FineMath, Stack-Edu) and open recipes [R18]; SmolLM3-3B
used 11.2T tokens with staged curriculum, long-context extension (NoPE/YaRN) and
dual-mode reasoning [R19]. Qwen3 small dense models add hybrid thinking and
stronger multilingual/general training [R16]; Qwen3.5-2B introduces Gated
DeltaNet + attention hybrid, vision and 262K context [R17]. Vendor evaluations
consistently show sub-2B models are competitive on narrow tasks but lag larger
models on broad knowledge and complex reasoning [R16–R19].

**Hypothesis:** for a 1.5B code specialist, a code-pretrained small model
(e.g., Qwen2.5-Coder-1.5B) plus targeted post-training is more sample-efficient
than continuing pretraining a general small model from scratch.

## 3. Code language models

Code-specific pretraining at scale uses permissive source corpora (The Stack /
The Stack v2, 600+ languages) and objectives including fill-in-the-middle
[R22,R23,R39]. DeepSeek-Coder trained 1.3B–33B models on ~2T tokens (87% code,
13% natural language) with repository-level context and 16K window [R22].
StarCoder2 trained 3B/7B/15B on The Stack v2 with GQA and 16K context [R23].
Qwen2.5-Coder scaled to six sizes (0.5B–32B) with 5.5T tokens, repository-level
pretraining, long context (32K for small, up to 128K for larger via YARN) and
strong code benchmarks [R15]. Yi-Coder covers 52 languages and 128K context
[R24]. CodeGemma-2B targets fill-in-the-middle code completion rather than chat
[R21]. Code instruction data can be synthetic/seeded: Magicoder OSS-Instruct
generates 75K instructions from permissive code snippets [R37], and
OpenCodeInterpreter/CodeFeedback filters 156K code instructions [R38].

**Limitations:** vendor benchmark comparisons use varying prompts/scaffolds;
code models often overfit to HumanEval/MBPP if evaluation is not
decontaminated; license obligations of training code persist.

## 4. Adaptation and fine-tuning

- **LoRA** freezes base weights and trains low-rank matrices, drastically cutting
  optimizer/gradient memory while allowing weight merging for inference [R7].
- **QLoRA** quantizes frozen base weights to 4-bit NF4 with double quantization
  and paged optimizers, enabling larger models on limited memory [R8]; quality
  and speed depend on kernels/support.
- **DoRA** decomposes weights into magnitude and direction and often improves
  over LoRA at added cost [R9].
- **Full SFT** updates all parameters, can yield stronger adaptation but risks
  forgetting and needs full optimizer states/activations.
- **Selective/layer-wise tuning**, continued pretraining and curriculum
  multi-stage recipes are documented in open post-training frameworks [R14];
  evidence supports staged SFT/DPO/RLVR at scale, but each stage adds complexity.
- **Distillation** from larger teachers can improve small models but introduces
  teacher-output licensing and bias risks (as with GPT-generated datasets
  [R37,R38]).

## 5. Alignment and preference optimization

RLHF/PPO [R10] typically requires reward modeling and complex RL; DPO directly
optimizes preference pairs [R11] and is simpler/more stable for small teams;
GRPO [R12] and DeepSeek-R1 [R13] show RL with verifiable/rule-based rewards can
improve reasoning/code generation; Tülu 3 [R14] documents SFT→DPO→RLVR.
**Applicability:** for a 1.5B code model, start with SFT + curated data; consider
DPO later for style/instruction preference and RLVR/GRPO only after a reliable
execution sandbox and unit-test reward pipeline exists.

## 6. Training stability, forgetting and retention

Known risks: catastrophic forgetting as specialization narrows training
distribution; overfitting to small instruction sets; gradient instability and
learning-rate sensitivity (especially with low-precision/quantized training);
dataset imbalance; benchmark contamination; entropy collapse in RL. Mitigations
supported by literature/practice: low learning rates with warmup/cosine decay,
adapter methods preserving base weights [R7,R9], mixed general+code retention
data, gradient clipping, checkpoint averaging/selection on held-out suites,
early stopping, deduplication/decontamination, and held-out private evals [R14].
Evidence on exact forgetting magnitudes for 1.5B code SFT is limited; must be
measured in P02+.

## 7. Evaluation literature

HumanEval [R26] and MBPP [R27] are small Python function-level benchmarks prone
to contamination/saturation. EvalPlus [R28] adds 80×/35× tests to HumanEval/MBPP
(164/378 tasks). LiveCodeBench [R29] mitigates contamination with time-stamped
contest problems and multiple scenarios (generation/execution/test-output/repair).
BigCodeBench [R30] targets practical library-heavy tasks (1,140 tasks).
MultiPL-E [R31] extends to 18 languages; DS-1000 [R32] measures data-science API
usage; CRUXEval [R33] measures code execution/reasoning on 800 short functions.
SWE-bench [R34] evaluates repository-level issue resolution but is heavy for
tiny models at this stage.

**Conclusion:** a single benchmark is insufficient. Report public benchmark
families, private held-out practical tasks, retention, and cost/latency with
uncertainty intervals.

## Unresolved questions

Which benchmarks correlate best with Kautiliya's private practical suite?
How much does long-context training matter below 32K context? Which retention
suite thresholds are acceptable? These require P02 approval and pilot data.
