#!/bin/sh
# startup.sh - Start the Gemma 3 270M llamafile server
# SPDX-License-Identifier: MIT
# (c) Taiwan Web Technology Promotion Organization

set -eu

LLAMAFILE_PATH="${LLAMAFILE_PATH:-dist/gemma-3-270m-it-Q4_K_M.llamafile}"

if [ ! -x "$LLAMAFILE_PATH" ]; then
    echo "Error: llamafile not found or not executable at $LLAMAFILE_PATH" >&2
    exit 1
fi

set -- --server "$@"

if [ -n "${APP_HOST:-}" ]; then
    set -- "$@" --host "$APP_HOST"
fi

if [ -n "${APP_PORT:-}" ]; then
    set -- "$@" --port "$APP_PORT"
fi

exec "$LLAMAFILE_PATH" "$@"
