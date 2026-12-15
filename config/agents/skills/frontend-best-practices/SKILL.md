---
name: frontend-best-practices
description: "Must be loaded before creating, editing, or reviewing frontend files (*.svelte, *.ts, *.js, *.css, tauri.conf.json) to enforce strict TypeScript safety, ES2024/ES2025 async hygiene, Svelte 5 runes reactivity, Tailwind CSS v4, WCAG 2.2 accessibility, and Tauri v2 IPC architecture."
---

# Frontend Best Practices Skill

Idiomatic conventions, anti-slop guardrails, and design patterns for the unified frontend stack: **Svelte 5 + SvelteKit
2 (`@sveltejs/adapter-static`) + Tailwind CSS v4 + TypeScript (strict) + Modern JS (ES2024/ES2025) + `valibot` + Oxc
(`oxlint`/`oxfmt`) + optional `bits-ui` + Vitest/Playwright + Tauri v2 IPC**.

## Progressive Disclosure References

Load only the reference file relevant to the active task:

| Reference | When to Read |
| --- | --- |
| [`references/typescript-patterns.md`](./references/typescript-patterns.md) | Strict TS 5.8+ modeling, narrowing, branded types, `valibot` boundary parsing, and `Result`/error types. |
| [`references/javascript-and-async.md`](./references/javascript-and-async.md) | ES2024/ES2025 immutable transforms, `AbortSignal`, concurrency, resource cleanup, and pure function craft. |
| [`references/svelte-reactivity.md`](./references/svelte-reactivity.md) | Svelte 5 runes, `$state.raw`/`$state.snapshot`, `$derived` vs `$effect`, snippets, `{@attach}`, and SSR context. |
| [`references/tailwind-and-a11y.md`](./references/tailwind-and-a11y.md) | Tailwind v4 CSS-first tokens, `@layer base`, `class={[...]}` vs `tailwind-merge`, and WCAG 2.2 / WAI-ARIA APG. |
| [`references/component-architecture.md`](./references/component-architecture.md) | Feature colocation vs `$lib/ui`, component split thresholds, zero barrel files, and bundle hygiene. |
| [`references/tauri-ipc-and-static.md`](./references/tauri-ipc-and-static.md) | `adapter-static`, `ssr = false`, `$app/paths` `base`, Tauri v2 IPC isolation, CSP, and XSS prevention. |
| [`references/lints-and-tooling.md`](./references/lints-and-tooling.md) | `tsconfig.json`, `.oxlintrc.json` (`--type-aware`), `.oxfmtrc.json`, `svelte-check`, Vitest/Playwright, `mise.toml`, and `@sveltejs/mcp`. |
| [`references/anti-patterns.md`](./references/anti-patterns.md) | Bad/Good catalog of recurring production and AI-generated frontend pitfalls. |
| [`README.md`](./README.md) | Human learning path, verified canonical documentation links, and top reference skills. |

---

## 0. Stack & Version Gate

- **Inspect project config first**: Read `package.json`, `tsconfig.json`, `svelte.config.*`, `.oxlintrc.json`, and the
  main CSS entrypoint (`src/app.css`) before writing or refactoring code.
- **`AGENTS.md` Precedence & Reconciliation**: Follow explicit repository conventions in root `AGENTS.md` (e.g., Atomic
  UI component hierarchies, barrel-file conventions, or bespoke state patterns). When `AGENTS.md` diverges from this
  skill, honor `AGENTS.md` in edits and briefly flag the divergence during review or handoff.
- **Honor active runtime mode**: Check whether the app runs as **Tauri / SPA (`ssr = false`)**, **static prerendered
  SvelteKit (`prerender = true`)**, or **SSR SvelteKit**, and match the installed schema library (`valibot` default;
  `zod` v4 if already installed) and UI primitives (`bits-ui` / `shadcn-svelte`).
- **Use official Svelte MCP when available**: Prefer local `@sveltejs/mcp` (`list-sections`, `get-documentation`,
  `svelte-autofixer`) to verify Svelte 5 components and eliminate hallucinated APIs.

