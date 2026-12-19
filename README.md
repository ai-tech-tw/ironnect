# Ironnect

Ironnect packages **Gemma 3 270M** (`gemma-3-270m-it-Q4_K_M.gguf`) as a standalone [llamafile](https://github.com/mozilla-ai/llamafile) executable and Docker container serving an OpenAI-compatible HTTP API on port `8080`.

## Prerequisites

- POSIX `sh`
- `curl`
- Docker (optional, for containerized builds and deployment)

## Get Started

### Build the standalone llamafile

```bash
sh build_llamafile.sh
```

This downloads the GGUF model, fetches the pinned `llamafile` and `zipalign` release binaries from `mozilla-ai/llamafile`, and bundles the model with `.args` into `dist/gemma-3-270m-it-Q4_K_M.llamafile`.

### Run locally

Run the packaged executable directly:

```bash
./dist/gemma-3-270m-it-Q4_K_M.llamafile
```

Or launch it via `startup.sh` (supports `APP_HOST`, `APP_PORT`, and extra `llamafile` flags):

```bash
sh startup.sh
```

### Run with Docker

```bash
docker build -t ironnect .
docker run --rm -p 8080:8080 ironnect
```

Once running, the OpenAI-compatible API is available without authentication at `http://localhost:8080/v1/*`:

```bash
curl http://localhost:8080/v1/chat/completions \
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
├── build_llamafile.sh   # Downloads llamafile/zipalign + model and builds .llamafile
├── download_model.sh    # Downloads gemma-3-270m-it-Q4_K_M.gguf
├── startup.sh           # Launches the packaged llamafile in server mode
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

- `APP_HOST`: Bind address (default: `0.0.0.0`)
- `APP_PORT`: Server port (default: `8080`)
- `LLAMAFILE_PATH`: Path to the `.llamafile` executable (default: `dist/gemma-3-270m-it-Q4_K_M.llamafile`, or `/workplace/gemma-3-270m-it-Q4_K_M.llamafile` in Docker)

## License

MIT License. See [LICENSE](LICENSE) for details.
