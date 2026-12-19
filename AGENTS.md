# Agent Development Guidelines for Ironnect

This repository follows a strict workflow. All AI agents (including assistants and coding agents) must adhere to these guidelines to ensure consistency and avoid common errors.

## Development Workflow

- **Primary Branch**: `rolling`
- **Stable Branch**: `main`
- **PR Strategy**:
  - NEVER target `main` directly for features or refinements.
  - ALWAYS create a feature branch (e.g. `feat/update-llamafile-version`) and target `rolling` as the base branch unless the user explicitly instructs otherwise.
  - The repository follows a `rolling -> main` flow for deployments.
  - **Language**: ALWAYS use **English** for all technical documentation, code comments, and Pull Request titles/descriptions.

## Commit Guidelines

- Follow Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`, `perf:`, `style:`, `ci:`, `build:`).
- No Git hooks are configured; commit normally with `git commit`.

## Project Architecture

Ironnect packages the **Gemma 3 270M** GGUF model (`gemma-3-270m-it-Q4_K_M.gguf`) into a standalone [llamafile](https://github.com/mozilla-ai/llamafile) executable and a multi-stage Docker container.

- In standalone mode, `.llamafile` exposes its built-in OpenAI-compatible HTTP server on port `8080`.
- In `startup.sh` and Docker deployments, `llamafile` binds to `127.0.0.1:8080` and **Caddy** listens on port `8000`, enforcing `Authorization: Bearer $IRONNECT_TRIAL_PASSPHRASE` (default `zr3Pjc68z4bOtw==`).
- The legacy Flask LLM gateway (`app.py`, `config.py`, `providers/`) has been removed.

### Directory Structure Map

- `.args`: Default embedded llamafile arguments (one flag/value per line, `/zip/gemma-3-270m-it-Q4_K_M.gguf`, `--server`, `--host 0.0.0.0`, `--port 8080`, `...`).
- `Caddyfile`: Reverse proxy from `:8000` to `127.0.0.1:8080` with CORS preflight handling, unauthenticated `/` greeting, and Bearer passphrase verification.
- `download_model.sh`: Downloads `gemma-3-270m-it-Q4_K_M.gguf` into `models/`.
- `build_llamafile.sh`: Downloads pinned `llamafile` and `zipalign` binaries from `mozilla-ai/llamafile` releases, ensures the model is present, and packages `dist/gemma-3-270m-it-Q4_K_M.llamafile`.
- `startup.sh`: Launches `llamafile` on `127.0.0.1:$LLAMAFILE_PORT` and Caddy on `:$APP_PORT` with clean signal handling.
- `Dockerfile`: Multi-stage build (`builder` packages the llamafile; `caddy:2-alpine` provides the Caddy binary; runtime runs on `debian:stable-slim` as non-root user `recv` UID/GID `3000` exposing port `8000`).
- `.github/workflows/main.yml`: Builds and pushes the Docker image to GHCR on push to `main` and triggers the deploy webhook.
