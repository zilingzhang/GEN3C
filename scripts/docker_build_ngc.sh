#!/usr/bin/env bash
set -euo pipefail

IMAGE_TAG=${IMAGE_TAG:-nvcr.io/${USER}/gen3c:ngc-25.08}

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
REPO_ROOT=$(cd "${SCRIPT_DIR}/.." && pwd)

echo "Building image: ${IMAGE_TAG}"
docker build -f "${REPO_ROOT}/Dockerfile.ngc" -t "${IMAGE_TAG}" "${REPO_ROOT}"
echo "Built ${IMAGE_TAG}"
