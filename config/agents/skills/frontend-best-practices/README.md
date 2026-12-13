# Frontend Best Practices — Sources & Human Learning Guide

External reference library and study path behind [`SKILL.md`](./SKILL.md) and its companion guides in
[`references/`](./references/) for the **Svelte 5 + SvelteKit 2 + Tailwind CSS v4 + TypeScript (strict) + Oxc + Tauri
v2** stack.

---

## Skill Structure

| File | Audience / When to Read |
| --- | --- |
| [`SKILL.md`](./SKILL.md) | Core write-time ruleset and pre-commit checklist across the full frontend stack. |
| [`references/typescript-patterns.md`](./references/typescript-patterns.md) | Strict TS 5.8+ flags, discriminated unions, `satisfies`, branded types, `valibot`, and `Result`/errors. |
| [`references/javascript-and-async.md`](./references/javascript-and-async.md) | ES2024/ES2025 immutable methods, `AbortSignal`, concurrency, cleanup, and pure function design. |
| [`references/svelte-reactivity.md`](./references/svelte-reactivity.md) | Svelte 5 runes, `$state.raw`/`$state.snapshot`, `$derived` vs `$effect`, snippets, `{@attach}`, and SSR context. |
| [`references/tailwind-and-a11y.md`](./references/tailwind-and-a11y.md) | Tailwind v4 CSS-first `@theme`, `@layer base`, semantic tokens, dynamic classes, and WCAG 2.2 / ARIA APG. |
| [`references/component-architecture.md`](./references/component-architecture.md) | Pragmatic feature layout (`$lib/ui` vs `$lib/features`), split thresholds, zero barrel files, and bundle hygiene. |
| [`references/tauri-ipc-and-static.md`](./references/tauri-ipc-and-static.md) | `adapter-static`, `ssr = false`, `$app/paths` `base`, Tauri v2 IPC adapters, CSP, and XSS hygiene. |
| [`references/lints-and-tooling.md`](./references/lints-and-tooling.md) | Copy-pasteable `tsconfig.json`, `.oxlintrc.json` (`--type-aware`), `.oxfmtrc.json`, `mise.toml`, testing, and `@sveltejs/mcp`. |
| [`references/anti-patterns.md`](./references/anti-patterns.md) | 16 Bad/Good examples of recurring production and AI-generated frontend pitfalls. |

---

## Recommended Human Learning Path

1. **TypeScript & Modern JavaScript Foundations**: Read *Effective TypeScript* (2nd Ed.) and the TypeScript Handbook
   (Narrowing, Discriminated Unions, `satisfies`, `erasableSyntaxOnly`) alongside
   [`references/typescript-patterns.md`](./references/typescript-patterns.md) and
   [`references/javascript-and-async.md`](./references/javascript-and-async.md).
2. **Svelte 5 Runes & SvelteKit Architecture**: Work through the official Svelte 5 Runes & SvelteKit guides (`$state`,
   `$derived`, `$effect`, `.svelte.ts`, Context, `adapter-static`) alongside
   [`references/svelte-reactivity.md`](./references/svelte-reactivity.md) and
   [`references/component-architecture.md`](./references/component-architecture.md).
3. **Tailwind CSS v4, Layout & Accessibility**: Study the Tailwind v4 CSS-first architecture, *Every Layout* composable
   primitives, and W3C WAI-ARIA APG widget contracts alongside
   [`references/tailwind-and-a11y.md`](./references/tailwind-and-a11y.md).
4. **Hardening, Tooling & Anti-Slop Review**: Adopt Oxc (`oxlint --type-aware`, `oxfmt`), `svelte-check`, local
   `@sveltejs/mcp`, and study [`references/anti-patterns.md`](./references/anti-patterns.md) plus
   [`frontend-senior-review`](../frontend-senior-review/SKILL.md).

---

## Canonical Documentation & Books

### TypeScript & Modern JavaScript

