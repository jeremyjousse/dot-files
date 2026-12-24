---
name: repo-bootstrap
description: Bootstrap a new repository or upgrade an existing repository (`svelte-static`, `tauri-svelte`, `swift-apple`, or pluggable stack profiles) with Oxc and rumdl linting/formatting, unified `mise.toml` verification tasks, `.rtk/filters.toml`, GitHub workflows/labels/settings/rulesets, and synchronized `AGENTS.md` + `README.md` documentation.
---

# Repository Bootstrap & Upgrade Skill

Standardize repositories on proven tooling, CI automation, and living documentation without rewriting legacy application
source code during upgrades.

---

## Parameters

- **`type`** (auto-detected if omitted, confirm with user):
  - `svelte-static` — Svelte 5 + SvelteKit 2 (`@sveltejs/adapter-static`) + Tailwind CSS 4 + Vitest
  - `tauri-svelte` — Tauri v2 (Rust workspace / `src-tauri`) + Svelte 5 frontend (`pnpm`)
  - `swift-apple` — Swift 6 (iOS / iPadOS / macOS) with XcodeGen (`project.yml`), SwiftUI, and Swift Testing
  - *(Extensible)* — Additional language profiles (e.g., `python-uv`, `rust-cli`, `go`) follow the same
    `references/<type>.md` pluggable contract on top of the Universal Baseline below.
- **`mode`** (auto-detected):
  - `bootstrap` — Greenfield repository with minimal or no stack configuration
  - `upgrade` — Existing repository with partial or outdated tooling/docs

---

## Guardrails

- **Clean Baseline Prerequisite (`upgrade` Mode)**: Verify the working tree is clean (`git status --porcelain` is empty)
  before applying an upgrade; if uncommitted changes exist, stash them first
  (`git stash push -u -m "pre-repo-bootstrap"`) so bulk formatting or tooling diffs never mix with WIP.
- **No Legacy Code Refactoring in `upgrade` Mode**: NEVER restructure or rewrite existing application source code
  (`src/`, `crates/`, `Sources/`) to match the target architecture during an upgrade. Document target principles in
  `AGENTS.md` and `README.md` for future development, and report existing architectural gaps separately.
- **Systematic Oxc Migration**: For JS/TS/Svelte repositories, always migrate Prettier and ESLint to `oxfmt` and
  `oxlint` (`--deny-warnings`).
- **Non-Destructive Merges**: Preserve custom repo-specific `mise.toml` tasks, `AGENTS.md` domain context, and
  `README.md` product details; merge additions cleanly.
- **No Copy-Paste Identifiers**: Derive project name, bundle ID, binary name, and paths from the target repository
  (`package.json`, `Cargo.toml`, `project.yml`, `tauri.conf.json`)—never hardcode another app's identifiers.
- **No Direct Commits**: Follow SDLC Stage 4; never run `git commit` without explicit user approval.

---

## Phase 1: Discovery & Audit Matrix (Read-Only)

1. **Detect `type` and `mode`**:
   - Inspect root and workspace files (`package.json`, `svelte.config.*`, `Cargo.toml`, `src-tauri/`, `tauri.conf.json`,
     `project.yml`, `Package.swift`, `*.xcodeproj`).
   - Check existing baseline, tooling, and docs: `.editorconfig`, `.gitignore`, `mise.toml`, `.oxlintrc*`, `.oxfmtrc*`,
     `.prettierrc*`, `.eslintrc*`, `.rumdl.toml`, `.markdownlint*`, `.vscode/extensions.json`, `.vscode/settings.json`,
     `AGENTS.md`, `README.md`, `.rtk/filters.toml`, `.github/`, `.releaserc*`, `commitlint.config.*`, `.husky/`.
   - Check if a GitHub remote is configured (`git remote -v`). If linked to GitHub, dynamically resolve `{owner}/{repo}`
     from the target remote via `gh repo view --json nameWithOwner --jq '.nameWithOwner'` (never hardcode
     `jeremyjousse/<repo>`), then inspect:
     - Labels: `rtk gh label list`.
     - Repository merge settings: `gh repo view --json nameWithOwner,deleteBranchOnMerge,squashMergeAllowed,isPrivate`
       and `gh api repos/{owner}/{repo} --jq '{delete_branch_on_merge, allow_squash_merge, allow_auto_merge, private}'`
       (note: `gh repo view` exposes `deleteBranchOnMerge` and `squashMergeAllowed`, while `allow_auto_merge` /
       `autoMergeAllowed` is returned by the REST API endpoint).
     - Existing rulesets: `gh api repos/{owner}/{repo}/rulesets` (check for a `branch` ruleset targeting
       `~DEFAULT_BRANCH`). If rulesets return `403`/`404` on a private repository (GitHub Free limitation), record the
       warning rather than failing discovery.
   - If no GitHub remote is configured, note GitHub settings and rulesets as `Skipped (no GitHub remote)`.
