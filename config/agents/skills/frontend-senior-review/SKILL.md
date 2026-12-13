---
name: frontend-senior-review
description: Use when reviewing Svelte 5, SvelteKit 2, Tailwind CSS v4, TypeScript, or Tauri v2 frontend PRs or diffs to catch critical anti-slop/correctness/a11y blockers (Pass 1) and surface the highest-priority un-adopted pattern from frontend-best-practices (Pass 2), then record adopted patterns in AGENTS.md.
---

# Frontend Senior Pattern Review Skill

Perform a structured two-pass senior frontend review on Pull Request or working-tree changes across **TypeScript,
Modern JavaScript, Svelte 5 / SvelteKit 2, Tailwind CSS v4, Accessibility, and Tauri v2 IPC**:

- **Pass 1 — Anti-Slop, Correctness, Security & A11y Blockers**: Always flag high-risk production bugs, security/XSS
  issues, accessibility regressions, or AI-generated anti-patterns introduced in the diff, even if other files in the
  repository already follow better practices.
- **Pass 2 — Highest-Priority Un-Adopted Pattern**: Surface the **first (highest-priority) idiom or design pattern**
  from [`frontend-best-practices`](../frontend-best-practices/SKILL.md) that directly improves the modified code and is
  **not yet adopted in the target codebase**, then synchronize `AGENTS.md` once implemented.

---

## Core Guardrails & SDLC Rules

1. **Proposal & Rationale Confirmation Gate (MANDATORY)**:
   - **NEVER** modify code, edit `AGENTS.md`, stage changes, or create commits without explicit user confirmation.
   - Present the Pass 1 blocker assessment (if any) and Pass 2 pattern proposal with an explicit **Rationale** and
     **Proposed Action**, then **STOP AND WAIT** for human approval.
2. **Mandatory `AGENTS.md` Sync on Pattern Adoption**:
   - Whenever the user approves and a Pass 2 pattern is implemented in the target repository, **always update
     `AGENTS.md`** in that repository root to record the newly adopted pattern as an established convention.
3. **Commit Approval & Raw Verification Rule (SDLC Stage 4 — MANDATORY)**:
   - **NEVER** commit directly or automatically after applying fixes or updating `AGENTS.md`.
   - Execute verification using **raw `mise run verify` without `rtk`** (or raw `pnpm oxfmt --check`,
     `pnpm oxlint --deny-warnings`, `pnpm svelte-check --tsconfig ./tsconfig.json --fail-on-warnings`, and
     `pnpm vitest run` if `mise.toml` is absent) so compiler, type, lint, and a11y warnings are never masked.
   - If the local `@sveltejs/mcp` server is available and `.svelte` / `.svelte.ts` files were modified, run
     `svelte-autofixer` on touched Svelte files before finalizing.
   - Present `rtk git status` + changed files, propose a multi-line Conventional Commit message
     (`refactor(<scope>): ...` or `fix(<scope>): ...`), and wait for explicit user approval before running `git commit`.
4. **YAGNI Floor on Pass 2**:
   - Report **at most one** un-adopted pattern in Pass 2—the first catalog entry relevant to the diff and absent from
     both `AGENTS.md` and existing frontend files.
   - Never force a pattern onto trivial code where plain TypeScript/Svelte is clearer; every recommendation must
     eliminate a concrete type hazard, reactivity bug, race condition, memory leak, a11y defect, or architectural flaw.
5. **Command Routing**:
   - Route inspection commands (`rtk gh pr diff`, `rtk git diff`, `rtk git status`, `rtk rg`) through `rtk`.
   - Run **verification commands (`mise run verify`, `oxlint`, `oxfmt --check`, `svelte-check`, `vitest`) raw without
     `rtk`**.

---

## Review & Adoption Workflow

Execute these six steps in strict sequence:

### 0. Stack, Config & Context Gate (MANDATORY)

Before judging any diff hunk:

