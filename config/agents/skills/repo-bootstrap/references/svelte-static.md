# Profile: `svelte-static`

Target stack: **Svelte 5** + **SvelteKit 2** (`@sveltejs/adapter-static`) + **Tailwind CSS 4** +
**TypeScript (strict)** + **Vitest** (+ optional Playwright).

Align coding conventions with `svelte-best-practices`, `tailwind-best-practices`, and `typescript-best-practices`.

---

## 1. Canonical Oxc & TypeScript Configuration

*(Canonical JS/TS/Svelte Oxc baseline; `tauri-svelte.md` inherits this baseline and only adds Rust/Tauri ignore
patterns.)*

`.oxlintrc.json`:

```json
{
 "$schema": "./node_modules/oxlint/configuration_schema.json",
 "plugins": ["typescript", "unicorn", "oxc"],
 "categories": {
  "correctness": "error"
 },
 "rules": {
  "no-unused-vars": [
   "error",
   {
    "argsIgnorePattern": "^_",
    "varsIgnorePattern": "^_",
    "caughtErrorsIgnorePattern": "^_"
   }
  ]
 },
 "env": {
  "builtin": true,
  "browser": true,
  "node": true,
  "svelte": true
 },
 "ignorePatterns": ["**/build/**", "**/.svelte-kit/**", "**/dist/**", "**/node_modules/**"],
 "overrides": [
  {
   "files": ["**/*.svelte", "**/*.svelte.ts"],
   "rules": {
    "prefer-const": "off"
   }
  }
 ]
}
```

`.oxfmtrc.json`:

```json
{
 "useTabs": true,
 "singleQuote": true,
 "trailingComma": "none",
 "printWidth": 100,
 "sortPackageJson": false,
 "sortTailwindcss": {},
 "svelte": {},
 "ignorePatterns": [
  "**/*.md",
  ".DS_Store",
  "node_modules",
  "/build",
  "/.svelte-kit",
  "/package",
  ".env",
  ".env.*",
  "!.env.example",
  "pnpm-lock.yaml"
 ]
}
```

