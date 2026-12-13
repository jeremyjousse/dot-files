# Frontend Lints, Formatting, Testing & Tooling Baseline

Companion reference for [`frontend-best-practices`](../SKILL.md), providing copy-pasteable TypeScript, Oxc,
`svelte-check`, Vitest/Playwright, `mise.toml`, and local `@sveltejs/mcp` baselines aligned with `repo-bootstrap`.

---

## 1. Strict `tsconfig.json` Baseline

Merge with SvelteKit's generated `./.svelte-kit/tsconfig.json`:

```json
{
  "extends": "./.svelte-kit/tsconfig.json",
  "compilerOptions": {
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "verbatimModuleSyntax": true,
    "erasableSyntaxOnly": true,
    "noImplicitOverride": true,
    "noFallthroughCasesInSwitch": true
  }
}
```

---

## 2. Oxc Linting & Formatting (`.oxlintrc.json` & `.oxfmtrc.json`)

Standardize on `oxlint --deny-warnings` and `oxfmt` (no ESLint/Prettier duplication):

### `.oxlintrc.json`

```json
{
  "$schema": "./node_modules/oxlint/configuration_schema.json",
  "plugins": ["typescript", "unicorn", "oxc"],
  "categories": {
    "correctness": "error"
  },
  "rules": {
    "typescript/no-explicit-any": "error",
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

*(For `tauri-svelte` repos, add `"**/src-tauri/**"`, `"**/target/**"`, `"**/crates/**"` to `ignorePatterns`. Always keep
`typescript/no-explicit-any` enabled on all production `.svelte` and `.svelte.ts` files.)*

### Optional Type-Aware Linting (`oxlint --type-aware`)

When `oxlint-tsgolint` is installed (`pnpm add -D oxlint-tsgolint`), run `oxlint --type-aware --deny-warnings` to catch
floating promises (`typescript/no-floating-promises`), misused promises (`typescript/no-misused-promises`), and
`typescript/await-thenable` at compile speed.

### `.oxfmtrc.json`

```json
{
  "useTabs": true,
  "singleQuote": true,
  "trailingComma": "none",
  "printWidth": 100,
  "sortPackageJson": false,
  "sortTailwindcss": {},
  "svelte": {},
  "ignorePatterns": ["**/*.md", ".DS_Store", "node_modules", "/build", "/.svelte-kit", "pnpm-lock.yaml"]
}
```

*(Delegate Markdown linting/formatting to `rumdl`, never `oxfmt`.)*

---

## 3. Svelte Semantic & A11y Gate (`svelte-check`)

`oxlint` inspects script blocks; **`svelte-check --fail-on-warnings`** is the non-negotiable compiler gate for Svelte
template types, runes correctness, unused CSS, and WCAG `a11y_*` diagnostics:

```json
{
  "scripts": {
    "sync": "svelte-kit sync",
    "check": "svelte-kit sync && svelte-check --tsconfig ./tsconfig.json --fail-on-warnings",
    "lint": "oxlint --deny-warnings",
    "format": "oxfmt",
    "format:check": "oxfmt --check",
    "test": "vitest run"
  }
}
```

---

## 4. Unified `mise.toml` Verification Contract

Run `sync` before `check`, `test`, and `build` so parallel tasks never race on `.svelte-kit/` generated types:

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
description = "Type-check and validate Svelte components"
alias = "typecheck"
depends = ["sync"]
run = "pnpm check"

[tasks.test]
description = "Run unit and component tests with vitest"
wait_for = ["sync"]
run = "pnpm test"

[tasks.build]
description = "Build production bundle"
depends = ["check"]
run = "pnpm build"

[tasks.verify]
description = "Run full quality verification suite"
depends = ["format:check", "lint", "check", "test", "build"]
```

- **Naming convention (`<task>:<variant>`)**: Always put the action first and the target/variant second (`lint:web`,
  `test:web`, `dev:desktop`, `format:web:check`—never `desktop:dev`).
- **Stage 4 Rule**: Always run **raw `mise run verify` without `rtk`** during verification so exit-0 warnings and
  diagnostic details are never hidden.

---

## 5. Testing Hygiene (Vitest + `@testing-library/svelte` + Playwright)

- **Unit-test pure `.ts` & `.svelte.ts` first**: Cover parsers, `valibot` schemas, state transitions, calculations, and
  error paths directly in Vitest without mounting DOM.
- **Query by accessibility semantics**: In `@testing-library/svelte` and Playwright, locate elements with `getByRole`,
  `getByLabelText`, or `getByText`—never brittle CSS classes or deep DOM selectors.
- **Deterministic async tests**: Use `vi.useFakeTimers()` and mocked `clients/` boundaries—never `setTimeout`/`sleep`
  waits. Every test must assert concrete behavior or invariants (zero assertion-less smoke tests).

---

## 6. Local `@sveltejs/mcp` Workflow

When OpenCode has the local `svelte` MCP (`npx -y @sveltejs/mcp`) configured:

1. Call `list-sections` + `get-documentation` only for unfamiliar Svelte 5 / SvelteKit 2 APIs (request targeted paths
   to preserve token budget).
2. Run `svelte-autofixer` on newly authored or heavily refactored `.svelte` and `.svelte.ts` files and resolve all
   actionable suggestions before finishing implementation.