2. **Output Gap Matrix**:
   Report each area as `OK` | `Update` | `Migrate` | `Missing` | `Skipped`:
   - Baseline hygiene (`.editorconfig`, `.gitignore`, clean working tree)
   - Task runner (`mise.toml`: `verify`, `lint`, `format`, `format:check`, `check`/`typecheck`, `test`, `build`,
     `generate` for Swift)
   - Linter & formatter (`oxlint` + `oxfmt`, Rust `clippy`/`rustfmt`, Swift conformance + `xcrun swift-format`, and
     Markdown `rumdl` + `rvben.rumdl` VS Code setup)
   - Warning strictness (flag tools or scripts configured to exit `0` on warnings, e.g., missing `--deny-warnings` on
     `oxlint`, `--fail-on-warnings` on `svelte-check`, `-D warnings` / `--all-features` on `cargo clippy`, missing
     `CARGO_BUILD_WARNINGS=deny` or `[workspace.lints.cargo]` / `[lints.cargo]` strictness for Cargo manifest lints,
     `SWIFT_TREAT_WARNINGS_AS_ERRORS: YES` in `project.yml`, or `.rtk/filters.toml` `match_output` rules that mask
     warnings)
   - RTK filters (`.rtk/filters.toml`)
   - GitHub automation (`sync-labels.yml`, grouped `dependabot.yml`, stack CI via `jdx/mise-action`, optional
     `release.yml`)
   - GitHub repository settings (`delete_branch_on_merge`, `allow_squash_merge`, `allow_auto_merge`)
   - Default-branch ruleset (`~DEFAULT_BRANCH`: `deletion`, `non_fast_forward`, `pull_request` with `0` approvals,
     `required_status_checks`, admin bypass)
   - Living docs (`AGENTS.md`, `README.md`, affected module `README.md`)

---

## Phase 2: Confirmation Gate (Mandatory)

1. Present the concrete list of files to create, update, migrate, or remove, together with planned GitHub repository
   merge settings (`delete_branch_on_merge`, `allow_squash_merge`, `allow_auto_merge`) and default-branch ruleset
   (`~DEFAULT_BRANCH`) changes (or note why they will be skipped, e.g., missing remote or GitHub Free private-repo
   limitation).
2. Ask `<= 3` focused questions only for genuine ambiguities (e.g., enable `semantic-release`?, GitHub Pages vs desktop
   release?, strict vs lean architecture rules for new code?).
3. **STOP AND WAIT** for explicit user confirmation before editing or installing packages.

---

## Phase 3: Apply Universal Baseline & Stack Profile

Load the pluggable profile matching `type`:

- [`references/svelte-static.md`](./references/svelte-static.md)
- [`references/tauri-svelte.md`](./references/tauri-svelte.md)
- [`references/swift-apple.md`](./references/swift-apple.md)

### 1. Editor & Git Baseline (`.editorconfig` & `.gitignore`)