1. **Inspect project manifests and configs**:
   - `package.json`: Record exact `svelte`, `@sveltejs/kit`, `typescript`, `tailwindcss`, `oxlint` (`oxlint-tsgolint`?),
     `oxfmt`, schema library (`valibot` vs `zod`), UI primitives (`bits-ui` / `shadcn-svelte`), and `@tauri-apps/api`.
   - `tsconfig.json`: Record `strict`, `noUncheckedIndexedAccess`, `verbatimModuleSyntax`, `erasableSyntaxOnly`, and
     `exactOptionalPropertyTypes`.
   - `svelte.config.*` & `src/routes/+layout.ts`: Detect `adapter-static`, `prerender = true`, or `ssr = false`
     (Tauri/SPA) vs SSR SvelteKit. **Never** suggest SSR request-isolation rules in a `ssr = false` Tauri/SPA app, and
     **never** suggest `zod` when `valibot` is installed (or vice versa).
   - `.oxlintrc.json`, `.oxfmtrc.json`, and CSS entrypoint (`src/app.css`): Confirm Tailwind v4
     (`@import "tailwindcss"`) vs legacy v3, `sortTailwindcss`, and lint strictness.
2. **Read `AGENTS.md`** in the target repository root to extract adopted frontend conventions, module layout overrides,
   and architectural boundaries.
3. **Read full enclosing items**: Always inspect the full enclosing `.svelte` component, `.svelte.ts` class, or `.ts`
   module around modified lines—never diagnose solely from an isolated diff hunk.

### 1. Inspect Modified Frontend Code (PR or Diff)

- If a PR number or URL is provided:

  ```bash
  rtk gh pr diff <pr-number-or-url>
  ```

- If reviewing the current branch PR or local working tree:

  ```bash
  rtk gh pr diff          # or: rtk git diff / rtk git diff main...HEAD -- '*.ts' '*.svelte' '*.css'
  ```

- Focus on added or modified hunks in `*.ts`, `*.svelte.ts`, `*.svelte`, `*.css`, `tsconfig.json`, `svelte.config.*`,
  and `package.json`. If no frontend files changed, stop and report that no frontend changes are present.

### 2. Pass 1 — Scan Diff for Anti-Slop, Correctness, Security & A11y Blockers

Inspect modified/added frontend code against these critical failure classes (grounded in
[`references/anti-patterns.md`](../frontend-best-practices/references/anti-patterns.md)). Report **every** blocker
introduced by the diff regardless of whether other files in the repository already avoid it:

1. **TypeScript Boundary Violations**: Production `any`, unsafe `as Type` assertions on external `fetch`/IPC/storage
   payloads without schema validation, or non-null `!` assertions hiding `undefined`.
2. **Async, Race & Leak Hazards**: Unbounded `fetch()` without `AbortSignal.timeout`, stale-response search/filter
   races, floating promises, empty `catch {}` blocks, mutating `.sort()`/`.splice()` on shared or reactive arrays, or
   leaked listeners/observers/timers/`URL.createObjectURL`/Tauri `unlisten` handles.
3. **Svelte 5 Reactivity Bugs**: `$effect()` computing or mirroring derived state (or creating infinite loops), passing
   live `$state` proxies to `invoke()`/`structuredClone()`/`postMessage()` without `$state.snapshot()`, legacy Svelte 4
   syntax (`export let`, `$:`, `<slot />`, `on:click`, `<svelte:component>`), unkeyed `{#each}` on mutable/stateful
   rows, or SSR global mutable `$state` leaks (when `ssr !== false`).
4. **Tailwind v4 & Cascade Regressions**: Reintroducing `@tailwind` directives or `tailwind.config.js`, unlayered CSS
   resets overriding `@layer utilities`, or dynamic partial utility interpolation (`` `bg-${color}-500` ``).
5. **Accessibility & Security Blockers**: Clickable `<div>`/`<span>` without keyboard/role semantics, missing
   `focus-visible` indicator (e.g., bare `outline-none`), unjustified `svelte-ignore a11y_*`, raw `{@html}` on
   untrusted data, secrets written to `localStorage`, direct `@tauri-apps/api` imports inside `.svelte` components or
   routes, or new `index.ts` barrel files.

### 3. Pass 2 — Walk the Ordered Pattern Catalog (`#1` -> `#30`)

