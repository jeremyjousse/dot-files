# Frontend Anti-Patterns Catalog (AI Slop -> Idiomatic Stack)

Companion reference for [`frontend-best-practices`](../SKILL.md). Every entry below captures a recurring production
bug or AI-generated pitfall across TypeScript, modern JavaScript, Svelte 5, Tailwind CSS v4, accessibility, and Tauri v2
IPC.

---

## 1. `any` & Unsafe `as Type` at Untrusted Boundaries

Type assertions (`as User`) erase compile-time checks without validating runtime shapes—corrupt JSON or IPC drift
crashes deep inside components.

```typescript
// Bad: trusts external JSON blindly
const user = (await response.json()) as User;

// Good: treat boundary payload as unknown and parse with Valibot
import * as v from 'valibot';

const UserSchema = v.object({ id: v.string(), name: v.string() });
export type User = v.InferOutput<typeof UserSchema>;

const raw: unknown = await response.json();
const user = v.parse(UserSchema, raw);
```

---

## 2. Boolean & Optional-Soup State Objects

Parallel booleans and optional fields make illegal states representable (`isLoading: true` with `error` and `data` all
set at once).

```typescript
// Bad: impossible combinations require defensive checks everywhere
type LoadState<T> = { isLoading: boolean; data?: T; error?: string };

// Good: discriminated union enforces valid states exhaustively
type LoadState<T> =
  | { readonly status: 'idle' }
  | { readonly status: 'loading' }
  | { readonly status: 'success'; readonly data: T }
  | { readonly status: 'error'; readonly message: string };
```

---

## 3. TypeScript `enum` Instead of `as const` Objects

`enum` emits runtime helper objects and breaks TS 5.8+ `erasableSyntaxOnly`.

```typescript
// Bad: non-erasable runtime enum
enum Theme {
  Light = 'light',
  Dark = 'dark'
}

// Good: erasable literal map + union type
export const THEME = {
  Light: 'light',
  Dark: 'dark'
} as const;
export type Theme = (typeof THEME)[keyof typeof THEME];
```

---

## 4. Mutating `.sort()` / `.splice()` on Shared or Reactive Arrays

In-place array mutation corrupts caller data and causes subtle reactive glitches in derived views.

```typescript
// Bad: mutates props or shared state in place
let sorted = $derived(items.sort((a, b) => a.title.localeCompare(b.title)));

// Good: non-mutating ES2023+ transform
let sorted = $derived(items.toSorted((a, b) => a.title.localeCompare(b.title)));
```

---

## 5. Unbounded `fetch()` & Stale-Response Race Conditions

`fetch()` has no timeout, and uncancelled searches allow an older slow response to overwrite a newer query result.

```typescript
// Bad: hangs indefinitely and races on rapid typing
const res = await fetch(`/api/items?q=${query}`);

// Good: bounded timeout + user/effect cancellation
const signal = AbortSignal.any([controller.signal, AbortSignal.timeout(10_000)]);
const res = await fetch(`/api/items?q=${encodeURIComponent(query)}`, { signal });
```

---

## 6. Accidental Sequential `await` Waterfalls

Awaiting independent requests inside a `for ... of` loop multiplies latency linearly.

```typescript
// Bad: N sequential round-trips
const details = [];
for (const id of ids) {
  details.push(await fetchDetail(id));
}

// Good: concurrent execution (chunk for large batches)
const details = await Promise.all(ids.map((id) => fetchDetail(id)));
```

---

## 7. Empty `catch {}` & Lost Error Causes

Swallowing errors hides production failures; assuming `catch (e)` is `Error` without narrowing breaks on non-Error
throws.

```typescript
// Bad: silent failure or lost root cause
try {
  await saveSettings(draft);
} catch (e) {}

// Good: narrow unknown and preserve cause chain
try {
  await saveSettings(draft);
} catch (error: unknown) {
  throw new StorageError('Failed to save settings', { cause: error });
}
```

---

## 8. `$effect` Computing Derived State (or Causing Loops)

Syncing derived state inside `$effect` triggers extra render passes and risks infinite reactive cycles.

```svelte
<!-- Bad: imperative sync in $effect -->
<script lang="ts">
  let { price, qty }: { price: number; qty: number } = $props();
  let total = $state(0);
  $effect(() => {
    total = price * qty;
  });
</script>

<!-- Good: declarative $derived -->
<script lang="ts">
  let { price, qty }: { price: number; qty: number } = $props();
  let total = $derived(price * qty);
</script>
```