- Ensure `.editorconfig` defines `root = true`, UTF-8, LF line endings, final newline, trim trailing whitespace, and
  indent rules matching `.oxfmtrc.json` / language conventions.
- Ensure `.gitignore` covers OS/editor artifacts (`.DS_Store`), environment files (`.env`, `.env.*`, `!.env.example`),
  linter caches (`.rumdl_cache/`), build/cache outputs (`node_modules/`, `dist/`, `build/`, `.svelte-kit/`, `target/`,
  `.build/`, `DerivedData/`), and generated `.xcodeproj` when `project.yml` is the source of truth.

### 2. Unified `mise.toml` Contract

Ensure `mise.toml` pins toolchains under `[tools]` (including `rumdl = "latest"` so `jdx/mise-action` provisions it in
CI) and exposes the standard tasks expected by SDLC verification (`rtk mise run verify`):

- `verify`: runs `format:check`, `lint`, `check` (alias `typecheck`), `test` (plus `generate` / `build` when required by
  the profile). Sequence dependent build/test tasks (e.g., `wait_for`) so parallel Cargo or `.svelte-kit` tasks never
  contend on locks.
- `lint` (including `lint:md` running `rumdl check .`), `format` (including `format:md` running `rumdl fmt .`),
  `format:check` (including `format:md:check` running `rumdl fmt --check .`), `check` (`alias = "typecheck"`), `test`,
  `build`.
- **Naming convention (`<task>:<variant>`)**: Always put the action first and the target/variant second (`lint:web`,
  `test:rust`, `build:ios`, `dev:desktop`, `format:web:check`—never `<variant>:<task>` like `desktop:dev`).
- Keep any existing project-specific tasks (e.g., `sqlx_prepare`, `migrate:*`, `dev:*`) intact.

### 3. Systematic Oxc Migration (`svelte-static`, `tauri-svelte`)

1. Add/update `oxlint` and `oxfmt` in `devDependencies` via `pnpm`, and pin `"packageManager"` in `package.json` with
   `.npmrc` supply-chain defaults (`ignore-scripts=true` or pnpm policy).
2. Create `.oxlintrc.json` (with `--deny-warnings` enforcement and keeping `typescript/no-explicit-any` active on
   production Svelte/TS files) and `.oxfmtrc.json` (ignoring `**/*.md` so `oxfmt` does not conflict with `rumdl`) per
   the stack profile.
3. Update `package.json` scripts (`lint`, `format`, `format:check`).
4. Remove legacy `.prettierrc*`, `.prettierignore`, `.eslintrc*`, `eslint.config.*`, and obsolete Prettier/ESLint
   packages from `package.json` once migrated.

### 4. Markdown Linting & VS Code Baseline (`rumdl`)

1. Create `.rumdl.toml` at the repository root:

   ```toml
   [global]
   exclude = ["CHANGELOG.md"]
   respect-gitignore = true

   [MD013]
   line-length = 120
   code-blocks = false
   tables = false
   reflow = true
   ```

2. Remove legacy `.markdownlint*` config files and `markdownlint*` packages or `davidanson.vscode-markdownlint`
   references during upgrades.

3. Configure VS Code workspace files:
   - `.vscode/extensions.json`: recommend `"rvben.rumdl"`.
   - `.vscode/settings.json`: set `"editor.defaultFormatter": "rvben.rumdl"` and `"editor.formatOnSave": true` under
     `"[markdown]"`, plus `"source.fixAll.rumdl": "explicit"` under `"editor.codeActionsOnSave"`.

### 5. RTK Filters (`.rtk/filters.toml`)

- Create or update `.rtk/filters.toml` using the self-contained TOML filter blocks (including `[filters.rumdl]`) and
  inline `[[tests.*]]` assertions from the selected `references/<type>.md` profile.
- Validate filter definitions with `rtk verify`.

### 6. GitHub Automation (`.github/`)