Traverse the catalog below in strict numerical priority order (`#1` first, `#30` last):

1. **Check Relevance to Modified Code**: Does an added or modified item in the diff match the pattern's **Diff Signal**
   with a genuine clarity, safety, performance, or accessibility gain? If **No**, advance immediately without codebase
   searches.
2. **Verify Absence in `AGENTS.md` and Codebase**: When relevant:
   - Check whether `AGENTS.md` already lists the pattern as adopted or explicitly excluded.
   - Run the catalog's **Codebase Check** (`rtk rg`) across existing `src/` files (excluding newly added diff lines).
   - If already documented in `AGENTS.md` **or** implemented in existing files, record it as adopted and continue.
3. **Select First Un-Adopted Match & Stop**: Stop at the **first** un-adopted match and consult the linked reference in
   `../frontend-best-practices/` to ground edge cases and trade-offs.

### 4. Present Proposal, Rationale & Await User Confirmation (MANDATORY)

Present Pass 1 blockers (if any) and Pass 2 pattern proposal using the **Required Output Format** below, and prompt the
user for explicit confirmation.

**STOP AND WAIT**: Do NOT modify code, edit `AGENTS.md`, or create commits until the user confirms.

### 5. Implement Approved Changes, Sync `AGENTS.md` & Verify (After Confirmation)

Once the user approves:

1. **Refactor Target Code**: Fix confirmed Pass 1 blockers and/or apply the approved Pass 2 pattern, preserving caller
   contracts and adding targeted Vitest / Playwright tests where non-trivial logic or invariants changed.
2. **Update `AGENTS.md` (Mandatory for Pass 2)**:
   - Open `AGENTS.md` in the target repository root (create if missing).
   - Append a concise, deduplicated entry under the existing frontend conventions section (or add
     `## Adopted Frontend Patterns`): `- **<Pattern Name>** (<Ref>): <1-line usage rule in this codebase>.`
3. **Run Local Quality Verification (Stage 4 — Raw Without `rtk`)**:
   - Run `mise run verify` (without `rtk`), or raw `pnpm oxfmt --check`, `pnpm oxlint --deny-warnings`,
     `pnpm svelte-check --tsconfig ./tsconfig.json --fail-on-warnings`, and `pnpm vitest run` if `mise.toml` is absent.
   - Run local `@sveltejs/mcp` `svelte-autofixer` on touched `.svelte` / `.svelte.ts` files when configured.
4. **Propose Conventional Commit & Await Human Approval (Stage 4 Commit Gate)**:
   - Run `rtk git status`, list changed files, propose a ready-to-run `git commit -F - <<'EOF'` Conventional Commit
     message (with semver impact and without AI `Co-authored-by` trailers), and **wait for explicit user approval**.

---

## Ordered Pattern Catalog (Priority `#1` -> `#30`)

### Tier 1: TypeScript Strictness & Modern JavaScript Safety

1. **Strict Compiler Baseline (`noUncheckedIndexedAccess` / `verbatimModuleSyntax` / `erasableSyntaxOnly`)**
   (Rule 1 / [`typescript-patterns.md`](../frontend-best-practices/references/typescript-patterns.md))
   - **Diff Signal**: Diff touches `tsconfig.json`, adds TS `enum`/`namespace`, or omits `import type` while strict
     flags are missing.
   - **Codebase Check**: Check `AGENTS.md` and `tsconfig.json`;
     `rtk rg 'noUncheckedIndexedAccess|erasableSyntaxOnly|verbatimModuleSyntax' tsconfig.json`
2. **Boundary Validation with `valibot` (or Installed `zod` v4)**
   (Rule 1 / [`typescript-patterns.md`](../frontend-best-practices/references/typescript-patterns.md))
   - **Diff Signal**: `fetch` JSON, Tauri `invoke`, `localStorage`, or URL params are consumed via `as Type` or manual
     property checks instead of schema parsing + inferred types.
   - **Codebase Check**: Check `AGENTS.md` and `package.json`;
     `rtk rg "from ['\"](valibot|zod)['\"]" -g '*.ts' -g '*.svelte'`