---

## 9. Passing `$state` Proxies to `invoke()` / `structuredClone()`

Svelte 5 `$state` objects are `Proxy` instances that fail `DataCloneError` in `structuredClone` / `postMessage` or
misbehave across Tauri IPC.

```typescript
// Bad: passes live Svelte proxy across IPC / cloning boundary
await saveProfile(profileState);
const copy = structuredClone(profileState);

// Good: unwrap with $state.snapshot() first
const plain = $state.snapshot(profileState);
await saveProfile(plain);
const copy = structuredClone(plain);
```

---

## 10. Deep `$state` on Large Read-Mostly Datasets

Wrapping thousands of rows or GeoJSON features in deep `$state` allocates nested proxies for every object and field.

```typescript
// Bad: deep reactive proxy over 5,000 rows
let rows = $state<CatalogRow[]>([]);

// Good: shallow reference reactivity
let rows = $state.raw<readonly CatalogRow[]>([]);
```

---

## 11. SSR Global Mutable `$state` Module Leak

Exporting mutable `$state` at module scope in an SSR SvelteKit app shares one instance across every concurrent user
request.

```typescript
// Bad (in SSR apps): leaks session across concurrent requests
export const session = $state<{ userId: string | null }>({ userId: null });

// Good: instantiate per request tree and share via setContext / getContext
export function provideSession(): SessionState {
  return setContext(SESSION_KEY, new SessionState());
}
```

---

## 12. Legacy Tailwind v3 Directives & Unlayered Resets

Using `@tailwind` directives or unlayered `* { margin: 0; }` breaks Tailwind CSS v4's `@layer utilities` cascade.

```css
/* Bad: v3 directives + unlayered reset overriding Tailwind p-*/m-* utilities */
@tailwind base;
@tailwind utilities;
* {
  margin: 0;
  padding: 0;
}

/* Good: Tailwind v4 CSS-first import + @layer base */
@import 'tailwindcss';

@layer base {
  body {
    background-color: var(--surface);
    color: var(--ink);
  }
}
```

---

## 13. Dynamic Partial Tailwind Class Interpolation

Tailwind scans source files statically; dynamically concatenated utility fragments are missing from the final CSS.

```svelte
<!-- Bad: purged in production build -->
<span class={`bg-${tone}-100 text-${tone}-900`}>{label}</span>

<!-- Good: static lookup table with full class tokens -->
<script lang="ts">
  const TONES = {
    info: 'bg-blue-100 text-blue-900',
    danger: 'bg-red-100 text-red-900'
  } as const;
</script>

<span class={TONES[tone]}>{label}</span>
```

---

## 14. Clickable `<div>`, Missing Focus Rings & Silenced A11y Warnings

Clickable non-interactive elements exclude keyboard and screen-reader users and violate WCAG 2.2.

```svelte
<!-- Bad: unreachable by keyboard, silenced compiler warning -->
<!-- svelte-ignore a11y_click_events_have_key_events -->
<div class="cursor-pointer outline-none" onclick={openItem}>Open</div>

<!-- Good: native semantic button + visible focus indicator -->
<button
  type="button"
  class="cursor-pointer rounded focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-accent"
  onclick={openItem}
>
  Open
</button>
```

---

## 15. Barrel `index.ts` Files & Direct `@tauri-apps/api` in UI

Barrel files break Vite tree-shaking and HMR; direct Tauri imports couple UI components to the native runtime.

```svelte
<!-- Bad: barrel import + direct Tauri IPC inside a component -->
<script lang="ts">
  import { invoke } from '@tauri-apps/api/core';
  import { Button } from '$lib/ui';
  const rows = await invoke('list_tracks');
</script>

<!-- Good: concrete import + isolated client adapter -->
<script lang="ts">
  import Button from '$lib/ui/atoms/Button.svelte';
  import { listTracks } from '$lib/clients/tracksClient';
</script>
```

---

## 16. Raw `{@html}` XSS on Untrusted Input

Injecting untrusted strings via `{@html}` allows arbitrary script execution and undermines CSP/Tauri security.

```svelte
<!-- Bad: XSS vector on user/API content -->
<p>{@html comment.body}</p>

<!-- Good: escaped text rendering (or explicit allowlist sanitizer if rich HTML is required) -->
<p>{comment.body}</p>
```
