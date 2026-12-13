# Tailwind CSS v4, Layout & WCAG 2.2 Accessibility Reference

Companion reference for [`frontend-best-practices`](../SKILL.md), covering Tailwind CSS v4 CSS-first configuration,
cascade safety, semantic theming, Svelte 5 class composition, and WCAG 2.2 / WAI-ARIA APG accessibility.

---

## 1. Tailwind CSS v4 CSS-First Configuration

- **Single CSS entrypoint (`src/app.css`)**: Always import Tailwind v4 via `@import "tailwindcss";` and integrate via
  `@tailwindcss/vite`.
  - Never emit legacy `@tailwind base; @tailwind components; @tailwind utilities;` directives.
  - Never create `tailwind.config.js` or `postcss.config.js` unless maintaining a legacy v3 integration.

- **Browser compatibility floor**: Tailwind v4 relies on `@layer`, `@property`, and `color-mix()`, requiring **Safari
  16.4+ (macOS 13.3+), Chrome 111+, and Firefox 128+**.

- **Design tokens with `@theme` vs `@theme inline`**:
  - Use `@theme` for static design tokens so Tailwind emits CSS custom properties and matching utilities.
  - Use `@theme inline` when mapping theme tokens to runtime CSS variables (e.g., light/dark semantic surface tokens)
    so theme switching resolves dynamically at runtime:

  ```css
  @import 'tailwindcss';

  :root {
    --surface: oklch(0.99 0 0);
    --surface-muted: oklch(0.95 0.005 250);
    --ink: oklch(0.18 0.01 250);
    --accent: oklch(0.55 0.2 255);
  }

  .dark {
    --surface: oklch(0.15 0.01 250);
    --surface-muted: oklch(0.22 0.01 250);
    --ink: oklch(0.96 0.005 250);
    --accent: oklch(0.7 0.16 255);
  }

  @theme inline {
    --color-surface: var(--surface);
    --color-surface-muted: var(--surface-muted);
    --color-ink: var(--ink);
    --color-accent: var(--accent);
    --font-sans: 'Inter', system-ui, sans-serif;
    --radius-card: 0.75rem;
  }
  ```

- **Custom utilities, variants & monorepo sources**:
  - Define custom utilities with `@utility` and custom variants with
    `@custom-variant hocus (&:hover, &:focus-visible);`.
  - In monorepos or Tauri workspaces where templates live outside the CSS root, declare `@source "../packages/ui/src";`.

---

## 2. Cascade Safety, Layout & Token Discipline

- **Never write unlayered resets**: In CSS Cascade Layers, unlayered styles beat `@layer utilities`. Always wrap element
  resets or typography defaults inside `@layer base`:

  ```css
  @layer base {
    body {
      background-color: var(--surface);
      color: var(--ink);
    }
  }
  ```

- **Semantic tokens over duplicated `dark:*`**: Prefer `bg-surface text-ink` backed by CSS custom properties rather than
  repeating `bg-white dark:bg-slate-950 text-slate-900 dark:text-slate-100` on every element.

- **Mobile-first & container queries**: Write base mobile styles unprefixed and layer `sm:`, `md:`, `lg:` upward. Use
  `@container` + `@md:flex-row` when a component's layout depends on its parent container rather than viewport width.

- **Spacing & modern utilities**: Prefer `gap-*` on flex/grid containers over child directional margins (`mb-*`/`mr-*`),
  use `size-5` over `w-5 h-5`, and leverage state variants (`data-[state=open]:*`, `aria-expanded:*`,
  `has-[:checked]:*`).

- **Avoid `@apply` and arbitrary-value sprawl**: Extract reusable UI into Svelte components rather than large `@apply`
  blocks. Use theme tokens and scale steps instead of hardcoded `p-[17px]` or `text-[#3b82f6]`.

- **Automatic class sorting**: Let `oxfmt` (`"sortTailwindcss": {}`) enforce consistent utility ordering automatically.

---

## 3. Dynamic Classes in Svelte 5 (Zero Interpolation Bugs)

- **Never interpolate partial utility names**: Tailwind statically scans full class tokens; `` `bg-${color}-500` `` is
  purged in production builds. Map variants to complete static class strings via a `Record<Variant, string>` lookup:

  ```typescript
  const BADGE_TONES = {
    info: 'bg-blue-100 text-blue-900',
    danger: 'bg-red-100 text-red-900'
  } as const satisfies Record<string, string>;
  ```

- **Svelte 5.16+ native `class={[...]}` for local conditionals**: Svelte 5 natively accepts arrays and objects on
  `class`—do not install `clsx` for simple local toggles:

  ```svelte
  <button class={['inline-flex items-center gap-2 rounded-md px-3 py-1.5', isActive && 'bg-accent text-white']}>
    Save
  </button>
  ```

- **`tailwind-merge` (`cn`) for overridable component `class` props**: When a reusable `$lib/ui/` component accepts an
  optional `class: className` prop that callers may override (`p-2` overriding `p-4`), merge safely with
  `tailwind-merge`:

  ```typescript
  import { twMerge } from 'tailwind-merge';

  export function cn(...inputs: readonly (string | false | null | undefined)[]): string {
    return twMerge(inputs.filter(Boolean).join(' '));
  }
  ```

---

## 4. Accessibility (WCAG 2.2 AA & WAI-ARIA APG)

- **Semantic HTML first**: Use `<button type="button">` for actions and `<a href="...">` for navigation—never attach
  `onclick` to `<div>` or `<span>` without full ARIA role, `tabindex="0"`, and `Enter`/`Space` keyboard handlers.

- **Visible focus indicators**: Every interactive control must expose a high-contrast `focus-visible:` indicator (never
  strip outlines with `outline-none` without replacing them):

  ```svelte
  <button
    type="button"
    class="rounded-md bg-accent px-3 py-2 text-white focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-accent"

    Confirm
  </button>
  ```

- **Icon-only buttons & screen readers**: Provide an accessible name via `<span class="sr-only">Delete</span>` or
  `aria-label`, and mark decorative icons `aria-hidden="true"`.

- **Keyboard & motion contracts**:
  - Support `Escape` dismissal, focus trapping, and focus restoration on dialogs/popovers (or delegate to **`bits-ui`**
    / **`shadcn-svelte`** headless primitives instead of hand-rolling complex ARIA widgets).
  - Respect reduced motion (`motion-reduce:transition-none motion-reduce:animate-none`).
  - Meet WCAG 2.2 AA contrast (`>= 4.5:1` normal text, `>= 3:1` large text & UI borders) in both light and dark themes
    and minimum interactive target sizes (`>= 24x24px`, ideally `36–44px` on touch).

- **Compiler a11y warnings**: Treat every `svelte-check` `a11y_*` warning as a bug; never silence it with
  `<!-- svelte-ignore ... -->` unless a concrete architectural reason is documented inline.