---

## 1. TypeScript Strictness & Type-Driven Design

Consult [`references/typescript-patterns.md`](./references/typescript-patterns.md) for full patterns and examples:

### Rule 1: Ban `any`, Unsafe `as` Casts & Non-Null `!`

- Enable `strict`, `noUncheckedIndexedAccess`, `verbatimModuleSyntax`, and `erasableSyntaxOnly` (TS 5.8+).
- Never use `any`, unsafe `as Type` assertions on external data, or `!` non-null assertions in production code.
- Accept untrusted input (`fetch` JSON, Tauri `invoke`, URL `searchParams`, `localStorage`, `FormData`, `postMessage`)
  as `unknown` and parse at the boundary with **`valibot`** (deriving TS types via `v.InferOutput<typeof Schema>`), or
  `zod` v4 when already present.
- Declare explicit return types on exported functions, services, and boundary adapters; use `import type` for types.

### Rule 2: Make Illegal States Unrepresentable

- Replace boolean-flag / optional-soup objects (`isLoading`, `data?`, `error?`) with **discriminated unions** and
  exhaustive `assertNever(value: never): never` checks.
- Replace TypeScript `enum` and `namespace` with `as const` objects plus derived union types (`erasableSyntaxOnly`).
- Use `satisfies` to validate object/config shapes while preserving exact literal inference; use **branded types** for
  domain IDs and units (`PatientId`, `Cents`) so bare primitives cannot be transposed.
- Default to `readonly` properties and `readonly T[]` / `ReadonlyMap` parameters; use `<const T>` and `NoInfer<T>` when
  generic APIs must preserve literal narrowing without over-engineered type gymnastics.

### Rule 3: Structured Errors & `Result<T, E>`

- Return a typed `Result<T, E>` discriminated union (`{ ok: true; value: T } | { ok: false; error: E }`) for expected
  business/validation/IPC failures where callers branch on outcomes.
- Use typed `Error` subclasses forwarding `(message, { cause })` for unexpected faults; always narrow
  `catch (error: unknown)`, never swallow errors in empty `catch {}`, and never `throw "string"`.

---

## 2. Modern JavaScript (ES2024/ES2025) & Async Discipline

Consult [`references/javascript-and-async.md`](./references/javascript-and-async.md) for concurrency and cleanup
details:

### Rule 4: Immutable Transforms & Native Platform APIs

- Prefer non-mutating collection methods (`toSorted`, `toReversed`, `toSpliced`, `with`) over mutating `.sort()`,
  `.reverse()`, or `.splice()`.
- Leverage native platform APIs over ad-hoc helpers: `structuredClone()`, `URL` / `URLSearchParams`,
  `Intl.DateTimeFormat` / `Intl.NumberFormat`, `crypto.randomUUID()`, and `Map`/`Set` for dynamic keys and O(1) lookups
  (preventing prototype pollution and nested `.find()` O(n²) scans). Note browser floor for `Object.groupBy` (Safari
  17.4+ / Chrome 117+ / Firefox 119+).

### Rule 5: Cancellable Async, Concurrency & Zero Leaks

- Pass `{ signal: AbortSignal.timeout(ms) }` (or `AbortSignal.any([controller.signal, AbortSignal.timeout(ms)])`) to
  every `fetch()` and cancel stale in-flight requests on input or route changes to prevent out-of-order overwrites.
- Run independent async operations concurrently with `Promise.all` / `Promise.allSettled` (never accidental sequential
  `for ... of { await fetch(...) }` waterfalls); bound concurrency on bulk batches; eliminate floating promises
  (`oxlint --type-aware`).
- Deterministically clean up every listener (`addEventListener(..., { signal })`), `ResizeObserver` /
  `IntersectionObserver` / `MutationObserver`, timer, `URL.createObjectURL` (`revokeObjectURL`), WebSocket, and Tauri
  `listen()` unlisten handle.

### Rule 6: Pure Functions & Clean Composition

