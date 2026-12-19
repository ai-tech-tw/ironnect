#!/bin/sh
# startup.sh - Start the Gemma 3 270M llamafile server behind Caddy
# SPDX-License-Identifier: MIT
# (c) Taiwan Web Technology Promotion Organization

set -eu

LLAMAFILE_PATH="${LLAMAFILE_PATH:-dist/gemma-3-270m-it-Q4_K_M.llamafile}"
CADDYFILE_PATH="${CADDYFILE_PATH:-Caddyfile}"
APP_HOST="${APP_HOST:-0.0.0.0}"
APP_PORT="${APP_PORT:-8000}"
LLAMAFILE_PORT="${LLAMAFILE_PORT:-8080}"
IRONNECT_TRIAL_PASSPHRASE="${IRONNECT_TRIAL_PASSPHRASE:-zr3Pjc68z4bOtw==}"

export APP_HOST APP_PORT LLAMAFILE_PORT IRONNECT_TRIAL_PASSPHRASE

if [ ! -x "$LLAMAFILE_PATH" ]; then
    echo "Error: llamafile not found or not executable at $LLAMAFILE_PATH" >&2
    exit 1
fi

if ! command -v caddy >/dev/null 2>&1; then
    echo "Error: caddy not found in PATH" >&2
    exit 1
fi

if [ ! -f "$CADDYFILE_PATH" ]; then
    echo "Error: Caddyfile not found at $CADDYFILE_PATH" >&2
    exit 1
fi

# Start llamafile bound to localhost; Caddy exposes APP_PORT publicly.
"$LLAMAFILE_PATH" \
    --server \
    --host 127.0.0.1 \
    --port "$LLAMAFILE_PORT" \
    "$@" &
LLAMAFILE_PID=$!

cleanup() {
    kill "$LLAMAFILE_PID" 2>/dev/null || true
    wait "$LLAMAFILE_PID" 2>/dev/null || true
}
trap cleanup INT TERM EXIT

caddy run --config "$CADDYFILE_PATH" --adapter caddyfile &
CADDY_PID=$!

# Exit if either process exits unexpectedly.
while kill -0 "$LLAMAFILE_PID" 2>/dev/null && kill -0 "$CADDY_PID" 2>/dev/null; do
    sleep 1
done

if kill -0 "$CADDY_PID" 2>/dev/null; then
    kill "$CADDY_PID" 2>/dev/null || true
    wait "$CADDY_PID" 2>/dev/null || true
fi

exit 1
