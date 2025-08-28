# Blackwell-ready GEN3C: build-and-run summary

## Overview

- Goal: Run GEN3C demo on RTX 5090 (Blackwell) with CUDA 12.8 + PyTorch using NGC.
- Path: Use NVIDIA NGC PyTorch 25.08 base; keep its Torch stack; adapt GEN3C to Transformer Engine (TE) 2.5 API.

## Key decisions

- Base image: `nvcr.io/nvidia/pytorch:25.08-py3` (Blackwell-ready, CUDA 12.8 toolchain).
- Pip-only deps; do not replace the base Torch/TV stack.
- Build Apex from source; install TE 2.5 from NGC index.
- Add an nvcc wrapper to strip `compute_70/sm_70` flags during builds.

## Build/env status

- Container builds and detects RTX 5090.
- Torch/CUDA OK; Apex built; TE 2.5 installed.
- Recommend `PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True` to reduce fragmentation.

## Code adaptations (TE 2.5 API)

- Dynamic import of `apply_rotary_pos_emb` from `transformer_engine.pytorch.attention.rope` with fallback to old location.
- Updated imports:
  - `SplitAlongDim` from `transformer_engine.pytorch.attention.multi_head_attention`.
  - `check_set_window_size` from `transformer_engine.pytorch.attention.dot_product_attention.utils`.
- These changes fix prior import/runtime errors; CLI now loads.

## Runtime validation and issues

- `cosmos_predict1/diffusion/inference/gen3c_single_image.py --help` runs.
- Offload runs:
  - 448x800: tensor concat size mismatch (latent grid mismatch inside `general_dit_video_conditioned.py`).
  - 704x1280: earlier OOM during tokenizer; with allocator tweak we retried smaller 384x640 and still hit concat mismatch (Expected 88 vs 48).

## Current status

- Environment and imports are good.
- Offloaded inference failing due to resolution/latent alignment; needs a model-supported HxW (and possibly frame grid) or auto pad/crop.

## Next steps

- Use a known-good preset (e.g., 704x1280 with 121 frames) and allow auto-resize if available; otherwise, choose H and W as multiples of the stack stride (often 64) and consistent with the model’s latent grid.
- If memory is tight at 704x1280, try 576x1024 or 640x1152 (same aspect, divisible by 64), keep `--num_steps` low, keep offload flags on.
- If mismatch persists, add a guard to align/validate spatial sizes before the first concat in `general_dit_video_conditioned.py` or enable any built-in resize in the pipeline if available.

Date: 2025-08-27
