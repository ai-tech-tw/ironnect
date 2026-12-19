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
  - **Review Workflow**:
    - Once a PR is created, ALWAYS comment `/gemini review` in the GitHub PR after every commit.
    - If you disagree with a review, ALWAYS use a GitHub comment starting with `/gemini {{message}}` to provide justification.

## Commit Guidelines

- Follow Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`, `perf:`, `style:`, `ci:`, `build:`).
- No Git hooks are configured; commit normally with `git commit`.

## Project Architecture

Ironnect packages the **Gemma 3 270M** GGUF model (`gemma-3-270m-it-Q4_K_M.gguf`) into a standalone [llamafile](https://github.com/mozilla-ai/llamafile) executable and a multi-stage Docker container.

- Exposes the built-in `llamafile` OpenAI-compatible HTTP server on port `8080` with no built-in authentication.
- The legacy Flask LLM gateway (`app.py`, `config.py`, `providers/`) has been removed.

### Directory Structure Map

- `.args`: Default embedded llamafile arguments (one flag/value per line, `/zip/gemma-3-270m-it-Q4_K_M.gguf`, `--server`, `--host 0.0.0.0`, `--port 8080`, `...`).
- `download_model.sh`: Downloads `gemma-3-270m-it-Q4_K_M.gguf` into `models/`.
- `build_llamafile.sh`: Downloads pinned `llamafile` and `zipalign` binaries from `mozilla-ai/llamafile` releases, ensures the model is present, and packages `dist/gemma-3-270m-it-Q4_K_M.llamafile`.
- `startup.sh`: Launches the packaged `.llamafile` in server mode using `APP_HOST` (default `0.0.0.0`), `APP_PORT` (default `8080`), and `LLAMAFILE_PATH`.
- `Dockerfile`: Multi-stage Debian slim build (`builder` packages the llamafile; runtime runs as non-root user `recv` UID/GID `3000` exposing port `8080`).
- `.github/workflows/main.yml`: Builds and pushes the Docker image to GHCR on push to `main` and triggers the deploy webhook.
