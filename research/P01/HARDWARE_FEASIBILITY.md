# KL-P01.08 — Preliminary Hardware Feasibility Research

- **Document ID:** KL-P01-08
- **Version:** 1.0
- **Status:** Analytical feasibility only — NOT measured; P01-D05 size constraint APPROVED
- **Research date:** 2026-12-21
- **Objective:** Assess GB10 suitability for 0.5B–3B coding-model experimentation using verified P00 hardware data and official framework/model docs.
- **Methodology:** Use verified P00 audit values (`docs/infrastructure/GB10_AUDIT.md`), published model configs/architecture (layers, hidden size, GQA) and standard analytical memory formulas. No dependency installation, kernel test, training or GPU benchmark performed.
- **Findings / Limitations / References / Unresolved:** Below; CUDA/PyTorch/PEFT/TRL/quantization compatibility is **unverified experimentally**.

## Verified P00 hardware envelope (context only)

- NVIDIA GB10, driver 580.142, CUDA driver compat 13.0, CUDA toolkit 13.0.2; **aarch64** Ubuntu 24.04.4; Linux kernel 6.17.
- Unified memory: 119 GiB total, ~79 GiB available at P00 audit (dynamic/shared host); Swap 15 GiB; `nvidia-smi` GPU memory total N/A (unified).
- Disk ~850 GiB free at audit; system Python 3.12.3, `uv` 0.12.3, GCC 13.3, cmake 3.28; no passwordless sudo; no ML packages installed.
- **Do not equate 119 GiB total with 119 GiB free VRAM.** Other workloads consume unified memory; availability is not guaranteed.

## Analytical memory formulas

For `P` parameters, BF16 weights ≈ `2P` bytes; FP32 master weights ≈ `4P`;
gradients BF16 ≈ `2P`; Adam `m,v` FP32 ≈ `8P`; full mixed-precision AdamW
training state (excluding activations/temp buffers) ≈ `16P` bytes.
LoRA/DoRA freeze base weights (`2P` BF16) and train adapter arrays:
adapter optimizer state ≈ `16 × P_adapter`; typical rank 8–64 adapters are
<0.1–2% of P. QLoRA freezes base in NF4 (~0.5–0.7 bytes/param including quant
constants) plus adapters, but adds quantization/dequantization buffers.
Activations scale with `batch × sequence_length × hidden_size × layers`
(plus attention intermediates); gradient checkpointing trades compute for much
lower activation memory. Peak memory = weights + optimizer states + gradients +
activations + CUDA/allocator/kernel overhead + fragmentation. Formulas are
approximate; actual memory depends on implementation and kernel support.

## Analytical estimates (GB, approximate; excluding activations)

| Params | BF16 weights | Full AdamW state (approx 16P, excl. activations) | LoRA frozen base (BF16) | QLoRA frozen base (~0.55–0.7 B/param) |
|---|---|---|---|---|
| 0.5B | ~1.0 | ~8 | ~1.0 | ~0.3–0.4 |
| 1B | ~2.0 | ~16 | ~2.0 | ~0.6–0.7 |
| 1.5B | ~3.0 | ~24 | ~3.0 | ~0.8–1.1 |
| 2B | ~4.0 | ~32 | ~4.0 | ~1.1–1.4 |
| 3B (reference) | ~6.0 | ~48 | ~6.0 | ~1.7–2.1 |

**Activation uncertainty:** for 1.5B with seq length 2K–4K, batch 1–8, and
gradient checkpointing, activations may add roughly single-digit-to-low-tens of
GiB depending on attention implementation (FlashAttention/SDPA/eager), sequence
length and batch; without checkpointing this can grow substantially. Exact
values are Unknown until measured.

## Feasibility interpretation (analytical, not measured)

- **LoRA/DoRA at 1.5B–2B:** frozen BF16 base ~3–4 GB + adapter states <1 GB +
  activations/overhead plausibly fits comfortably inside ~79 GiB available
  envelope; even without GB10-specific optimizations, memory is not the primary
  bottleneck. Main risk is **software/kernel compatibility**, not capacity.
- **QLoRA at 1.5B–2B:** lower weight memory, but bitsandbytes/NF4 kernel support
  on aarch64 + CUDA 13 + GB10 architecture is unverified; may be blocked.
- **Full SFT at 1.5B–2B:** ~24–32 GB optimizer states + activations/overhead;
  theoretically within 79 GiB available if isolated, but shared-host variability
  and activation peaks create OOM risk; higher compute and forgetting risk.
- **3B full SFT:** ~48 GB states + activations, tight/risky on shared host; not
  recommended initial target.
- **Storage:** weights/checkpoints/adapters are small relative to 850 GiB, but
  datasets/logs could grow; keep within approved budget.

## Software compatibility (official docs/general knowledge; UNVERIFIED on GB10)

- PyTorch arm64 Linux wheels + CUDA 13 support must be verified for the specific
  Python 3.12 environment; no installation/test done.
- `transformers`, `peft`, `trl`, `datasets`, `accelerate`, `safetensors` generally
  support Llama/Qwen/MSM-style architectures on Linux; **ARM64/CUDA13/GB10
  kernel compatibility is unverified**.
- Quantization kernels (bitsandbytes, GPTQ/AWQ/GGUF tooling) have heterogeneous
  ARM64 support; must be checked in an approved environment phase.
- FlashAttention requires CUDA compiler/toolchain and kernel support for
  Blackwell/GB10; SDPA/eager fallbacks exist but may change memory/speed.
- BF16 is natively supported on modern NVIDIA GPUs generally; FP16 may need
  loss scaling; actual GB10 behavior unmeasured.
- Optimizer memory: AdamW standard; 8-bit/paged optimizers depend on
  bitsandbytes support (unverified).

## Required validation before P02 commitments

1. Owner-approved dependency install into isolated `.venv` (no installs now).
2. Tiny smoke test: load a tokenizer/model config or small checkpoint (only
   after approval/download) and measure peak memory/throughput.
3. Verify BF16 matmul/attention kernels, gradient checkpointing, LoRA adapter
   saving/loading, and (if needed) NF4 quantized training on aarch64.
4. Measure real throughput/latency on GB10; do not rely on estimates as measured
   performance.

## References

P00 audit (`docs/infrastructure/GB10_AUDIT.md`); model cards R15–R25; LoRA/QLoRA/
DoRA R7–R9; FlashAttention R6; GQA R4; Tülu 3 R14.


## Owner-approved context — P01-D05 / P01-D06 (2026-12-21)

The preferred size constraint is approved: primary target ~1.5B parameters,
preferred upper limit 2B; larger models may be investigated only as comparison
references, and any primary candidate above 2B requires separate owner approval.
Final selection must consider measured performance, computational requirements,
inference efficiency and licensing. Analytical estimates in this document remain
**unmeasured**; compatibility/throughput validation is deferred to P02 Gate A,
whose planning direction is approved but whose execution is **not authorized**.