3. **Discriminated Unions + Exhaustive `assertNever`**
   (Rule 2 / [`typescript-patterns.md`](../frontend-best-practices/references/typescript-patterns.md))
   - **Diff Signal**: State models combine boolean flags + optional payloads (`isLoading`, `data?`, `error?`) or switch
     statements lack an exhaustive `never` branch.
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'assertNever|:\s*never\)' -g '*.ts' -g '*.svelte'`
4. **`as const` Objects over TypeScript `enum`**
   (Rule 2 / [`typescript-patterns.md`](../frontend-best-practices/references/typescript-patterns.md))
   - **Diff Signal**: Diff declares `enum Foo { ... }` instead of an `as const` literal map with derived union type.
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'as const;\s*$|typeof \w+\)\[keyof typeof' -g '*.ts' -g '*.svelte'`
5. **`satisfies` for Validated Literal Configs**
   (Rule 2 / [`typescript-patterns.md`](../frontend-best-practices/references/typescript-patterns.md))
   - **Diff Signal**: Lookup tables or route/variant maps use wide `: Record<string, ...>` annotations that erase exact
     literal keys.
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg '\bsatisfies\b' -g '*.ts' -g '*.svelte'`
6. **Branded / Nominal Domain Types**
   (Rule 2 / [`typescript-patterns.md`](../frontend-best-practices/references/typescript-patterns.md))
   - **Diff Signal**: Functions accept adjacent bare primitives (`patientId: string, invoiceId: string` or
     `cents: number`) that callers can transpose silently.
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'unique symbol|__brand|type Brand<' -g '*.ts'`
7. **Typed `Result<T, E>` & Error Chains (`{ cause }`)**
   (Rule 3 / [`typescript-patterns.md`](../frontend-best-practices/references/typescript-patterns.md))
   - **Diff Signal**: Expected failures throw untyped strings/raw errors, or `catch` rethrows a new `Error` without
     forwarding `{ cause }`.
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'type Result<|\{\s*cause\b' -g '*.ts' -g '*.svelte'`
8. **Non-Mutating ES2023+ Array Transforms (`toSorted` / `toReversed` / `toSpliced` / `with`)**
   (Rule 4 / [`javascript-and-async.md`](../frontend-best-practices/references/javascript-and-async.md))
   - **Diff Signal**: Code copies `[...arr].sort(...)` or mutates arrays via `.sort()`/`.reverse()`/`.splice()`.
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg '\.(toSorted|toReversed|toSpliced)\(' -g '*.ts' -g '*.svelte'`
9. **Bounded `fetch()` & Cancellation (`AbortSignal.timeout` / `AbortSignal.any`)**
   (Rule 5 / [`javascript-and-async.md`](../frontend-best-practices/references/javascript-and-async.md))
   - **Diff Signal**: `fetch(...)` lacks timeout/cancellation signals or rapid search/filter inputs can race out of
     order.
   - **Codebase Check**: Check `AGENTS.md`;
     `rtk rg 'AbortSignal\.(timeout|any)|new AbortController' -g '*.ts' -g '*.svelte'`
10. **Concurrent Async (`Promise.all` / `Promise.allSettled`) & `Map`/`Set` O(1) Lookups**
    (Rules 4–5 / [`javascript-and-async.md`](../frontend-best-practices/references/javascript-and-async.md))
    - **Diff Signal**: Independent `await` calls run sequentially in loops, or nested `.find()` scans cause O(n²) joins.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'Promise\.(all|allSettled)|new Map\(' -g '*.ts' -g '*.svelte'`
11. **`{ signal }` Event Listener Teardown**
    (Rule 5 / [`javascript-and-async.md`](../frontend-best-practices/references/javascript-and-async.md))
    - **Diff Signal**: Manual paired `addEventListener`/`removeEventListener` boilerplate repeats across listeners
      instead of a shared `AbortController` `{ signal }`.
    - **Codebase Check**: Check `AGENTS.md`;
      `rtk rg -U 'addEventListener\([\s\S]{0,120}signal:' -g '*.ts' -g '*.svelte'`
12. **Options Objects & Pure Function Decomposition**
    (Rule 6 / [`javascript-and-async.md`](../frontend-best-practices/references/javascript-and-async.md))
    - **Diff Signal**: Functions take 3+ positional arguments, boolean mode flags, or mix pure calculations with
      DOM/I/O.
    - **Codebase Check**: Check `AGENTS.md`; inspect helper signatures in `src/lib/`.

### Tier 2: Svelte 5 Reactivity & Composition

13. **`$state.raw` for Large Read-Mostly Collections**
    (Rule 7 / [`svelte-reactivity.md`](../frontend-best-practices/references/svelte-reactivity.md))
    - **Diff Signal**: Table rows, catalogs, GeoJSON, or API result arrays use deep `$state<T[]>([])` when replaced as
      whole arrays.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '\$state\.raw\b' -g '*.svelte' -g '*.svelte.ts'`
