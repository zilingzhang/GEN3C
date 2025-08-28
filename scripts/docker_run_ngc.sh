#!/usr/bin/env bash
set -euo pipefail

IMAGE_TAG=${IMAGE_TAG:-nvcr.io/${USER}/gen3c:ngc-25.08}

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
REPO_ROOT=$(cd "${SCRIPT_DIR}/.." && pwd)

CHECKPOINTS_DIR=${CHECKPOINTS_DIR:-${REPO_ROOT}/checkpoints}
mkdir -p "${CHECKPOINTS_DIR}"

docker run --rm -it \
  --gpus all \
  --ipc=host \
  --ulimit memlock=-1 \
  --ulimit stack=67108864 \
  -e CONDA_DEFAULT_ENV=cosmos-predict1 \
  -v "${REPO_ROOT}:/workspace:rw" \
  -v "${CHECKPOINTS_DIR}:/workspace/checkpoints:rw" \
  -w /workspace \
  ${IMAGE_TAG} \
  bash -lc 'source activate cosmos-predict1; bash'
