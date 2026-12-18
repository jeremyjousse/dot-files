# Project Agents Contract: dot-files

This document defines the architecture contract, conventions, and operational boundaries for OpenCode agents working
within this repository.

---

## Repository Identity & Nature

This repository is **NOT an application repository** (there is no backend, frontend, microservice, or domain business
logic). Instead, it is a **dotfiles, developer environment, and machine provisioning repository** for macOS.

Key responsibilities:

- **Centralized AI Agent Configuration**: Houses the single source of truth for shared AI coding assistant skills
  and universal instructions in `config/agents/` (mirrored to `~/.agents/` and shared across OpenCode, Pi Coding Agent,
  and GitHub Copilot CLI), alongside harness-specific configurations in `config/opencode/`, `config/pi/`, and
  `config/copilot/`.
- **Tool Configurations**: Houses dotfiles and configuration directories for daily developer tools (`zsh`, `git`,
  `nvim`, `ghostty`, `alacritty`, `zellij`, `starship`, `nushell`, `hammerspoon`, `vscode`, `zed`, `launchd`).
- **Provisioning & Automation**: Provides reproducible bootstrapping, scheduled sync scripts (`bootstrap.sh`,
  `scripts/*.sh`, `lib/*.sh`, `Makefile`), and package manifests (`install/*Brewfile`).

---

## Architectural Specificities & SDLC Exemptions

Because this is a configuration and dotfiles repository, the standard application architectural gates in the SDLC
Framework must be interpreted as follows:

### 1. Hexagonal & Layered Architecture Exemption

- **Strict Exemption**: Hexagonal Architecture, Clean Architecture, DDD, domain purity, application/infrastructure layer
  decoupling, interfaces, and ports/adapters **DO NOT APPLY** to this repository.
- **SDLC Agent Directives (`sdlc-readonly`, `sdlc-worker`)**:
  - Do **NOT** verify domain purity or inspect changes for architectural layer leaks during verification or reviews.
  - Do **NOT** attempt to refactor dotfile scripts into domain abstractions or layered architectures.

### 2. Dotfiles Architectural Principles

Implementations must adhere to dotfiles-specific conventions:

- **Isolated Tool Configs**: Each tool configuration lives in its designated subfolder under `config/<tool>/`.
- **Centralized AI Agent Authority**: Shared AI skills and universal instructions must be maintained in
  `config/agents/` (`skills/` and `instructions/`) so they sync as a mirror copy into `~/.agents/` (via `bootstrap.sh`,
  `mise run sync:agents`, or `make sync-agents`) and wire into OpenCode (`~/.config/opencode/`), Pi (`~/.pi/agent/`),
  and GitHub Copilot CLI (`~/.copilot/`) via `bootstrap.sh`. Harness-specific extensions live in `config/opencode/`
  (settings, commands, agents), `config/pi/` (prompt templates), and `config/copilot/` (custom `.agent.md` profiles).
  OpenCode V2 watches `~/.config/opencode/` (symlinked) and `~/.agents/` (mirrored copy) and hot-reloads on changes
  (or via `/reload`); after editing files under `config/agents/`, run `mise run sync:agents` (or `make sync-agents`)
  so `~/.agents/` reflects the updates. Other AI harnesses may require restarting active sessions.
- **Idempotency & Safety**: All shell automation in `bootstrap.sh` or `lib/*.sh` must remain idempotent (safe to run
  multiple times) and must back up non-symlinked existing files (`.back`) rather than destructively overwriting them.
- **Portability & POSIX Compliance**: Shell scripts should adhere to standard Bash/Zsh practices and pass syntax checks.

---

## Testing Policy: Zero Automated Test Suite

- **No Unit / Integration Tests**: This repository does NOT maintain automated test suites (e.g. `npm test` or
  `pnpm test` will fail by default with `"Error: no test specified"`).
