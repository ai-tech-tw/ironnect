#!/bin/sh
# download_model.sh - Download the Gemma 3 270M GGUF model file
# SPDX-License-Identifier: MIT
# (c) Taiwan Web Technology Promotion Organization

set -eu

MODEL_URL="${MODEL_URL:-https://ncurl.xyz/s/SGi_ypqHR}"
MODEL_DIR="${MODEL_DIR:-models}"
MODEL_FILE="${MODEL_FILE:-gemma-3-270m-it-Q4_K_M.gguf}"
MODEL_PATH="${MODEL_PATH:-$MODEL_DIR/$MODEL_FILE}"

mkdir -p "$(dirname "$MODEL_PATH")"

if [ -f "$MODEL_PATH" ]; then
    echo "Model already exists at $MODEL_PATH, skipping download."
    exit 0
fi

echo "Downloading model to $MODEL_PATH..."
curl -fSL -o "$MODEL_PATH" "$MODEL_URL"
echo "Model downloaded: $MODEL_PATH"