| Resource | Link | Key Contribution |
| --- | --- | --- |
| **TypeScript Handbook** | [Handbook](https://www.typescriptlang.org/docs/handbook/intro.html) | Canonical reference for structural typing, narrowing, generics, utility types, and compiler strictness. |
| **TypeScript 5.8 Release Notes** | [Release Notes](https://www.typescriptlang.org/docs/handbook/release-notes/typescript-5-8.html) | `--erasableSyntaxOnly` (pure type annotations without runtime `enum`/`namespace` emit) and return narrowing. |
| **Effective TypeScript** (2nd Ed., Dan Vanderkam) | [Website](https://effectivetypescript.com) · [Samples](https://github.com/danvk/effective-typescript) | 83 concrete items bridging syntax to maintainable type design, narrowing, and type-safe APIs. |
| **Total TypeScript** (Matt Pocock) | [Website](https://totaltypescript.com) | Practical patterns for generics, `satisfies`, `NoInfer`, discriminated unions, and inference discipline. |
| **Chrome Modern Web JS Guidance** | [Guide](https://developer.chrome.com/docs/modern-web-guidance/guides/js/js) | Modern ECMAScript idioms (`AbortSignal.timeout`/`any`, `Error({ cause })`, structured cloning, platform APIs). |
| **MDN Web APIs (`AbortSignal`)** | [MDN](https://developer.mozilla.org/docs/Web/API/AbortSignal) | Authoritative specification for request cancellation, timeout composition, and `{ signal }` listener cleanup. |
| **Valibot** | [Docs](https://valibot.dev/) | Modular, tree-shakeable runtime schema validation (`~1.4–2.7 KB` gzipped) with single-source TS type inference. |

### Svelte 5, SvelteKit 2 & Accessible Primitives

| Resource | Link | Key Contribution |
| --- | --- | --- |
| **Svelte 5 & SvelteKit Official Docs** | [Docs](https://svelte.dev/docs) | Authoritative reference for runes, `.svelte.ts`, `{#snippet}`, `{@attach}`, `<svelte:boundary>`, and `adapter-static`. |
| **Official Svelte AI Tools & MCP** | [`llms.txt`](https://svelte.dev/docs/ai/llms.txt) · [Repo](https://github.com/sveltejs/ai-tools) | Local `@sveltejs/mcp` (`list-sections`, `get-documentation`, `svelte-autofixer`) and official agent skills. |
| **Bits UI** | [Website](https://www.bits-ui.com/) | Headless, WCAG-compliant Svelte 5 primitives (dialogs, menus, tabs, popovers) without CSS lock-in. |
| **shadcn-svelte** | [Website](https://shadcn-svelte.com/) | Copy-owned Tailwind + Bits UI component catalog when a full styled component kit is warranted. |

### Tailwind CSS v4, Layout & Accessibility

| Resource | Link | Key Contribution |
| --- | --- | --- |
| **Tailwind CSS v4 Docs & Compatibility** | [Upgrade Guide](https://tailwindcss.com/docs/upgrade-guide) · [Compatibility](https://tailwindcss.com/docs/compatibility) | CSS-first `@theme`, `@utility`, `@custom-variant`, cascade layers, and Safari 16.4+ / Chrome 111+ / Firefox 128+ floor. |
| **Every Layout** | [Website](https://every-layout.dev/) | Composable, algorithmic CSS layout primitives (`Stack`, `Cluster`, `Sidebar`, `Grid`) minimizing brittle breakpoints. |
| **W3C WCAG 2.2** | [Standard](https://www.w3.org/TR/WCAG22/) | Normative contrast, focus appearance, target size, and keyboard accessibility requirements. |
| **WAI-ARIA Authoring Practices Guide (APG)** | [APG](https://www.w3.org/WAI/ARIA/apg/) | Canonical keyboard interaction and ARIA role/state contracts for dialogs, comboboxes, tabs, and menus. |

---

## Tooling & Reference Agent Skills

| Repository / Tool | Link | Notable Patterns Adopted or Referenced |
| --- | --- | --- |
| **Oxc (`oxlint`, `oxlint-tsgolint`, `oxfmt`)** | [Linter Docs](https://oxc.rs/docs/guide/usage/linter) · [Type-Aware Linting](https://oxc.rs/docs/guide/usage/linter/type-aware.html) | Rust-fast JS/TS/Svelte linting & formatting (`sortTailwindcss`, `svelte`) plus stable type-aware promise rules. |
| **Svelte Official AI Skills (`sveltejs/ai-tools`)** | [Repo](https://github.com/sveltejs/ai-tools) | `svelte-code-writer` (`svelte-autofixer` loop) and `svelte-core-bestpractices` runes guidance. |
| **`claude-skills/sveltekit-svelte5-tailwind-skill`** | [Repo](https://github.com/claude-skills/sveltekit-svelte5-tailwind-skill) | Integrated SvelteKit 2 + Svelte 5 + Tailwind v4 patterns addressing cross-framework intersections. |
| **`full-stack-skills/svelte-skills`** | [Repo](https://github.com/full-stack-skills/svelte-skills) | Modular Svelte 5 TypeScript, DOM typing, browser support, and Svelte 4 -> 5 migration skills. |
