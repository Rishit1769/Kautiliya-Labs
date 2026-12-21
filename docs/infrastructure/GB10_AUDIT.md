# GB10 Infrastructure Audit (Sanitized Public Report — KL-P00.04)

- **Audit timestamp:** 2026-12-21T05:34:59Z
- **Method:** Read-only commands executed over SSH via the configured jump host.
  No sudo; no changes made; no training or downloads performed.
- **Privacy note:** Detailed per-process, host and network identifiers are kept
  in a private untracked audit outside this repository. Only capability and
  compatibility information needed for planning is published here.

## Hardware capabilities

### CPU
- Architecture: `aarch64` (ARM64)
- 20 logical CPUs total: 10× ARM Cortex-X925 + 10× ARM Cortex-A725, 1 thread/core
- L3 cache: 24 MiB (2 instances)

### Memory (unified)
- Total system/unified memory: ≈ **119 GiB**
- Available at audit: ≈ **79 GiB**
- Swap: ≈ **15 GiB**
- **Unified-memory caveat:** CPU and GPU share unified memory; `nvidia-smi`
  reports total GPU memory as `N/A`. Do not treat all system memory as dedicated
  GPU VRAM. Memory availability is dynamic on this shared multi-user host.

### GPU
- GPU: **NVIDIA GB10** (1 device)
- Driver: **580.142**; CUDA driver compatibility: **13.0**
- Utilization at audit: 0%; temperature 45°C; power draw ≈ 12.2 W (limit N/A)
- Persistence mode: Enabled
- Other workloads on the shared host may consume GPU memory concurrently.

### Storage
- Root filesystem: ext4, **1.9T total**, ≈ **932G used**, ≈ **850G available** (53% used at audit)
- Quota tooling returned no user quota limits; filesystem free space is shared.

## Software capabilities

### Operating system
- Ubuntu **24.04.4 LTS**
- Kernel: `6.17.0-1014-nvidia`, `aarch64`

### CUDA
- CUDA driver compatibility (`nvidia-smi`): **13.0**
- Actual installed CUDA toolkit: **13.0.2** at `/usr/local/cuda` → `/usr/local/cuda-13.0`
- `nvcc` is present in the toolkit and reports release 13.0, V13.0.88, but is
  **not on the default user `PATH`**.
- Driver compatibility and toolkit version were independently verified.

### Python
- System Python: **3.12.3**
- pip: **24.0**
- `venv` module available; workspace `.venv` created from system Python 3.12.3
- `uv` **0.12.3** available in user-local path
- conda/mamba not found in user `PATH`
- **PyTorch:** not installed in the system Python environment. No ML framework
  was installed during P00. Compatibility inside pre-existing user environments
  was not verified and those environments were not modified.

### Development tools
- git 2.43.0, rsync 3.2.7, tmux 3.4, GNU screen 4.09.01
- gcc/g++ 13.3.0, GNU Make 4.3, cmake 3.28.3
- Not found: clang/clang++, ninja, Homebrew
- Package managers present: dpkg/apt (no passwordless sudo), pip, uv
- `sudo` requires a password; no sudo used.

### Network connectivity
- `https://github.com` → HTTP 200
- `https://huggingface.co` → HTTP 200
- `https://pypi.org` → HTTP 200

## Capabilities present

- ARM64 Ubuntu 24.04 workstation with working GPU driver and CUDA 13.0.2 toolkit.
- Python 3.12 with venv and uv for user-local environments.
- Git, rsync, tmux, screen, GCC toolchain, make, cmake for development and tooling.
- Sufficient disk (≈850G free at audit) and memory headroom (≈79 GiB available at
  audit), subject to shared-host variability.

## Missing dependencies / limitations

- PyTorch and other ML frameworks are not installed in the system Python.
- `nvcc` is not on default `PATH` (toolkit lives under `/usr/local/cuda-13.0/bin`).
- No clang/clang++/ninja; no conda/mamba; no Homebrew.
- No passwordless sudo: cannot install system packages or modify system config.
- Shared infrastructure: other workloads and users consume RAM, GPU memory, CPU
  and swap. Unified memory means available GPU headroom is dynamic.
- Future ML dependencies must support **aarch64 Linux** and CUDA 13 / driver
  580.142; verify ARM64-compatible wheels before any installation.

## Recommended corrective actions (require owner approval; not performed)

1. Define a user-local Python environment strategy (`.venv` + uv/pip) and obtain
   approval before installing aarch64/CUDA 13-compatible ML dependencies.
2. Consider adding `/usr/local/cuda/bin` to the user PATH (owner-level change)
   if CUDA extension builds are needed.
3. Add clang/ninja only if required by a future approved build workflow.
4. Monitor shared GPU memory/utilization before heavy workloads; coordinate on
   the shared host.
5. Set an explicit dataset/model storage budget before large downloads.

## Explicitly unverified

- Actual maximum GPU memory allocatable to a new process (unified memory).
- Presence of ML packages in pre-existing user-owned virtual environments.
- Training throughput, benchmark performance under load, network transfer speed.
- User quota enforcement.
- Shared/root-owned service inventory and other users' private files
  (intentionally not inspected).

*No training, model weight downloads, large dataset downloads, installs, or
system configuration changes were performed during this audit.*