14. **`$state.snapshot()` at Serialization / IPC Boundaries**
    (Rule 7 / [`svelte-reactivity.md`](../frontend-best-practices/references/svelte-reactivity.md))
    - **Diff Signal**: Reactive `$state` values are copied with `JSON.parse(JSON.stringify(...))` or passed raw to
      `invoke`/`structuredClone`/`postMessage`.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '\$state\.snapshot\(' -g '*.svelte' -g '*.svelte.ts'`
15. **`$derived` / `$derived.by` over `$effect` Synchronization**
    (Rule 8 / [`svelte-reactivity.md`](../frontend-best-practices/references/svelte-reactivity.md))
    - **Diff Signal**: `$effect` assigns local reactive variables from props/state instead of pure `$derived`.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '\$derived(\.by)?\(' -g '*.svelte' -g '*.svelte.ts'`
16. **Typed `{#snippet}` / `{@render}` Composition**
    (Rule 8 / [`svelte-reactivity.md`](../frontend-best-practices/references/svelte-reactivity.md))
    - **Diff Signal**: Components duplicate sub-markup or pass rigid config props where a typed `Snippet` prop is
      cleaner.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '\{#snippet\b|\{@render\b|Snippet<' -g '*.svelte'`
17. **Attachments (`{@attach}`, Svelte 5.29+) over `use:action`**
    (Rule 8 / [`svelte-reactivity.md`](../frontend-best-practices/references/svelte-reactivity.md))
    - **Diff Signal**: New imperative DOM integrations write `use:action` boilerplate when Svelte `>= 5.29` is
      installed.
    - **Codebase Check**: Check `AGENTS.md` and `package.json` (`svelte` version);
      `rtk rg '\{@attach\b|svelte/attachments' -g '*.svelte' -g '*.ts'`
18. **`<svelte:boundary>` Subtree Error Isolation**
    (Rule 8 / [`svelte-reactivity.md`](../frontend-best-practices/references/svelte-reactivity.md))
    - **Diff Signal**: Fragile feature panels or async subtrees lack local fallback isolation and crash the whole route.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '<svelte:boundary\b' -g '*.svelte'`
19. **Context-Scoped `.svelte.ts` State Classes (`setContext`/`getContext`)**
    (Rule 9 / [`svelte-reactivity.md`](../frontend-best-practices/references/svelte-reactivity.md))
    - **Diff Signal**: Deep prop drilling across 3+ component levels or module-scope mutable `$state` in shared feature
      UI.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'setContext\(|getContext\(' -g '*.ts' -g '*.svelte'`
20. **`$app/state` & Reactive Collections (`SvelteMap`/`SvelteSet`)**
    (Rule 8 / [`svelte-reactivity.md`](../frontend-best-practices/references/svelte-reactivity.md))
    - **Diff Signal**: Code imports legacy `$app/stores` or reassigns whole `new Set(set)` copies on every selection
      toggle.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '\$app/state|svelte/reactivity' -g '*.svelte' -g '*.ts'`

### Tier 3: Tailwind CSS v4, Accessibility & Component Architecture