- **SDLC Agent Directives**:
  - **Stage 3 (`sdlc-worker`)**: Do **NOT** attempt to write unit tests, create test files, or configure test
    frameworks for configuration or dotfile changes.
  - **Stage 4 (`sdlc-readonly`)**: The Test Coverage Assessment step is **NOT APPLICABLE (N/A)**. Agents must **NEVER**
    run `npm test` or `pnpm test`, and must never reject or block verification due to the absence of tests.
  - **Stage 5 (`sdlc-worker`)**: Do not request or expect unit tests during PR reviews.

---

## Quality Commands

SDLC verification (Stage 4 / `code-review` skill) must execute the following raw commands **without `rtk`** when
verifying working tree changes so diagnostics and exit-0 warnings are never hidden:

- **Standard Verification Suite** (runs both lint and format check):

  ```bash
  mise run verify
  ```

- **Format Check**:

  ```bash
  mise run format:check
  ```

  *(Underlying tools: `pnpm oxfmt --check`, `shfmt -d` via `format:sh:check`, and `rumdl fmt --check .` via
  `format:md:check`)*

- **Format Code**:

  ```bash
  rtk mise run format
  ```

  *(Underlying tools: `pnpm oxfmt`, `shfmt -w` via `format:sh`, and `rumdl fmt .` via `format:md`)*

- **Lint Check** (JavaScript/JSON, shell scripts, and Markdown):

  ```bash
  mise run lint
  ```

  *(Underlying tools: `pnpm oxlint`, `shellcheck` via `lint:sh`, and `rumdl check .` via `lint:md`)*

- **Typecheck**: `None (N/A)`

- **Test**: `None (N/A - dotfiles repository, do not run test suites)`

- **Build**: `None (N/A)`

---

## Project Synchronization Gate

Whenever new configuration files or directories are introduced under `config/`:

1. **Bootstrap Symlinking & Syncing**: Ensure `bootstrap.sh` contains the corresponding `link_config_files`,
   `copy_config_files`, or `sync_config_folder` entry to deploy the file/folder to its expected location under `$HOME`.
2. **AI Agent & OpenCode Configuration**: Changes under `config/opencode/` (symlinked) hot-reload on save in OpenCode
   V2; changes under `config/agents/` must be mirrored to `~/.agents/` with `mise run sync:agents` (or
   `make sync-agents`) before OpenCode reloads them (use `/reload` to force a full reload; do not tell the user to
   restart OpenCode). Inform the user if other active AI assistants (Pi, GitHub Copilot CLI) require a session restart.

---

## Git & Commit Conventions

- **Conventional Commits**: Commit messages must follow Conventional Commits format (without
  `body-max-line-length` or `footer-max-line-length` limits) and are consumed by `@semantic-release/commit-analyzer`
  in `.releaserc.json`.
  - Types: `feat`, `fix`, `chore`, `refactor`, `docs`, `style` (`fix`/`perf` -> `patch`, `feat` -> `minor`, breaking
    changes -> `major`, other non-breaking types -> `none`).

  - Recommended scopes: `opencode`, `zsh`, `git`, `nvim`, `ghostty`, `alacritty`, `brew`, `install`, `scripts`.

  - **Multi-line Bodies**: After `<type>(<scope>): <precise summary>`, leave a blank line and include a multi-line body
    explaining what changed, why, and caller/config impact (`git commit -F - <<'EOF'`).

  - **Breaking Changes**: Whenever a major version migration is needed, include **both** `!` in the header
    (`<type>(<scope>)!: <summary>`) AND a `BREAKING CHANGE: <migration details>` footer so
    `@semantic-release/commit-analyzer` triggers a major release.

  - Example:

    ```text
    feat(opencode): introduce centralized agents and commands

    What changed:
    - Move shared skills and instructions under config/agents/

    Why:
    - Keep one source of truth across OpenCode, Pi, and Copilot CLI

    Impact:
    - Existing symlinks require re-running bootstrap.sh
    ```

- **Pre-Commit Gate**: Agents must **NEVER** commit directly. Always propose the full multi-line commit message
  (with expected semver impact and without AI `Co-authored-by` trailers) and require explicit human approval before
  executing `git commit`.
