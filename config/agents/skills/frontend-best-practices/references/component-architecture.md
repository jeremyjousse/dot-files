# Frontend Component & Feature Architecture Reference

Companion reference for [`frontend-best-practices`](../SKILL.md), defining balanced SvelteKit + TypeScript folder
architecture without god components, atomic micro-file explosion, or barrel-file drag.

---

## 1. Two Opposite Failure Modes to Avoid

| Failure Mode | Typical Shape | Concrete Cost |
| --- | --- | --- |
| **Monolithic God `.svelte` Files** | `600–1,500`-line `+page.svelte` or modal files mixing `fetch`/`invoke`, schema parsing, sorting/filtering, multi-step state machines, and huge markup. | Impossible to unit-test without DOM mounting, brittle reactive `$effect` webs, noisy diffs, duplicated domain logic across routes. |
| **Atomic Micro-File & Barrel Sprawl** | Dozens of `10–20`-line wrapper components split rigidly into `atoms/` inside every feature, deep nesting, and `index.ts` re-export barrels in every folder. | Degraded Vite tree-shaking and HMR, circular imports, excessive file jumping for simple changes, wasted context tokens for AI agents. |

---

## 2. Canonical Directory Layout

Aligned with `repo-bootstrap` (`svelte-static` and `tauri-svelte` profiles):

```text
src/
├── app.css                          # Single Tailwind v4 entrypoint (@import "tailwindcss", @theme, @layer base)
├── lib/
│   ├── ui/                          # Generic, domain-agnostic reusable primitives ONLY
│   │   ├── atoms/                   # Button.svelte, Badge.svelte, Input.svelte
│   │   ├── molecules/               # SearchField.svelte, EmptyState.svelte
│   │   └── organisms/               # Modal.svelte, DataTable.svelte
│   ├── features/
│   │   └── <feature>/               # Vertical domain slice (colocated, no rigid atomic split inside)
│   │       ├── <Feature>Panel.svelte
│   │       ├── <Feature>Row.svelte
│   │       ├── <Feature>State.svelte.ts  # Scoped runes state + Context helpers
│   │       ├── schemas.ts           # Valibot boundary schemas & inferred TS types
│   │       └── calculations.ts      # Pure TypeScript domain logic (DOM-free Vitest unit tests)
│   ├── clients/                     # External adapters (HTTP fetch wrappers, Tauri invoke/listen adapters)
│   └── utils/                       # Tiny, genuinely cross-cutting helpers (cn.ts, formatters.ts)
└── routes/
    ├── +layout.ts                   # prerender = true (static) or ssr = false (Tauri/SPA)
    ├── +layout.svelte               # Shell chrome, context providers, global boundary
    ├── +error.svelte                # Route-level error fallback
    └── <route>/
        └── +page.svelte             # Thin orchestrator delegating state & logic to $lib/features/
```

---

## 3. Six Practical Architecture Rules

1. **Extract Pure `.ts` Before Splitting `.svelte`**:
   - When a `.svelte` file grows complex, move parsing, validation (`valibot`), filtering, sorting, and formatting into
     a sibling pure `.ts` module first. Pure `.ts` functions run in milliseconds in Vitest with zero jsdom/happy-dom
     overhead.
2. **Pragmatic Split Threshold (~300–400 LOC)**:
   - Split a `.svelte` component when it exceeds ~300–400 lines or owns `>= 2` distinct UI responsibilities (e.g.,
     toolbar + editable detail drawer).
   - Keep tightly coupled sub-markup inside `{#snippet}` blocks before creating tiny single-use child files.
3. **Strict No-Barrel Rule (`index.ts` Banned)**:
   - Never create `index.ts` re-export barrels inside `src/lib/`. Barrels break Vite's granular module graph, pull
     unused modules into bundles, slow HMR, and trigger circular-dependency initialization bugs.

   - Always import concrete files directly:

     ```typescript
     // Bad: barrel re-export
     import { Button, Badge } from '$lib/ui';

     // Good: direct concrete import
     import Button from '$lib/ui/atoms/Button.svelte';
     import Badge from '$lib/ui/atoms/Badge.svelte';
     ```

4. **Thin Routes (`src/routes/`)**:
   - Keep `+page.svelte` focused on route parameters, data wiring, context setup, and layout composition—delegate
     feature state and presentation to `$lib/features/<feature>/`.
5. **Unidirectional Dependency Graph**:
   - Allowed direction: `routes/` -> `lib/features/` -> (`lib/ui/`, `lib/clients/`, `lib/utils/`).
   - `lib/ui/` primitives must **never** import from `lib/features/`, `lib/clients/`, or `@tauri-apps/api`.
   - Avoid cross-feature internal imports; promote genuinely shared concepts to `lib/ui/` or a shared domain module.
6. **Bundle & Static Asset Hygiene**:
   - Use granular icon/library imports (never `import * as icons from '...'`).
   - Prefer `@sveltejs/enhanced-img` for static site image optimization and dynamic `import()` for heavy optional
     modules (charts, PDF viewers, rich editors).
