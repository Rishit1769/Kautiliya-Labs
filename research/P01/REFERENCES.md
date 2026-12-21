# KL-P01.02 — References Register

- **Document ID:** KL-P01-REFS
- **Version:** 1.0
- **Status:** Verified source register — closure traceability check passed (40/40; retrieved 2026-12-21)
- **Research date:** 2026-12-21
- **Objective:** Record every significant source with title, authors/issuer, date, identifier/URL, type, key findings, limitations, applicability and evidence quality.
- **Methodology:** Web search and official model/dataset/paper pages accessed 2026-12-21; evidence grades A–D per `RESEARCH_METHODOLOGY.md`.
- **Findings / Limitations / Unresolved:** See individual entries; vendor-reported scores are not independently reproduced here.
- **References:** This document is the register.

| ID | Title / Issuer | Date | Identifier / URL | Type | Key finding / relevance | Limitations | App. | Grade |
|---|---|---|---|---|---|---|---|---|
| R1 | Attention Is All You Need (Vaswani et al.) | 2017 | arXiv:1706.03762 | Paper | Transformer self-attention foundation | Pre-LLM era | Architecture baseline | A |
| R2 | Scaling Laws for Neural Language Models (Kaplan et al.) | 2020 | arXiv:2001.08361 | Paper | Loss scales with params/data/compute | Pre-Chinchilla; empirical | Budget reasoning | A |
| R3 | Training Compute-Optimal Large Language Models (Hoffmann et al.) | 2022 | arXiv:2203.15556 | Paper | Compute-optimal token/param balance (Chinchilla) | Specific data/arch | Data budget planning | A |
| R4 | GQA: Training Generalized Multi-Query Transformer Models (Ainslie et al.) | 2023 | arXiv:2305.13245 | Paper | Grouped-query attention reduces KV cost | Inference quality trade-offs | KV/memory estimates | A |
| R5 | RoFormer: Enhanced Transformer with Rotary Position Embedding (Su et al.) | 2021 | arXiv:2104.09864 | Paper | RoPE positional encoding | Long-context behavior varies | Architecture context | A |
| R6 | FlashAttention (Dao et al.) | 2022 | arXiv:2205.14135 | Paper | IO-aware exact attention; memory/speed | Kernel/hardware dependency | Training feasibility | A |
| R7 | LoRA: Low-Rank Adaptation of Large Language Models (Hu et al.) | 2021 | arXiv:2106.09685 | Paper | Freezes pretrained weights; train low-rank adapters | Rank/target choices matter | Primary PEFT candidate | A |
| R8 | QLoRA: Efficient Finetuning of Quantized LLMs (Dettmers et al.) | 2023 | arXiv:2305.14314 | Paper | 4-bit NF4 + double quant + paged optimizers for memory reduction | Quantization/kernel support; quality trade-offs | Memory fallback | A |
| R9 | DoRA: Weight-Decomposed Low-Rank Adaptation (Liu et al.) | 2024 | arXiv:2402.09353 | Paper | Decomposes magnitude/direction; often improves over LoRA | Extra compute/complexity | Secondary PEFT candidate | A |
| R10 | Training Language Models to Follow Instructions with Human Feedback (Ouyang et al.) | 2022 | arXiv:2203.02155 | Paper | RLHF/InstructGPT improves alignment/instruction following | Cost, preference data, reward hacking | Background for alignment | A |
| R11 | Direct Preference Optimization (Rafailov et al.) | 2023 | arXiv:2305.18290 | Paper | Preference optimization without explicit reward model | Needs preference data; hyperparameter sensitivity | Later-stage option | A |
| R12 | DeepSeekMath (DeepSeek-AI) | 2024 | arXiv:2402.03300 | Paper | Introduces GRPO for reasoning optimization | Math-focused, complexity | Future RLVR candidate | A |
| R13 | DeepSeek-R1 (DeepSeek-AI) | 2025 | arXiv:2501.12948 | Paper | RL/reasoning distillation evidence for smaller models | Large-scale training, different budget | Evidence for reasoning RL | A |
| R14 | Tülu 3 (Lambert et al./Allen AI) | 2024 | arXiv:2411.15124 | Paper | Open post-training recipe: SFT→DPO→RLVR | Larger scale; recipe complexity | Methodology reference | A |
| R15 | Qwen2.5-Coder Technical Report + Qwen2.5-Coder-1.5B-Instruct model card | 2024-09 / 2025-01 | arXiv:2409.12186; huggingface.co/Qwen/Qwen2.5-Coder-1.5B-Instruct | Report/card | 1.54B code model, 28 layers, GQA 12/2, 32K ctx, 5.5T tokens, Apache-2.0 | Vendor-reported evals; not tested on GB10 | Primary candidate | B |
| R16 | Qwen3 Technical Report + Qwen3-1.7B model card | 2025-04 | arXiv:2505.09388; huggingface.co/Qwen/Qwen3-1.7B | Report/card | 1.7B dense, 28 layers GQA 16/8, hybrid thinking, Apache-2.0; card ctx 32,768 (config reports 40,960) | Context discrepancy; 2.03B actual weights > nominal | Secondary candidate | B |
| R17 | Qwen3.5-2B model card (Qwen) | 2026-02/03 | huggingface.co/Qwen/Qwen3.5-2B | Card | 2.27B dense, hybrid Gated DeltaNet+Gated Attention, 262,144 ctx, multimodal, Apache-2.0 | New architecture; framework/GB10 support unverified; >2B preferred | Reference / conditional | B |
| R18 | SmolLM2 (Allal et al./Hugging Face) + SmolLM2-1.7B-Instruct card | 2024-11 / 2025-02 | arXiv:2502.02737; huggingface.co/HuggingFaceTB/SmolLM2-1.7B-Instruct | Paper/card | 1.71B, 11T tokens (FineWeb-Edu/DCLM/FineMath/Stack-Edu), 8K ctx, Apache-2.0, fully open recipe | 8K context; weaker code specialization | Fully-open alternative | B |
| R19 | SmolLM3: smol, multilingual, long-context reasoner (Hugging Face) | 2025-07-08 | huggingface.co/blog/smollm3; huggingface.co/HuggingFaceTB/SmolLM3-3B | Technical blog/card | 3.08B, 11.2T tokens, 64K/128K YaRN, dual thinking, Apache-2.0; LiveCodeBench v4 15.2 non-think /30.0 think (vendor) | 3B above preferred size; benchmark self-reported | Size reference / future | B |
| R20 | Gemma 3 Technical Report + Gemma 3 model card (Google DeepMind) | 2025-03 | arXiv:2503.19786; gemma.ai/models/gemma-3 | Report/card | 1B text-only, 32K ctx, Gemma Terms; 4B/12B/27B multimodal 128K | 1B coding scores low (LiveCodeBench 1.9 vendor); gated license | Reference | B |
| R21 | CodeGemma Technical Report + model card (Google) | 2024-04 / 2024-06 | arXiv:2406.11409; ai.google.dev/gemma/docs/codegemma | Report/card | 2B code-completion model, 8K ctx, FIM; 7B variants include instruct | 2B has no instructed chat variant; older | Reference | B |
| R22 | DeepSeek-Coder (Guo et al.) + deepseek-coder-1.3b-instruct card | 2023-10 / 2024-01 | arXiv:2401.14196; huggingface.co/deepseek-ai/deepseek-coder-1.3b-instruct | Paper/card | 1.35B, 2T tokens 87% code/13% NL, 16K ctx, DeepSeek license restrictions | Older model; conditional license | Reference | B |
| R23 | StarCoder 2 and The Stack v2 (Lozhkov et al./BigCode) | 2024-02 | arXiv:2402.19173; huggingface.co/bigcode/starcoder2-3b | Paper/card | 3B code base, 16K ctx, 3.3T tokens, 17 languages, OpenRAIL-M | 3B; base model only; use restrictions | Reference | B |
| R24 | Yi-Coder (01.AI) + Yi-Coder-1.5B-Chat card | 2024-03 / 2024-08 | arXiv:2403.04652; huggingface.co/01-ai/Yi-Coder-1.5B-Chat | Report/card | 1.48B, 128K ctx, 52 languages, Apache-2.0 | Smaller ecosystem; vendor evals; long-context quality unverified | Code alternative | B |
| R25 | Phi-4-mini technical report + Phi-4-mini-instruct card (Microsoft) | 2025-02/03 | arXiv:2503.01743; huggingface.co/microsoft/Phi-4-mini-instruct | Paper/card | 3.84B, 128K ctx, MIT, 5T synthetic/filtered tokens, GQA | 3.8B above limit; synthetic data licensing considerations | Reference | B |
| R26 | Evaluating Large Language Models Trained on Code (Chen et al.) | 2021 | arXiv:2107.03374 | Paper | HumanEval: 164 Python problems, pass@k | Small/contaminated over time | Evaluation baseline | A |
| R27 | Program Synthesis with Large Language Models (Austin et al.) | 2021 | arXiv:2108.07732 | Paper | MBPP: 974 crowd-sourced Python tasks (subset commonly 500/427) | Prompt sensitivity; contamination | Evaluation | A |
| R28 | Is Your Code Generated by ChatGPT Really Correct? (EvalPlus, Liu et al.) | 2023 | arXiv:2305.01210; github.com/evalplus/evalplus | Paper/tool | HumanEval+ 80× tests; MBPP+ 35× tests; 164 / 378 tasks; Apache-2.0 | Still fixed sets; pass@1 sensitive to harness | Core eval | A |
| R29 | LiveCodeBench (Jain et al.) | 2024 | arXiv:2403.07974 | Paper/bench | Time-windowed contest problems, multiple scenarios, contamination-aware; releases grow (v1 400 → v6 1,055) | Requires cutoff filtering; contest-style distribution | Core eval | A |
| R30 | BigCodeBench (Zhuo et al.) | 2024 | arXiv:2406.15877 | Paper/bench | 1,140 practical Python tasks with library calls, 148 hard; execution eval; Apache-2.0 | Fixed 2024 set; repo archived | Practical eval | A |
| R31 | MultiPL-E (Cassano et al.) | 2022 | arXiv:2208.08227 | Paper/bench | Translates HumanEval/MBPP to 18 extra languages (MIT dataset) | Translation artifacts; per-language execution env required | Multi-language eval | A |
| R32 | DS-1000 (Lai et al.) | 2022 | arXiv:2211.11501 | Paper/bench | 1,000 data-science Python problems with library APIs | Narrow data-science scope | Comprehension/API eval | A |
| R33 | CRUXEval (Gu et al.) | 2024 | arXiv:2401.03065; github.com/facebookresearch/cruxeval | Paper/bench | 800 short Python functions; input/output prediction; code reasoning/execution | Small; synthetic function origin | Reasoning eval | A |
| R34 | SWE-bench (Jimenez et al.) | 2023 | arXiv:2310.06770 | Paper/bench | Real GitHub issue resolution; repository-level software engineering | Heavy environment; not suitable for tiny models initially | Future eval reference | A |
| R35 | Measuring Coding Challenge Competence With APPS (Hendrycks et al.) | 2021 | arXiv:2105.09938 | Paper/dataset | 10,000 problems (5k train/5k test), 131,777 test cases, Python; data CC BY-SA 3.0/code MIT | Overlaps CodeContests; contamination risk | Dataset reference | A |
| R36 | Competition-Level Code Generation with AlphaCode / CodeContests (Li et al.) | 2022 | arXiv:2203.07814 | Paper/dataset | CodeContests; CC BY 4.0 data, Apache-2.0 code; overlaps APPS test | Hard; test-case quality issues noted in later work | Dataset reference | A |
| R37 | Magicoder: Empowering Code Generation with OSS-Instruct + dataset card | 2023/2024 | arXiv:2312.02120; huggingface.co/datasets/ise-uiuc/Magicoder-OSS-Instruct-75K | Paper/dataset | 75,197 synthetic code instructions (203MB), MIT metadata, seeds from permissive Stack; GPT-3.5 generation (OpenAI policy caveat) | Synthetic teacher bias/licensing; decontamination only against some benchmarks | SFT candidate | B |
| R38 | OpenCodeInterpreter / CodeFeedback-Filtered-Instruction | 2024 | arXiv:2402.14658; huggingface.co/datasets/m-a-p/CodeFeedback-Filtered-Instruction | Paper/dataset | 156,526 filtered code instructions (371MB), Apache-2.0, complexity 4–5 via Qwen-72B; OpenAI-generated subset caveat | Synthetic filtering; upstream terms; contamination must be checked | SFT candidate | B |
| R39 | The Stack v2 dataset card (BigCode) | 2024 | huggingface.co/datasets/bigcode/the-stack-v2 | Dataset card | 3B+ files, 658 languages, 67.5TB raw / 32.1TB dedup / ~900B training tokens; mixed permissive/no-license, gated, SWH bulk agreement | Huge, license attribution imperfect, no single license | Future pretraining only | B |
| R40 | EvalPlus implementation repository | 2023–2026 | github.com/evalplus/evalplus | Tool | Evaluation harness/code, Apache-2.0; active release | Version pinning required | Recommended harness | A |

## Source availability verification

All entries above were checked via search results/official pages on 2026-12-21;
model cards and dataset cards listed are publicly accessible (some gated for
download). No fabricated papers, benchmark results or citations were added.
Detailed per-source methodology/findings/limitations/applicability are in this
register and in the relevant topic documents.