- Keep functions small, pure, and decoupled from DOM/I/O; consolidate `> 2` parameters into a typed options object,
  split boolean-flag arguments into dedicated functions, and prefer early-return guard clauses over deep nesting.
- Prefer plain functions and closures over ceremonial OOP classes (reserve classes for stateful lifecycles or
  `.svelte.ts` reactive state containers).

---

## 3. Svelte 5 Runes, Composition & State Safety

Consult [`references/svelte-reactivity.md`](./references/svelte-reactivity.md) for proxy semantics and SSR rules:

### Rule 7: Runes-Only Reactivity & Proxy Hygiene

- Author exclusively in Svelte 5 runes: `$state`, `$derived`/`$derived.by`, `$props`, `$bindable`, `{#snippet}`,
  `{@render}`, and DOM event attributes (`onclick={...}`). Never emit legacy `export let`, `$:`, `<slot />`, `on:click`,
  or `<svelte:component>`.
- Use **`$state.raw(...)`** for large read-mostly arrays/tables/GeoJSON/API datasets to avoid deep proxy overhead.
- Unwrap reactive state with **`$state.snapshot(value)`** before passing objects to Tauri `invoke`, `structuredClone`,
  `postMessage`, or non-Svelte libraries.

### Rule 8: Disciplined `$effect`, Snippets, `{@attach}` & Boundaries

- **Never use `$effect()` to compute or mirror derived state**—always use `$derived` / `$derived.by`. Reserve `$effect`
  for external side effects, always return cleanup callbacks, use `$effect.pre` for pre-DOM measurements, and use
  `untrack()` to prevent unintended dependency cycles.
- Prefer Svelte 5.29+ **`{@attach}`** attachments over legacy `use:action` for reusable DOM integrations; isolate
  fragile subtrees with **`<svelte:boundary>`**; always key `{#each items as item (item.id)}`.
- Use Svelte reactive collections (`SvelteMap`, `SvelteSet`, `SvelteURLSearchParams`) where fine-grained collection
  reactivity is needed, and read navigation state from **`$app/state`** (never deprecated `$app/stores`).

### Rule 9: Scoped State & SSR Isolation

- In SSR apps, never store per-request/session state in module-level mutable `$state` (leaks across concurrent users).
  Scope shared tree state inside `.svelte.ts` classes/factories provided via type-safe `setContext`/`getContext`
  helpers.

---

## 4. Tailwind CSS v4 & WCAG 2.2 Accessibility

Consult [`references/tailwind-and-a11y.md`](./references/tailwind-and-a11y.md) for tokens, cascade, and ARIA patterns:

### Rule 10: CSS-First Tailwind v4 & Cascade Integrity

- Configure Tailwind exclusively in CSS via `@import "tailwindcss";`, `@theme`, `@utility`, `@custom-variant`, and
  `@source`—never generate legacy `@tailwind` directives or `tailwind.config.js`.
- Wrap custom resets inside `@layer base` so unlayered selectors never override utility classes.
- Define semantic CSS custom property tokens for light/dark themes instead of repeating `dark:*` classes everywhere;
  design mobile-first with `@container` queries and `gap-*`; avoid `@apply` sprawl and arbitrary values when scale or
  theme tokens exist. Respect Tailwind v4's browser floor (**Safari 16.4+, Chrome 111+, Firefox 128+**).

### Rule 11: Dynamic Classes & Accessibility First

- Use Svelte 5.16+ native array/object `class={['base', isActive && 'bg-accent']}` for local conditional classes; use
  `tailwind-merge` (`cn`) only when merging caller-supplied `class` override props. Never interpolate partial utility
  names (`bg-${color}-500`).
- Follow WCAG 2.2 AA & WAI-ARIA APG: native semantic HTML (`<button>`/`<a>`, never clickable `<div>`), high-contrast
  `focus-visible:*` rings, keyboard navigation (`Escape`, focus traps/restoration), `sr-only` labels on icon buttons,
  `motion-reduce:transition-none`, zero unjustified `svelte-ignore`, and `bits-ui` for complex headless widgets.

---

## 5. Architecture, Tauri IPC, Testing & Verification

