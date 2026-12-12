# Profile: `tauri-svelte`

Target stack: **Tauri v2** (Rust backend workspace or `src-tauri`) + **Svelte 5 / SvelteKit** (`ssr = false`,
`@sveltejs/adapter-static`) + **TypeScript (strict)** + **pnpm**.

Align coding conventions with `rust-best-practices`, `svelte-best-practices`, and `typescript-best-practices`.

---

## 1. Oxc & Rust Configuration

- **Oxc & TypeScript (`svelte-static` delta)**: Inherit the canonical `.oxlintrc.json`, `.oxfmtrc.json`, `tsconfig.json`
  strict flags, `package.json` scripts (`oxlint --deny-warnings`,
  `svelte-check --tsconfig ./tsconfig.json --fail-on-warnings`), and `.npmrc` supply-chain hardening from
  [`svelte-static.md`](./svelte-static.md#1-canonical-oxc--typescript-configuration), adding only Rust/Tauri paths to
  `ignorePatterns`:
  - `.oxlintrc.json` `ignorePatterns` additions: `"**/src-tauri/**"`, `"**/target/**"`, `"**/crates/**"` (plus optional
    `"files": ["**/*.test.ts", "**/*.spec.ts"]` override if tests require `typescript/no-explicit-any: off`; keep
    `no-explicit-any` **enabled** on all production `*.svelte` and `*.svelte.ts` files).
  - `.oxfmtrc.json` `ignorePatterns` additions: `"src-tauri"`, `"target"`, `"crates"`.
- **Rust Quality & Cargo Profiles**:
  - Enforce workspace-wide compiler/Clippy lints in root `Cargo.toml` (`[workspace.lints]` or `[lints]`):
    - `clippy.unwrap_used = "deny"`, `clippy.expect_used = "deny"`, `clippy.panic = "deny"` (allow in `#[cfg(test)]`).
    - Enforce unused-dependency and manifest hygiene: configure `[workspace.lints.cargo]` / `[lints.cargo]`
      (`unused_dependencies`, `unused_workspace_dependencies`) alongside `CARGO_BUILD_WARNINGS=deny` in `lint:rust` / CI
      so `cargo::*` manifest lints fail non-zero, and run `cargo-shear --deny-warnings` alongside `cargo clippy` when
      installed to cover `[dev-dependencies]`, cross-`cfg` branches, and unlinked files; resolve all `cargo::*` manifest
      lints (including deprecated keys).
  - Centralize shared crate versions in `[workspace.dependencies]` for multi-crate repos.
  - Configure resource-efficient profiles:
    - `[profile.release]`: `lto = "thin"`, `strip = "symbols"`, `codegen-units = 1`.
    - `[profile.dev.package."*"]`: `opt-level = 2` (fast runtime for dependencies without slowing incremental app
      builds).
- **Worktree-Safe Cargo Caching**:
  - Never share `CARGO_TARGET_DIR` globally across parallel `.worktrees/*` builds (concurrent invocations block on
    `.cargo-lock`).
  - Keep project `.cargo/config.toml` free of user-specific wrapper paths; rely on user-level `~/.cargo/config.toml`
    with `rustc-wrapper = "sccache"` and `build-dir = "{cargo-cache-home}/build/{workspace-path-hash}"` (Cargo 1.91+)
    to share compiled Rust artifacts across worktrees without lock contention.

---

## 2. `mise.toml` Template

Prevent Cargo lock contention and redundant compilation:

- Do **not** run `cargo check`, `cargo clippy`, and `cargo test` in parallel (`clippy` already type-checks; `test:rust`
  waits for `lint:rust`).
- Do **not** set a shared `CARGO_TARGET_DIR` across parallel worktrees; rely on user-level `sccache` and
  `build.build-dir` instead.
- For single-package Tauri repos (`Cargo.toml` under `src-tauri/` rather than workspace root), pass
  `--manifest-path src-tauri/Cargo.toml` (or set `dir = "src-tauri"`).
- Derive `<AppName>` strictly from `tauri.conf.json` (`productName`), never hardcoded.

```toml
[tools]
rust = "latest"
node = "lts"
pnpm = "latest"
rumdl = "latest"

[tasks.sync]
description = "Generate SvelteKit types (and IPC bindings if configured)"
run = "pnpm sync"

[tasks."check:web"]
description = "Typecheck Svelte and TypeScript"
depends = ["sync"]
run = "pnpm check"

[tasks."check:rust"]
description = "Quick compile check for Rust workspace"
run = "cargo check --workspace --all-targets"

[tasks.typecheck]
description = "Typecheck Rust and frontend workspaces"
alias = "check"
depends = ["check:rust", "check:web"]

[tasks."lint:rust"]
description = "Lint Rust workspace with clippy and deny Cargo manifest warnings"
env = { CARGO_BUILD_WARNINGS = "deny" }
run = "cargo clippy --workspace --all-targets --all-features -- -D warnings"

[tasks."lint:web"]
description = "Lint frontend with oxlint"
run = "pnpm lint"

[tasks."lint:md"]
description = "Lint Markdown files with rumdl"
run = "rumdl check ."

[tasks.lint]
description = "Lint Rust, frontend, and Markdown codebases"
depends = ["lint:rust", "lint:web", "lint:md"]

[tasks."format:rust"]
description = "Format Rust codebase"
run = "cargo fmt --all"

[tasks."format:web"]
description = "Format frontend codebase"
run = "pnpm format"

[tasks."format:md"]
description = "Format Markdown files with rumdl"
run = "rumdl fmt ."

[tasks.format]
description = "Format Rust, frontend, and Markdown codebases"
alias = "fmt"
depends = ["format:rust", "format:web", "format:md"]

[tasks."format:rust:check"]
description = "Check Rust formatting"
run = "cargo fmt --all --check"

[tasks."format:web:check"]
description = "Check frontend formatting"
run = "pnpm format:check"

[tasks."format:md:check"]
description = "Check Markdown formatting with rumdl"
run = "rumdl fmt --check ."

[tasks."format:check"]
description = "Check formatting across Rust, frontend, and Markdown codebases"
alias = "fmt:check"
depends = ["format:rust:check", "format:web:check", "format:md:check"]

[tasks."test:rust"]
description = "Run Rust workspace tests"
wait_for = ["lint:rust", "format:rust:check"]
run = "cargo test --workspace"

[tasks."test:web"]
description = "Run frontend tests"
wait_for = ["sync"]
run = "pnpm test"

[tasks.test]
description = "Run Rust and frontend test suites"
depends = ["test:rust", "test:web"]

[tasks."desktop:dev"]
description = "Launch Tauri desktop app in development mode"
run = "pnpm tauri dev"

[tasks.build]
description = "Build production Tauri application"
run = "pnpm tauri build"

[tasks.verify]
description = "Run full verification suite without redundant cargo check"
depends = ["format:check", "lint", "check:web", "test"]
```

*(If `cargo-nextest` is used, set `cargo nextest run` in `test:rust`; if IPC bindings like `tauri-specta` are
configured, run them in `tasks.generate` and wire `generate` before `check:web` / `test:web`.)*

---

## 3. `.rtk/filters.toml` Template (Self-Contained)

Include `svelte-check`, `pnpm-lint`, `pnpm-test`, and `rumdl` from
[`svelte-static.md`](./svelte-static.md#3-rtkfilterstoml-template-self-contained), plus the Rust/Tauri filters below:

```toml
[filters.tauri]
description = "Compact Tauri build and dev output — strip compile and bundling noise, keep diagnostics"
match_command = "^(cargo\\s+tauri|pnpm\\s+(run\\s+)?tauri|tauri)\\b"
strip_ansi = true
strip_lines_matching = [
  "^\\s*$",
  "^\\s*(Compiling|Checking|Downloaded|Downloading|Fetch|Fresh|Updating\\s+crates\\.io)\\s",
  "^\\s*>\\s*vite\\s+build",
  "^\\s*vite\\s+v[\\d.]+\\s+building",
  "^\\s*transforming\\s*\\([\\d/]+\\)",
]
max_lines = 40
truncate_lines_at = 140

[[tests.tauri]]
name = "strips compilation and vite noise"
input = """
   Compiling tauri v2.0.0
   Fresh serde v1.0.195
> vite build
transforming (12/50)
Running app
"""
expected = "Running app"

[[tests.tauri]]
name = "preserves tauri build error"
input = """
   Compiling app v0.1.0
error[E0425]: cannot find value `foo` in this scope
 --> src/main.rs:12:5
"""
expected = """error[E0425]: cannot find value `foo` in this scope
 --> src/main.rs:12:5"""

[filters.cargo-check]
description = "Compact cargo check and clippy output — strip compile/check steps, keep diagnostics"
match_command = "^cargo\\s+(check|clippy)\\b"
strip_ansi = true
strip_lines_matching = [
  "^\\s*$",
  "^\\s*(Checking|Compiling|Downloaded|Downloading|Fetch|Fresh)\\s",
  "^\\s*Finished\\s+",
]
on_empty = "cargo: ok"
max_lines = 50
truncate_lines_at = 140

[[tests.cargo-check]]
name = "condenses clean cargo output"
input = """
   Checking app-domain v0.1.0
   Finished `dev` profile [unoptimized + debuginfo] target(s) in 2.15s
"""
expected = "cargo: ok"

[[tests.cargo-check]]
name = "preserves clippy warnings"
input = """
   Checking app-domain v0.1.0
warning: unused variable: `data`
 --> crates/domain/src/lib.rs:10:9
"""
expected = """warning: unused variable: `data`
 --> crates/domain/src/lib.rs:10:9"""
```

---

## 4. Target Architecture & Security Rules (for `AGENTS.md`)

### Rust Backend (Graduated Hexagonal Architecture)

- **Graduated Modularization**:
  - Small/single-context apps: enforce `domain/`, `application/`, `infrastructure/` module boundaries inside
    `src-tauri/src/` using `pub(crate)` visibility without premature crate splitting.
  - Multi-context apps: graduate to a Cargo workspace (`crates/<app>-<context>` +
    `crates/<app>-<context>-infrastructure`) with `[workspace.dependencies]` and `[workspace.lints]`.
- **Hexagonal Layer Rules**:
  - **Domain (`domain/`)**: Pure Rust entities, value objects, domain errors, events, and port traits.
    **Zero framework dependencies** (no `tauri`, `sqlx`, `reqwest`).
  - **Application (`application/`)**: Use cases/handlers depending only on `domain/` and port traits (`<P: Port>` or
    `&dyn Port`).
  - **Infrastructure (`infrastructure/`)**: Adapters (SQLite/SQLx, HTTP, filesystem, OS keychain via `keyring`)
    translating external DTOs/rows at the boundary.
  - **Composition Root (`src-tauri/src/` or `apps/desktop/src/`)**: Thin `#[tauri::command]` adapters validating input
    DTOs and delegating to use cases. Cross-context communication uses ports or an event bus, never importing another
    context's infrastructure.
- **IPC Contracts & Structured Errors**:
  - Generate TypeScript IPC bindings with `tauri-specta` (or `ts-rs`) wired into `mise run generate` and verified in CI
    rather than duplicating Rust/TS DTOs by hand.
  - Define typed `thiserror` `AppError` enums serialized with tagged JSON
    (`#[serde(tag = "code", content = "details")]`) and log internal diagnostics with `tracing`—never return raw
    `Result<T, String>` or leak stack/internal details to the UI.
- **Concurrency & Resource Hygiene**:
  - Offload CPU-bound or blocking sync I/O work from async commands via `tokio::task::spawn_blocking`.
  - Use bounded channels (`tokio::sync::mpsc::channel(N)`) for background pipelines/streams.

### Tauri v2 Security Baseline (MANDATORY)

- **Least-Privilege Capabilities (`src-tauri/capabilities/*.json`)**: Grant only the minimum required plugin permissions
  and explicit path/URL/command scopes; forbid wildcard `fs:allow-*` or unrestricted `shell:allow-execute`.
- **Strict CSP (`tauri.conf.json`)**: Define an explicit `app.security.csp` policy; prohibit `unsafe-inline` /
  `unsafe-eval` scripts and raw `{@html ...}` on untrusted data.
- **IPC & Secrets**: Validate all command arguments at the Rust boundary; store tokens/secrets exclusively in the OS
  Keychain (`keyring`), never in `localStorage`, plain config files, or committed `.env` files.

### Svelte 5 Frontend

- Inherit Svelte 5 Runes (`$state.raw` for large collections), strict TS, boundary validation (`valibot`/`zod`),
  no-barrel-files, and feature-colocation rules from
  [`svelte-static.md`](./svelte-static.md#4-target-architecture-rules-for-agentsmd).
- Set `ssr = false` in `+layout.ts`.
- **No Direct Tauri IPC in UI**: Components and `+page.svelte` routes must NEVER import `@tauri-apps/api` directly;
  route all `invoke` / `listen` calls through `clients/` / `infrastructure/` adapters and `services/`.

---

## 5. GitHub Workflows (`.github/workflows/`)

- **`pr-check.yml`**:
  - Top-level `permissions: contents: read`,
    `concurrency: { group: pr-${{ github.head_ref }}, cancel-in-progress: true }`, `timeout-minutes: 30`.

  - Install Tauri v2 Linux system libraries on `ubuntu-latest`:

    ```bash
    sudo apt-get update && sudo apt-get install -y \
      libwebkit2gtk-4.1-dev libayatana-appindicator3-dev librsvg2-dev pkg-config libssl-dev mold clang
    ```

  - Setup via `jdx/mise-action` + `swatinem/rust-cache@v2` -> `pnpm install --frozen-lockfile` -> `mise run verify`
    (plus `cargo-deny` check if configured).
- **`release.yml`** (optional): `concurrency: { group: release, cancel-in-progress: false }`, `semantic-release` (with
  `tomato-toml` when bumping `Cargo.toml`) + `tauri-apps/tauri-action@v1`.
