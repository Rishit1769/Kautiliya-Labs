# KL-P01.06 — Training Methodology Comparative Analysis

- **Document ID:** KL-P01-06
- **Version:** 1.0
- **Status:** Owner-approved methodology direction (P01-D02 APPROVED) — not training authorization
- **Research date:** 2026-12-21
- **Objective:** Compare candidate training methodologies for a ~1.5B code-specialized model and recommend primary/secondary/control/deferred/rejected options with evidence.
- **Methodology:** Literature evidence (R7–R14, R15–R25, R35–R38) + analytical resource reasoning + decision matrix. No experiments run.
- **Findings / Limitations / References / Unresolved:** Below; memory estimates are analytical in `HARDWARE_FEASIBILITY.md`, not measured.

## Comparison matrix

| Method | Evidence | Benefits | Trainable params / memory | Compute | Complexity | Compatibility risk | Forgetting risk | Suitability for 1.5B code |
|---|---|---|---|---|---|---|---|---|
| Full-parameter SFT | Strong standard practice | Maximum adaptation capacity; simple objective | All P (~1.5B); ~16P bytes optimizer states + activations (~24GB+ at 1.5B) | High | Low-medium | Standard Transformers/PyTorch; FlashAttn/sdpa may need validation | High (all weights change) | Good as **control**, not first choice |
| LoRA | Mature, strong evidence [R7] | Frozen base, tiny optimizer state, mergeable, low forgetting risk | Adapters ~0.1–2% of P; frozen weights 2P bytes BF16 + adapter states | Low-medium | Low | Broad PEFT/Transformers support; GB10 kernel validation needed | Low-medium | **Primary** |
| QLoRA | Strong memory evidence [R8] | 4-bit frozen base enables low memory | Frozen NF4 base ~0.5–0.7 bytes/param + adapters | Medium (quant overhead) | Medium | bitsandbytes/NF4 kernels on ARM64/CUDA13 **unverified** | Low-medium | Secondary/fallback if full BF16 LoRA memory pressure |
| DoRA | Improves on LoRA in paper [R9] | Magnitude/direction decomposition; often better quality | Similar to LoRA (+small) | Medium | Medium | Newer PEFT implementation; unverified on GB10 | Low-medium | Secondary alternative to LoRA |
| Selective layer fine-tuning | Mixed/less standardized | Fewer trainable params | Subset of P | Low-medium | Medium | Custom implementation | Medium | Defer; less standardized |
| Continued pretraining then SFT | Evidence at scale [R15,R16,R23] | Large domain gain if corpus/compute available | Full model/training | Very high | High | Standard training stack; data pipeline heavy | Medium | Defer (not feasible/justified for P02 without major budget) |
| Knowledge distillation | Evidence [R14,R18-R19] | Small model can absorb teacher behaviour | Student training; teacher inference cost | Medium-high | Medium | Depends teacher license/tooling | Medium | Defer/research; teacher license concerns |
| Multi-stage specialization | Tülu 3 recipe [R14] | SFT→preference→RLVR gains | Multiple stages | High | High | Many components | Cumulative | Defer later stages; adopt staged evaluation mindset |
| DPO/preference optimization | Strong for alignment [R11] | Cheaper than RLHF; style/instruction compliance | Full or adapter training; preference dataset needed | Medium | Medium | TRL on GB10 unverified | Medium | Defer to post-SFT stage |
| RLHF/PPO | InstructGPT [R10] | Preference alignment | Reward model + RL infra | Very high | Very high | Complex | High | **Reject** for initial small-model work |
| RLVR/GRPO | DeepSeekMath/R1 [R12,R13] | Verifiable rewards improve reasoning/code | Policy optimization + execution sandbox | High | High | vLLM/TRL/verifier infra on ARM64 unverified; **needs verifiable tests** | Medium-high | Defer to later phase after solid SFT+eval harness |

## Recommendation (OWNER-APPROVED — P01-D02, methodology direction only)

- **Primary:** LoRA SFT on curated, decontaminated, execution/quality-checked
  code instruction mixture + general retention mix, with BF16 base weights if
  memory/performance allows. Rank/target modules and LR to be selected by
  validation ablations in P02 (do not guess final hyperparameters now).
- **Secondary:** DoRA (or rank-stabilized LoRA variants) if LoRA quality needs
  improvement; QLoRA only as a memory fallback after ARM64/GB10 kernel validation.
- **Experimental control:** (a) unmodified base model, and (b) full-parameter
  SFT if compute/throughput permits, to quantify adaptation vs retention gap.
- **Defer:** continued pretraining, multi-stage distillation, DPO, RLVR/GRPO,
  curriculum variants until SFT baseline and evaluation harness are proven.
- **Reject:** full RLHF/PPO and any broad unverified synthetic pipeline in initial work.

## Evidence rationale

LoRA/QLoRA/DoRA are well-documented PEFT methods designed to reduce memory and
preserve base knowledge [R7–R9]. For a 1.5B model on a ~79 GiB available unified
memory envelope (P00 audit), full BF16 SFT is theoretically possible but adds
forgetting and debugging risk; starting with LoRA maximizes experimental
throughput and controllability. Prior historical projects mention LoRA/layer-
selection concepts, but original configs are missing; no hyperparameters from
history are assumed valid. Execution-guided learning and RLVR [R12–R14] are
promising but require a verified sandbox and are therefore deferred.

## Required validation before implementation

- Measure actual ARM64/GB10 supported training stack and throughput (requires
  owner-approved dependency installation; **not authorized in P01**).
- Establish retention and private held-out baselines.
- Run controlled LoRA vs base, with fixed data/eval/seeds; report effect sizes/CIs.
- Check license/provenance of instruction data and teacher outputs.


## Owner approval — P01-D02 (2026-12-21)

**Status: APPROVED.** BF16 LoRA supervised fine-tuning is approved as the
primary candidate methodology with frozen pretrained foundation weights,
controlled ablations for LoRA rank, target modules, learning rate and other
consequential hyperparameters, and the unmodified foundation model as mandatory
experimental control. DoRA or rank-stabilized LoRA are secondary candidates;
QLoRA is a conditional fallback after compatibility validation; full-parameter
SFT is an optional comparison only if separately justified and authorized.
Continued pretraining, knowledge distillation, DPO, RLVR/GRPO and multi-stage
training curricula are deferred. This decides methodology direction only; it
does not authorize training execution.
