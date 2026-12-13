# Svelte 5 Runes, Composition & State Safety Reference

Companion reference for [`frontend-best-practices`](../SKILL.md), covering Svelte 5 reactivity semantics, proxy
boundaries, modern composition APIs (`{#snippet}`, `{@attach}`, `<svelte:boundary>`), and SSR-safe shared state.

---

## 1. Core Runes & Proxy Semantics

Author exclusively in **Svelte 5 runes mode**. Never emit legacy Svelte 3/4 syntax (`export let`, `$:`, `<slot />`,
`on:click`, `<svelte:component>`, `createEventDispatcher`, or `$app/stores`).

### `$state`, `$state.raw` & `$state.snapshot`

- **`$state(initial)`**: Deep reactive proxy for small/medium mutable objects and UI state.

- **`$state.raw(initial)`**: **Mandatory for large read-mostly collections** (tables, catalogs, GeoJSON, search indices,
  IPC datasets) where entries are replaced wholesale instead of mutated field-by-field—avoids deep proxy allocation and
  GC pressure:

  ```typescript
  let tracks = $state.raw<readonly Track[]>([]);

  function replaceTracks(next: readonly Track[]): void {
    tracks = next; // Reassign reference; no deep proxy per row
  }
  ```

- **`$state.snapshot(value)`**: Reactive `$state` values are JS `Proxy` objects. Always unwrap via `$state.snapshot()`
  before passing data to **`structuredClone`**, **Tauri `invoke()`**, **`postMessage`**, **IndexedDB**, or third-party
  chart/map libraries that fail on proxies:

  ```typescript
  await savePatient($state.snapshot(formDraft));
  ```

- **Props & Bindings**: Destructure `$props()` against an explicit `interface Props` (using `$bindable()` only for
  explicit two-way input contracts):

  ```svelte
  <script lang="ts">
    interface Props {
      label: string;
      value?: string;
      onsubmit?: (value: string) => void;
    }

    let { label, value = $bindable(''), onsubmit }: Props = $props();
  </script>
  ```

---

## 2. `$derived` vs `$effect` Discipline

- **Always compute derived values with `$derived` / `$derived.by`**—never synchronize state inside `$effect`:

  ```svelte
  <script lang="ts">
    let items = $state.raw<readonly Item[]>([]);
    let query = $state('');

    // Good: pure reactive derivation (lazy & glitch-free)
    let filtered = $derived.by(() => {
      const normalized = query.trim().toLowerCase();
      if (!normalized) return items;
      return items.filter((item) => item.name.toLowerCase().includes(normalized));
    });
  </script>
  ```

- **Reserve `$effect()` strictly for external side effects** (DOM imperative sync, timers, canvas/map updates, network
  requests, subscriptions) and **always return a cleanup function**:

  ```svelte
  <script lang="ts">
    let { query }: { query: string } = $props();
    let results = $state.raw<readonly SearchItem[]>([]);

    $effect(() => {
      const controller = new AbortController();
      void fetchResults(query, controller.signal).then((data) => {
        if (!controller.signal.aborted) results = data;
      });
      return () => controller.abort();
    });
  </script>
  ```

- **Prevent infinite `$effect` loops**: Never read and mutate the same reactive state unconditionally inside `$effect`.
  Wrap intentional non-subscribing reads with `untrack(() => ...)`.

- **Pre-DOM measurements**: Use `$effect.pre()` when reading DOM geometry (e.g., scroll height before appending items).

- **Debugging**: Use `$inspect(value)` temporarily during development (remove before commit—do not log raw proxies with
  `console.log(state)`).

---

## 3. Modern Composition (`{#snippet}`, `{@attach}`, `<svelte:boundary>`)

### Typed Snippets (`{#snippet}` & `{@render}`)

Replace legacy `<slot />` with typed `Snippet` props:

```svelte
<script lang="ts">
  import type { Snippet } from 'svelte';

  interface Props {
    header?: Snippet;
    children: Snippet;
    footer?: Snippet<[{ count: number }]>;
    count: number;
  }

  let { header, children, footer, count }: Props = $props();
</script>

<section>
  {#if header}{@render header()}{/if}
  <div>{@render children()}</div>
  {#if footer}{@render footer({ count })}{/if}
</section>
```

### Attachments (`{@attach}`, Svelte 5.29+) over `use:action`

Attachments compose cleanly with prop spreading and rerun reactively when arguments change:

```svelte
<script lang="ts">
  import type { Attachment } from 'svelte/attachments';

  function focusOnMount(enabled: boolean): Attachment<HTMLElement> {
    return (node) => {
      if (enabled) node.focus();
      return () => {
        /* teardown */
      };
    };
  }
</script>

<input {@attach focusOnMount(true)} />
```

### Dynamic Components, Error Boundaries & Keyed Iteration

- **Dynamic components**: Render a capitalized variable directly (`<ActiveIcon class="size-4" />`); never use deprecated
  `<svelte:component this={...}>`.
- **Error boundaries**: Wrap fragile/async subtrees in `<svelte:boundary>` with a `{#snippet failed(error, reset)}`
  fallback so local failures do not crash the entire page.
- **Keyed `{#each}`**: Always key list iterations by stable unique ID (`{#each items as item (item.id)}`), never array
  index on mutable or stateful rows.
- **Reactive standard collections**: Import `SvelteMap`, `SvelteSet`, `SvelteDate`, and `SvelteURLSearchParams` from
  `svelte/reactivity` (and viewport/scroll state from `svelte/reactivity/window`) when fine-grained collection updates
  are needed.

---

## 4. Shared Reactive State (`.svelte.ts`) & SSR Isolation

- **SSR Safety Rule**: In SSR SvelteKit apps (`ssr !== false`), **never** export mutable module-level `$state` for
  user/session/request data—module singletons are shared across concurrent HTTP requests and leak data between users.

- **Context-scoped `.svelte.ts` state classes**: Encapsulate feature state in a `*State.svelte.ts` class or factory and
  provide it per component tree via typed `setContext` / `getContext`:

  ```typescript
  // src/lib/features/filter/FilterState.svelte.ts
  import { getContext, setContext } from 'svelte';

  const FILTER_KEY = Symbol('filter-state');

  export class FilterState {
    query = $state('');
    selectedIds = $state.raw<readonly string[]>([]);

    clear(): void {
      this.query = '';
      this.selectedIds = [];
    }
  }

  export function provideFilterState(): FilterState {
    return setContext(FILTER_KEY, new FilterState());
  }

  export function useFilterState(): FilterState {
    const state = getContext<FilterState | undefined>(FILTER_KEY);
    if (!state) {
      throw new Error('FilterState context not found in component ancestor hierarchy');
    }
    return state;
  }
  ```

- **SvelteKit navigation state**: Read `page`, `navigating`, and `updated` from **`$app/state`** (never `$app/stores`).

- **Full-stack SSR routes** *(when not using `adapter-static`)*: Fetch private/DB data in `+page.server.ts`, use
  universal `+page.ts` only for public client-cacheable data, and handle mutations via Form Actions + `use:enhance`.
