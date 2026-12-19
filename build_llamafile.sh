#!/bin/sh
# build_llamafile.sh - Package Gemma 3 270M GGUF into a standalone llamafile
# SPDX-License-Identifier: MIT
# (c) Taiwan Web Technology Promotion Organization

set -eu

LLAMAFILE_VERSION="${LLAMAFILE_VERSION:-0.10.7}"
LLAMAFILE_RELEASE_URL="https://github.com/mozilla-ai/llamafile/releases/download/${LLAMAFILE_VERSION}"

MODEL_DIR="${MODEL_DIR:-models}"
MODEL_FILE="${MODEL_FILE:-gemma-3-270m-it-Q4_K_M.gguf}"
MODEL_PATH="${MODEL_PATH:-$MODEL_DIR/$MODEL_FILE}"

ARGS_FILE="${ARGS_FILE:-.args}"
BUILD_DIR="${BUILD_DIR:-build}"
OUTPUT_DIR="${OUTPUT_DIR:-dist}"
OUTPUT_NAME="${OUTPUT_NAME:-gemma-3-270m-it-Q4_K_M.llamafile}"
OUTPUT_PATH="${OUTPUT_PATH:-$OUTPUT_DIR/$OUTPUT_NAME}"

LLAMAFILE_BIN="$BUILD_DIR/llamafile-${LLAMAFILE_VERSION}"
ZIPALIGN_BIN="$BUILD_DIR/zipalign-${LLAMAFILE_VERSION}"

mkdir -p "$BUILD_DIR" "$OUTPUT_DIR"

if [ ! -f "$MODEL_PATH" ]; then
    MODEL_DIR="$MODEL_DIR" MODEL_FILE="$MODEL_FILE" MODEL_PATH="$MODEL_PATH" sh ./download_model.sh
fi

if [ ! -f "$LLAMAFILE_BIN" ]; then
    echo "Downloading llamafile ${LLAMAFILE_VERSION}..."
    curl -fSL -o "$LLAMAFILE_BIN" "${LLAMAFILE_RELEASE_URL}/llamafile-${LLAMAFILE_VERSION}"
    chmod +x "$LLAMAFILE_BIN"
fi

if [ ! -f "$ZIPALIGN_BIN" ]; then
    echo "Downloading zipalign ${LLAMAFILE_VERSION}..."
    curl -fSL -o "$ZIPALIGN_BIN" "${LLAMAFILE_RELEASE_URL}/zipalign-${LLAMAFILE_VERSION}"
    chmod +x "$ZIPALIGN_BIN"
fi

echo "Packaging ${OUTPUT_PATH}..."
cp "$LLAMAFILE_BIN" "$OUTPUT_PATH"
"$ZIPALIGN_BIN" -j0 "$OUTPUT_PATH" "$MODEL_PATH" "$ARGS_FILE"
chmod +x "$OUTPUT_PATH"

echo "Built llamafile: ${OUTPUT_PATH}"