`tsconfig.json` strict compiler baseline (merge with SvelteKit's `extends: "./.svelte-kit/tsconfig.json"`):

- `"strict": true`
- `"noUncheckedIndexedAccess": true`
- `"verbatimModuleSyntax": true`

`package.json` scripts & supply-chain hygiene:

- `"sync": "svelte-kit sync"`
- `"check": "svelte-kit sync && svelte-check --tsconfig ./tsconfig.json --fail-on-warnings"`
- `"lint": "oxlint --deny-warnings"`
- `"format": "oxfmt"`
- `"format:check": "oxfmt --check"`
- `"test": "vitest run"`
- Pin `"packageManager": "pnpm@<version>"` and harden `.npmrc` (e.g., `strict-peer-dependencies=true`,
  `ignore-scripts=true` unless required).
- Remove `.prettierrc*`, `.prettierignore`, `.eslintrc*`, `eslint.config.*`, and obsolete `prettier*` / `eslint*`
  devDependencies.

---

## 2. `mise.toml` Template

Run `sync` before `check`, `test`, and `build` so parallel tasks never race on `.svelte-kit/` type generation.

```toml
[tools]
node = "lts"
pnpm = "latest"
rumdl = "latest"

[tasks.sync]
description = "Generate SvelteKit types and routes"
run = "pnpm sync"

[tasks."lint:web"]
description = "Lint frontend code with oxlint"
run = "pnpm lint"

[tasks."lint:md"]
description = "Lint Markdown files with rumdl"
run = "rumdl check ."

[tasks.lint]
description = "Lint frontend and Markdown codebases"
depends = ["lint:web", "lint:md"]

[tasks."format:web"]
description = "Format frontend code with oxfmt"
run = "pnpm format"

[tasks."format:md"]
description = "Format Markdown files with rumdl"
run = "rumdl fmt ."

[tasks.format]
description = "Format frontend and Markdown codebases"
depends = ["format:web", "format:md"]

[tasks."format:web:check"]
description = "Check frontend formatting with oxfmt"
run = "pnpm format:check"

[tasks."format:md:check"]
description = "Check Markdown formatting with rumdl"
run = "rumdl fmt --check ."

[tasks."format:check"]
description = "Check formatting across frontend and Markdown codebases"
depends = ["format:web:check", "format:md:check"]

[tasks.check]
description = "Type-check code with svelte-check"
alias = "typecheck"
depends = ["sync"]
run = "pnpm check"

[tasks.test]
description = "Run unit tests with vitest"
wait_for = ["sync"]
run = "pnpm test"

[tasks.dev]
description = "Start development server"
run = "pnpm dev"

[tasks.build]
description = "Build static site for production"
depends = ["check"]
run = "pnpm build"

[tasks.preview]
description = "Preview production build"
run = "pnpm preview"

[tasks.verify]
description = "Run full quality verification suite"
depends = ["format:check", "lint", "check", "test", "build"]
```

---

## 3. `.rtk/filters.toml` Template (Self-Contained)

Use `strip_lines_matching` + `on_empty` (avoid `match_output` on combined commands so `oxlint` errors are never masked).

```toml
schema_version = 1

[filters.svelte-check]
description = "Compact svelte-check diagnostics output"
match_command = "^(pnpm\\s+(run\\s+)?check|svelte-check)\\b"
strip_ansi = true
match_output = [
  { pattern = "svelte-check found 0 errors and 0 warnings", message = "svelte-check: ok (0 errors, 0 warnings)" },
]
strip_lines_matching = [
  "^\\s*$",
  "^Loading svelte-check in workspace:",
  "^Getting Svelte diagnostics\\.\\.\\.",
  "^\\$ svelte-kit sync",
]
max_lines = 40

[[tests.svelte-check]]
name = "condenses clean check output"
input = """
$ svelte-kit sync && svelte-check --tsconfig ./tsconfig.json --fail-on-warnings
Loading svelte-check in workspace: /app
Getting Svelte diagnostics...
svelte-check found 0 errors and 0 warnings
"""
expected = "svelte-check: ok (0 errors, 0 warnings)"

[[tests.svelte-check]]
name = "preserves diagnostics error"
input = """
/src/routes/+page.svelte:10:5
Error: Type 'number' is not assignable to type 'string'.
"""
expected = """/src/routes/+page.svelte:10:5
Error: Type 'number' is not assignable to type 'string'."""

[filters.pnpm-lint]
description = "Compact oxlint and oxfmt output while preserving diagnostics"
match_command = "^(pnpm\\s+(run\\s+)?(lint|format:check)|oxlint|oxfmt)\\b"
strip_ansi = true
strip_lines_matching = [
  "^\\s*$",
  "^\\$ (oxfmt|oxlint)",
  "^Checking formatting\\.\\.\\.",
  "^All matched files use the correct format\\.$",
  "^Finished in ",
  "^Found 0 warnings and 0 errors\\.$",
  "^✓ Lockfile passes",
  "^Done in ",
]
on_empty = "lint/format: ok"
max_lines = 40

[[tests.pnpm-lint]]
name = "condenses clean format check"
input = """
$ oxfmt --check
Checking formatting...

All matched files use the correct format.
Finished in 12ms on 24 files using 10 threads.
"""
expected = "lint/format: ok"

[[tests.pnpm-lint]]
name = "preserves oxlint violations"
input = """
$ oxlint --deny-warnings
src/routes/+page.svelte:4:10: error eslint(no-unused-vars): Variable 'foo' is declared but never used.
"""
expected = "src/routes/+page.svelte:4:10: error eslint(no-unused-vars): Variable 'foo' is declared but never used."

[filters.pnpm-test]
description = "Compact pnpm test runner output"
match_command = "^pnpm\\s+(run\\s+)?test\\b"
strip_ansi = true
strip_lines_matching = [
  "^\\s*$",
  "^>\\s*vitest",
  "^\\$ vitest",
  "^✓ Lockfile passes",
  "^Lockfile is up to date",
  "^Done in ",
]
max_lines = 40
truncate_lines_at = 140

[[tests.pnpm-test]]
name = "strips pnpm banner noise"
input = """
$ vitest
✓ Lockfile passes supply-chain policies
Done in 323ms using pnpm v12.4.2
PASS (42) FAIL (0)
"""
expected = "PASS (42) FAIL (0)"

[filters.rumdl]
description = "Compact rumdl check and fmt output while preserving diagnostics"
match_command = "^rumdl\\s+(check|fmt)\\b"
strip_ansi = true
strip_lines_matching = [
  "^\\s*$",
  "^Success: No issues found in ",
]
on_empty = "rumdl: ok"
max_lines = 40
truncate_lines_at = 140

[[tests.rumdl]]
name = "condenses clean rumdl output"
input = """

Success: No issues found in 24 files (12ms)
"""
expected = "rumdl: ok"

[[tests.rumdl]]
name = "preserves rumdl violations"
input = """
README.md:10:1: [MD022] Expected 1 blank line below heading [*]

Issues: Found 1 issues in 1 file (8ms)
"""
expected = """README.md:10:1: [MD022] Expected 1 blank line below heading [*]
Issues: Found 1 issues in 1 file (8ms)"""
```

---

## 4. Target Architecture Rules (for `AGENTS.md`)

- **Svelte 5 Runes Mode & Performance**:
  - Use `$state`, `$derived`, `$props`, `$bindable`, `{#snippet}`, `{@render}`, and DOM event attributes
    (`onclick={...}`). Do NOT use legacy `export let`, `$:`, `<slot />`, or `on:click`.
  - Use `$state.raw(...)` for large read-mostly collections/datasets (tables, catalogs, GeoJSON) to avoid deep reactive
    proxy overhead.
  - Never replace `$derived` with `$effect` synchronization.
- **Strict TypeScript & Boundary Validation**:
  - Enable `strict`, `noUncheckedIndexedAccess`, and `verbatimModuleSyntax`; disallow `any` in production code.
  - Validate untrusted external boundaries (URL search params, `localStorage`, JSON payloads, API responses) with a
    runtime schema (`valibot` or `zod`) rather than unsafe `as Type` assertions.
- **Pragmatic Component & Feature Layout**:
  - `src/lib/ui/` (`atoms/`, `molecules/`, `organisms/`): shared reusable UI primitives.
  - `src/lib/features/<feature>/`: domain/feature-colocated components, states (`*State.svelte.ts` via
    `setContext`/`getContext`), and helpers (avoid rigid atomic splits inside features).
  - `src/routes/`: thin page/layout orchestrators delegating logic to `$lib`.
  - **No Barrel Files**: Avoid `index.ts` re-export barrels that degrade Vite tree-shaking and HMR; import concrete
    modules directly.
- **Static Rendering (`@sveltejs/adapter-static`) & Bundle Efficiency**:
  - Set `export const prerender = true;` in `src/routes/+layout.ts`.
  - Prefix internal static asset paths and manual links with `base` from `$app/paths` when deployed to a subpath (e.g.,
    GitHub Pages).
  - Configure `fallback: '404.html'` in `svelte.config.js` when SPA fallback is needed, and prefer
    `@sveltejs/enhanced-img` for static image optimization.
- **Testing**: Unit/component tests with Vitest + `@testing-library/svelte` for non-trivial logic; Playwright E2E in
  `playwright/` when configured.

---

## 5. GitHub Workflows (`.github/workflows/`)

- **`pull_request.yml`**:
  - Top-level `permissions: contents: read`,
    `concurrency: { group: pr-${{ github.head_ref }}, cancel-in-progress: true }`, `timeout-minutes: 20`.
  - Setup via `actions/checkout` -> `jdx/mise-action` -> `pnpm install --frozen-lockfile` -> `mise run verify` (+
    Playwright E2E if configured).
- **`main.yml`** (if GitHub Pages deployment):
  - `permissions: { contents: read, pages: write, id-token: write }`,
    `concurrency: { group: pages, cancel-in-progress: true }`, `timeout-minutes: 20`.
  - Setup via `jdx/mise-action` -> `pnpm install --frozen-lockfile` -> `mise run build` -> copy `build/index.html` to
    `build/404.html` if needed -> `actions/upload-pages-artifact` + `actions/deploy-pages`.
- **`release.yml`** (optional): `concurrency: { group: release, cancel-in-progress: false }`, `semantic-release` on
  `main`.