21. **Tailwind v4 Semantic CSS Tokens (`@theme inline` + `@layer base`)**
    (Rule 10 / [`tailwind-and-a11y.md`](../frontend-best-practices/references/tailwind-and-a11y.md))
    - **Diff Signal**: Components repeat paired `bg-white dark:bg-slate-900 text-slate-900 dark:text-slate-100` classes
      or arbitrary hex values instead of semantic `@theme inline` tokens.
    - **Codebase Check**: Check `AGENTS.md` and CSS entrypoint; `rtk rg '@theme\s+inline|@layer\s+base' -g '*.css'`
22. **Container Queries (`@container`) & Modern Layout Primitives**
    (Rule 10 / [`tailwind-and-a11y.md`](../frontend-best-practices/references/tailwind-and-a11y.md))
    - **Diff Signal**: Reusable cards/sidebars rely on viewport `md:`/`lg:` breakpoints that break inside narrow panels.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '@container\b|@(sm|md|lg):' -g '*.svelte'`
23. **Svelte 5 Native `class={[...]}` & `tailwind-merge` (`cn`) for Prop Overrides**
    (Rule 11 / [`tailwind-and-a11y.md`](../frontend-best-practices/references/tailwind-and-a11y.md))
    - **Diff Signal**: Components concatenate conditional class strings with template literals, import `clsx` for local
      toggles, or accept a `class` prop without `twMerge` conflict resolution.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'class=\{\[|twMerge\(' -g '*.svelte' -g '*.ts'`
24. **WCAG 2.2 Focus, Keyboard, `sr-only` & `motion-reduce` Discipline (or `bits-ui`)**
    (Rule 11 / [`tailwind-and-a11y.md`](../frontend-best-practices/references/tailwind-and-a11y.md))
    - **Diff Signal**: Custom modal/menu/tabs reimplement ARIA keyboard contracts by hand, or animations omit
      `motion-reduce:`.
    - **Codebase Check**: Check `AGENTS.md` and `package.json`;
      `rtk rg 'motion-reduce:|focus-visible:|from .bits-ui.' -g '*.svelte' -g '*.ts'`
25. **Pragmatic Feature Colocation & Pure `.ts` Logic Extraction**
    (Rule 12 / [`component-architecture.md`](../frontend-best-practices/references/component-architecture.md))
    - **Diff Signal**: A `.svelte` file grows past ~300–400 LOC with embedded data transformations/fetch logic, or
      routes hold feature business logic directly.
    - **Codebase Check**: Check `AGENTS.md`; inspect `src/lib/features/` and `src/lib/ui/` structure.
26. **Strict No-Barrel Direct Imports**
    (Rule 12 / [`component-architecture.md`](../frontend-best-practices/references/component-architecture.md))
    - **Diff Signal**: Imports pull from folder barrels (`$lib/ui` or `index.ts`) instead of concrete files.
    - **Codebase Check**: Check `AGENTS.md`; inspect `src/lib/**/index.ts`.

### Tier 4: Tooling, Testing & Tauri / Static Boundaries

27. **Oxc Type-Aware Linting (`oxlint --type-aware`) & `sortTailwindcss`**
    (Rule 14 / [`lints-and-tooling.md`](../frontend-best-practices/references/lints-and-tooling.md))
    - **Diff Signal**: Diff touches `.oxlintrc.json`/`.oxfmtrc.json`/`package.json` or introduces async promise bugs
      while `oxlint-tsgolint` or `sortTailwindcss` is missing.
    - **Codebase Check**: Check `AGENTS.md`, `package.json`, `.oxlintrc.json`, `.oxfmtrc.json`;
      `rtk rg 'oxlint-tsgolint|sortTailwindcss|--type-aware' package.json .oxlintrc.json .oxfmtrc.json`
28. **Isolated Tauri IPC Client Adapters & Structured `AppError` Parsing**
    (Rule 13 / [`tauri-ipc-and-static.md`](../frontend-best-practices/references/tauri-ipc-and-static.md))
    - **Diff Signal**: Diff adds `invoke`/`listen` calls without a typed `src/lib/clients/` adapter, generated
      `tauri-specta` bindings, or structured `IpcError` mapping.
    - **Codebase Check**: Check `AGENTS.md` and `src/lib/clients/`; `rtk rg '@tauri-apps/api' src/`