- **Standardize CI on `jdx/mise-action`**: Workflows must run `jdx/mise-action` and invoke `mise run ...` tasks directly
  rather than duplicating toolchains and raw check commands in YAML.

- **Workflow Guardrails**: Set explicit top-level `permissions` (least privilege, e.g., `contents: read`), `concurrency`
  (`cancel-in-progress: true` on PR workflows; `false` on deploy/release), and `timeout-minutes` on every job.

- **Labels Sync (No Duplication)**: Create `.github/workflows/sync-labels.yml` calling the centralized reusable workflow
  instead of duplicating `labels.yml`:

  ```yaml
  name: Sync labels
  on:
    workflow_dispatch:

  permissions:
    contents: read
    issues: write

  jobs:
    sync-labels:
      uses: jeremyjousse/.github/.github/workflows/label-synch.yml@main
  ```

- **Dependabot**: Create `.github/dependabot.yml` covering `github-actions` plus the stack ecosystem (`npm`, `cargo`,
  `swift`) with `groups:` configured to bundle minor/patch bumps and avoid PR storms.

- **CI & Release Workflows**: Add stack PR verification workflow (`pull_request.yml` / `pr-review.yml`), deploy workflow
  (`main.yml` for static pages if applicable), and `release.yml` (`semantic-release`) + `commitlint`/`.husky` when opted
  in.

### 7. GitHub Repository Settings & Default-Branch Ruleset

Run these steps idempotently in both `bootstrap` and `upgrade` modes after `.github/workflows/` are in place:

1. **Resolve Remote Dynamically**:
   - Resolve `{owner}/{repo}` from the target GitHub remote via
     `gh repo view --json nameWithOwner --jq '.nameWithOwner'` (never hardcode `jeremyjousse/<repo>`).
   - If no GitHub remote is configured, emit a warning and skip repository settings and ruleset configuration without
     failing the run.

2. **Apply Merge Settings**:
   - Enable auto-delete on merge, squash merge, and auto-merge:

     ```bash
     gh repo edit <owner>/<repo> --delete-branch-on-merge --enable-squash-merge --enable-auto-merge
     ```

   - Do **NOT** pass `--enable-merge-commit=false` or `--enable-rebase-merge=false`.

   - If `--enable-auto-merge` is rejected on a private repository due to GitHub Free plan limits, apply the supported
     flags (`gh repo edit <owner>/<repo> --delete-branch-on-merge --enable-squash-merge`), emit a clear warning about
     the GitHub Free private-repo limitation, and continue.