Consult [`references/component-architecture.md`](./references/component-architecture.md),
[`references/tauri-ipc-and-static.md`](./references/tauri-ipc-and-static.md), and
[`references/lints-and-tooling.md`](./references/lints-and-tooling.md):

### Rule 12: Pragmatic Component Layout & Zero Barrel Files

- Organize code into `src/lib/ui/` (generic primitives), `src/lib/features/<feature>/` (colocated components,
  `*State.svelte.ts`, pure `.ts` domain helpers, `schemas.ts`), and thin `src/routes/` orchestrators.
- Split `.svelte` god components around ~300–400 LOC (or >= 2 distinct responsibilities) by extracting pure `.ts` logic
  first; avoid 10-line micro-file wrapper sprawl.
- **Ban `index.ts` barrel files**: Import concrete modules directly to preserve Vite tree-shaking and fast HMR.

### Rule 13: Static / Tauri v2 IPC & Security Boundaries

- Configure `@sveltejs/adapter-static` with `prerender = true` (static sites) or `ssr = false` + `fallback` (Tauri/SPA),
  and prefix subpath links/assets with `base` from `$app/paths`.
- **No `@tauri-apps/api` in UI**: Route all `invoke`/`listen` calls through `clients/`/`infrastructure/` adapters and
  `services/`, unwrap state via `$state.snapshot()`, parse responses with generated bindings (`tauri-specta`) or
  `valibot`, and call `unlisten()` on cleanup.
- Enforce strict CSP, ban raw `{@html}` on untrusted strings, and store secrets in OS Keychain (`keyring`) or `HttpOnly`
  cookies—never `localStorage`.

### Rule 14: Unified Oxc, `svelte-check`, Testing & Raw `mise run verify`

- Standardize on `oxlint --deny-warnings` (plus `oxlint --type-aware` via `oxlint-tsgolint` when installed), `oxfmt`
  (`sortTailwindcss`, `svelte`), and `svelte-check --tsconfig ./tsconfig.json --fail-on-warnings`.
- Test pure `.ts` / `.svelte.ts` logic in Vitest and critical interactive/a11y flows in `@testing-library/svelte` +
  Playwright using accessible queries (`getByRole`, `getByLabelText`) and deterministic timers (zero `sleep`).
- Define `sync`, `check` (`typecheck`), `lint`, `format:check`, `test`, `build`, and `verify` in `mise.toml`, and run
  **raw `mise run verify` without `rtk`** in Stage 4 verification.

---

## 6. Pre-Commit & Review Quality Checklist

- [ ] **Verification**: Passes raw `mise run verify` (`oxfmt --check`, `oxlint --deny-warnings`,
      `svelte-check --fail-on-warnings`, `vitest`, `build`) with zero warnings and zero errors.
- [ ] **TypeScript & Boundaries**: Zero `any`, unsafe `as`, or `!`; all external boundaries parsed from `unknown` via
      `valibot`/`zod`; discriminated unions + `assertNever`; `as const` objects (no `enum`).
- [ ] **Modern JS & Async**: Non-mutating transforms (`toSorted`/`toSpliced`), `AbortSignal.timeout`/`any` on `fetch()`,
      `Promise.all` for independent work, zero floating promises, zero empty `catch {}`, deterministic teardown.
- [ ] **Svelte 5**: Runes-only syntax, `$state.raw` for large collections, `$state.snapshot()` before
      `invoke`/`structuredClone`, zero `$effect`-as-`$derived`, keyed `{#each}`, SSR-safe Context state.
- [ ] **Tailwind v4 & A11y**: CSS-first `@theme`/`@layer base`, zero dynamic utility interpolation, native
      `class={[...]}` / `twMerge` overrides, WCAG 2.2 keyboard + `focus-visible` + `sr-only` + `motion-reduce`.
- [ ] **Architecture & Security**: Feature colocation, zero `index.ts` barrels, no `@tauri-apps/api` in `.svelte`,
      strict CSP, zero unsanitized `{@html}`, and no secrets in `localStorage`.