29. **Subpath-Safe Static Assets (`$app/paths` `base` & `@sveltejs/enhanced-img`)**
    (Rule 13 / [`tauri-ipc-and-static.md`](../frontend-best-practices/references/tauri-ipc-and-static.md))
    - **Diff Signal**: Prerendered static site hardcodes root-absolute `/images/...` or `/about` paths without `base`.
    - **Codebase Check**: Check `AGENTS.md` and `svelte.config.*`;
      `rtk rg '\$app/paths|enhanced:img' -g '*.svelte' -g '*.ts'`
30. **Accessible Query & Deterministic Async Testing (Vitest / Playwright)**
    (Rule 14 / [`lints-and-tooling.md`](../frontend-best-practices/references/lints-and-tooling.md))
    - **Diff Signal**: Tests query brittle CSS classes/test-ids or rely on `setTimeout` sleeps instead of `getByRole` /
      `vi.useFakeTimers()`.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'getByRole|useFakeTimers' -g '*.test.ts' -g '*.spec.ts'`

---

## Required Output Format

### Case A: Blockers and/or Un-Adopted Pattern Found

````markdown
## Frontend Senior Pattern Review

- **Stack Context**: `svelte = "<ver>"`, `tailwindcss = "<ver>"`, `mode = "<tauri-spa|static-prerender|ssr>"`,
  `schema = "<valibot|zod|none>"`, `lint = "<oxlint|type-aware|...>"`

### Pass 1: Anti-Slop, Correctness, Security & A11y Blockers
- <`None detected in modified frontend hunks.` OR concise bullet list of `<file>:<line>` — `<blocker class>`: `<concrete fix>`>

### Pass 2: Pattern Adoption Proposal
- **Recommended Pattern**: `<Pattern Name>` (Catalog `#<Rank>` — `<Ref>`) *(or `None — all applicable patterns already adopted / YAGNI`)*
- **Target Location**: `<file_path>:<line_number>`
- **Codebase Adoption Check**:
  - `AGENTS.md`: <Not listed / Checked summary>
  - Existing `src/` search: `<rtk rg query summary>` -> 0 prior occurrences in codebase
  - Skipped higher-priority candidates: <None, or `#Rank Name (already in codebase / AGENTS.md)`>
- **Rationale**:
  - **Problem in Diff**: <Concrete type hazard, reactivity bug, race condition, memory leak, a11y issue, or coupling flaw.>
  - **Why This Pattern**: <Why this idiom fits, passes YAGNI, and what trade-off applies.>
- **Proposed Action**:
  1. **Code Refactoring** (`<file_path>:<line_number>`):
     **Current**:
     ```typescript
     // <concise excerpt from diff>
     ```
     **Proposed (`<Pattern Name>`)**:
     ```typescript
     // <idiomatic refactored implementation>
     ```
  2. **`AGENTS.md` Update** (`## Adopted Frontend Patterns` or existing frontend conventions section):
     ```markdown
     - **<Pattern Name>** (<Ref>): <1-line usage rule in this codebase>.
     ```

### User Confirmation Gate
> *"Please review the Pass 1 blockers and Pass 2 pattern proposal above. Confirm which changes you approve implementing (and syncing into `AGENTS.md`), or specify any adjustments."*
````

### Case B: Clean Diff (No Blockers & No Missing Pattern)

````markdown
## Frontend Senior Pattern Review

- **Stack Context**: `svelte = "<ver>"`, `tailwindcss = "<ver>"`, `mode = "<tauri-spa|static-prerender|ssr>"`,
  `schema = "<valibot|zod|none>"`, `lint = "<oxlint|type-aware|...>"`
- **Pass 1 (Anti-Slop / Security / A11y Blockers)**: None detected
- **Pass 2 (Pattern Adoption)**: No un-adopted pattern recommended
- **Rationale**: <Technical justification listing matched established patterns in `AGENTS.md`/codebase or explaining why remaining catalog patterns violate YAGNI.>
````