3. **Create or Idempotently Update Default-Branch Ruleset (`~DEFAULT_BRANCH`)**:
   - Determine the required CI check `context` from `.github/workflows/` (the job running `verify` / PR verification
     checks: use the job's `name:` field if set, otherwise its job key under `jobs:`).

   - Query `gh api repos/{owner}/{repo}/rulesets`:
     - If a ruleset already exists with `name == "Default branch protection"` (or targeting `~DEFAULT_BRANCH` with
       `target == "branch"`), update it in place via
       `gh api --method PUT repos/{owner}/{repo}/rulesets/<ruleset-id> --input -` so re-runs never create duplicates.
     - Otherwise, create it via `gh api --method POST repos/{owner}/{repo}/rulesets --input -`.

   - Payload (`~DEFAULT_BRANCH`, deletion & force-push protection, PR required with `0` approvals, required `verify` CI
     check, repository admins in `bypass_actors`):

     ```json
     {
       "name": "Default branch protection",
       "target": "branch",
       "enforcement": "active",
       "conditions": {
         "ref_name": {
           "include": ["~DEFAULT_BRANCH"],
           "exclude": []
         }
       },
       "bypass_actors": [
         {
           "actor_id": 5,
           "actor_type": "RepositoryRole",
           "bypass_mode": "always"
         }
       ],
       "rules": [
         { "type": "deletion" },
         { "type": "non_fast_forward" },
         {
           "type": "pull_request",
           "parameters": {
             "required_approving_review_count": 0,
             "dismiss_stale_reviews_on_push": false,
             "require_code_owner_review": false,
             "require_last_push_approval": false,
             "required_review_thread_resolution": false
           }
         },
         {
           "type": "required_status_checks",
           "parameters": {
             "strict_required_status_checks_policy": false,
             "do_not_enforce_on_create": false,
             "required_status_checks": [
               {
                 "context": "<verify-ci-check-context>"
               }
             ]
           }
         }
       ]
     }
     ```

   - **`semantic-release` Ruleset Compatibility**: Enabling `pull_request` or `required_status_checks` on
     `~DEFAULT_BRANCH` blocks direct `chore(release)` pushes made by `@semantic-release/git` with `secrets.GITHUB_TOKEN`
     (`GITHUB_TOKEN` cannot satisfy or bypass branch protection rulesets). Either configure a PAT or GitHub App token
     with a matching entry in `bypass_actors` (for OIDC PAT exchange setup, see the
     `professional-dktunited-oidc-pat-release` skill), or switch to a PR-based release flow such as `release-please`.

   - **GitHub Free Private-Repo Fallback**: If the repository is private and `gh api repos/{owner}/{repo}/rulesets`
     fails with a GitHub Free plan limitation (`403` / `404` / `422` upgrade-required response), emit a clear warning
     explaining the GitHub Free private-repo limitation and skip the unsupported ruleset without failing the run.

---

## Phase 4: Mandatory Documentation (`AGENTS.md` + `README.md`)

Always create or update both files in every `bootstrap` and `upgrade` run:

1. **`AGENTS.md`**:
   - **Project Overview & Stack**: Concise summary of app purpose, platforms, and frameworks.
   - **Target Architecture & Boundaries**: Embed the profile's target architecture rules (layer separation, state
     management, security/HIG/IPC rules). In `upgrade` mode, add a **Legacy Coexistence Rule**: existing source files
     remain untouched for now, and all new or modified features must follow the target architecture.
   - **Quality Commands**: Exact `rtk mise run ...` commands (`verify`, `lint`, `format:check`, `format`, `check`,
     `test`, `build`, `generate`).
   - **Project Synchronization Gate**: Generation steps required after file/schema/IPC changes (e.g.,
     `rtk mise run generate` for XcodeGen or `tauri-specta`).
   - **RTK & SDLC Rules**: Reference `.rtk/filters.toml`, `@RTK.md`, `sdlc-framework.instructions.md`, and
     `minimalist-engineering.instructions.md`.
   - **Living Documentation Rules**: Require root `AGENTS.md`, root `README.md`, and affected module `README.md` updates
     whenever architecture, modules, `mise` tasks, CLI/config, or public interfaces change (exempting pure internal
     bugfixes/refactors/tests with unchanged contracts).

2. **`README.md`**:
   - Ensure `README.md` accurately documents project purpose, tech stack, prerequisites (`mise`, `pnpm`, `rumdl`,
     Rust/Tauri, XcodeGen), quick start / setup, available `mise run` tasks, directory structure, and high-level
     architecture principles for human contributors.

---

## Phase 5: Verification & Pre-Commit Gate

1. Run `rtk verify` (when `.rtk/filters.toml` is present).

2. Run `rtk mise run verify` (and `rtk mise run generate` for `swift-apple`).

3. In `upgrade` mode, summarize any pre-existing architectural drift found in source code as informational notes or
   suggested follow-up GitHub issues (never modify that code).

4. Present `rtk git status`, changed files, and a proposed Conventional Commit plan. When Prettier -> `oxfmt` migration
   reformats existing source files, propose **two isolated commits** (never commit directly):
   1. `chore(repo): standardize tooling, CI, and documentation` (config, CI, `AGENTS.md`, `README.md`)
   2. `style(repo): reformat codebase with oxfmt` (formatting-only diff; optionally record its SHA in
      `.git-blame-ignore-revs`)

   **Wait for explicit user approval** before any `git commit`.
