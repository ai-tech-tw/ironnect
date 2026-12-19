# Ironnect

Ironnect packages **Gemma 3 270M** (`gemma-3-270m-it-Q4_K_M.gguf`) as a standalone [llamafile](https://github.com/mozilla-ai/llamafile) executable and Docker container. In server deployments, Caddy listens on port `8000` and reverse-proxies authenticated requests (`Authorization: Bearer $IRONNECT_TRIAL_PASSPHRASE`) to the local `llamafile` OpenAI-compatible HTTP server on port `8080`.

## Prerequisites

- POSIX `sh`
- `curl`
- `caddy` (for running `startup.sh` locally)
- Docker (optional, for containerized builds and deployment)

## Get Started

### Build the standalone llamafile

```bash
sh build_llamafile.sh
```

This downloads the GGUF model, fetches the pinned `llamafile` and `zipalign` release binaries from `mozilla-ai/llamafile`, and bundles the model with `.args` into `dist/gemma-3-270m-it-Q4_K_M.llamafile`.

### Run locally

Run the packaged executable directly (listens on port `8080` with no authentication):

```bash
./dist/gemma-3-270m-it-Q4_K_M.llamafile
```

Or launch it behind Caddy on port `8000` via `startup.sh`:

```bash
sh startup.sh
```

### Run with Docker

```bash
docker build -t ironnect .
docker run --rm -p 8000:8000 ironnect
```

Once running behind Caddy, send requests to `http://localhost:8000/v1/*` with the bearer token:

```bash
curl http://localhost:8000/v1/chat/completions \
  -H "Authorization: Bearer zr3Pjc68z4bOtw==" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gemma-3-270m",
    "messages": [{"role": "user", "content": "Hello!"}]
  }'
```

## Project Structure

```text
.
├── .args                # Default llamafile runtime arguments embedded via zipalign
├── Caddyfile            # Reverse proxy (:8000 -> 127.0.0.1:8080) with Bearer auth
├── build_llamafile.sh   # Downloads llamafile/zipalign + model and builds .llamafile
├── download_model.sh    # Downloads gemma-3-270m-it-Q4_K_M.gguf
├── startup.sh           # Launches llamafile on localhost and Caddy on APP_PORT
├── Dockerfile           # Multi-stage image builder and non-root runtime container
└── .github/workflows/   # CI workflow to build/push GHCR image and trigger deploy webhook
```

## Configuration

### Build variables (`download_model.sh` / `build_llamafile.sh`)

- `LLAMAFILE_VERSION`: `mozilla-ai/llamafile` release tag (default: `0.10.7`)
- `MODEL_URL`: URL to download the GGUF model (default: `https://ncurl.xyz/s/SGi_ypqHR`)
- `MODEL_DIR`: Directory storing downloaded model files (default: `models`)
- `MODEL_FILE`: Model filename (default: `gemma-3-270m-it-Q4_K_M.gguf`)
- `MODEL_PATH`: Full path to the model file (default: `$MODEL_DIR/$MODEL_FILE`)
- `ARGS_FILE`: Runtime arguments file embedded into the llamafile (default: `.args`)
- `BUILD_DIR`: Directory storing downloaded `llamafile` and `zipalign` binaries (default: `build`)
- `OUTPUT_DIR`: Output directory for the packaged executable (default: `dist`)
- `OUTPUT_NAME`: Output executable filename (default: `gemma-3-270m-it-Q4_K_M.llamafile`)
- `OUTPUT_PATH`: Full output path (default: `$OUTPUT_DIR/$OUTPUT_NAME`)

### Runtime variables (`startup.sh` / Docker)

- `APP_HOST`: Display host used in the greeting response (default: `0.0.0.0`)
- `APP_PORT`: Public Caddy listen port (default: `8000`)
- `LLAMAFILE_PORT`: Internal `llamafile` localhost port (default: `8080`)
- `LLAMAFILE_PATH`: Path to the `.llamafile` executable (default: `dist/gemma-3-270m-it-Q4_K_M.llamafile`, or `/workplace/gemma-3-270m-it-Q4_K_M.llamafile` in Docker)
- `CADDYFILE_PATH`: Path to the `Caddyfile` (default: `Caddyfile`, or `/workplace/Caddyfile` in Docker)
- `IRONNECT_TRIAL_PASSPHRASE`: Required `Authorization: Bearer <token>` passphrase for API requests (default: `zr3Pjc68z4bOtw==`)

## License

MIT License. See [LICENSE](LICENSE) for details.
