# Modern JavaScript (ES2024/ES2025) & Async Discipline Reference

Companion reference for [`frontend-best-practices`](../SKILL.md), covering non-mutating data transforms, native browser
APIs, cancellable async workflows, deterministic resource cleanup, and clean function design.

---

## 1. Non-Mutating Collection Transforms

Mutating methods (`.sort()`, `.reverse()`, `.splice()`) corrupt shared inputs and trigger subtle reactive bugs in Svelte
state. Always prefer ES2023+ non-mutating equivalents:

```typescript
// Bad: mutates input array in place
const sorted = items.sort((a, b) => a.name.localeCompare(b.name));

// Good: returns a new array without mutating source
const sorted = items.toSorted((a, b) => a.name.localeCompare(b.name));
const reversed = items.toReversed();
const withoutFirst = items.toSpliced(0, 1);
const replaced = items.with(index, nextItem);
```

---

## 2. Native Web & ECMAScript Platform APIs

Prefer built-in standard APIs over hand-rolled utilities or unnecessary dependencies:

- **URLs & Query Strings**: Use `new URL(path, base)` and `new URLSearchParams(...)` instead of string concatenation
  with manual `encodeURIComponent`.

- **Deep Cloning**: Use `structuredClone(value)` (unwrapping Svelte proxies via `$state.snapshot(value)` first) instead
  of `JSON.parse(JSON.stringify(value))` (which corrupts `Date`, `Map`, `Set`, and throws on `BigInt`).

- **Formatting & IDs**: Use `Intl.NumberFormat` / `Intl.DateTimeFormat` (cached per locale/options) and
  `crypto.randomUUID()` instead of regex formatters or `Math.random()`.

- **`Map` & `Set` for Dynamic Lookups**: Replace `obj[untrustedKey]` (prototype pollution risk) and nested
  `listA.map(a => listB.find(b => b.id === a.id))` (O(n²)) with `Map` / `Set` (O(1) lookup):

  ```typescript
  const usersById = new Map(users.map((user) => [user.id, user]));
  const enriched = orders.map((order) => ({
    ...order,
    user: usersById.get(order.userId)
  }));
  ```

- **Grouping (`Object.groupBy` / `Map.groupBy`)**: Prefer `Map.groupBy` when the project's browser floor is **Safari
  17.4+, Chrome 117+, Firefox 119+**; if supporting Safari 16.4–17.3 (Tailwind v4's minimum floor), use a tiny `Map`
  accumulator loop instead.

---

## 3. Cancellable Async, Timeouts & Concurrency

### Always Bound `fetch()` with `AbortSignal`

`fetch()` has **no default timeout**. Always attach `AbortSignal.timeout(ms)` and combine with user/lifecycle
cancellation via `AbortSignal.any(...)`:

```typescript
export async function fetchJson(
  url: string,
  options: { readonly signal?: AbortSignal; readonly timeoutMs?: number } = {}
): Promise<unknown> {
  const timeoutSignal = AbortSignal.timeout(options.timeoutMs ?? 10_000);
  const signal = options.signal ? AbortSignal.any([options.signal, timeoutSignal]) : timeoutSignal;

  const response = await fetch(url, { signal });
  if (!response.ok) {
    throw new Error(`HTTP ${response.status} while fetching ${url}`);
  }
  return response.json();
}
```

### Prevent Stale-Response Race Conditions

When user input, filters, or route parameters trigger async fetches, abort the previous `AbortController` (or ignore
aborted responses) so a slow earlier request never overwrites a newer result:

```typescript
let activeController: AbortController | null = null;

export async function runSearch(query: string): Promise<SearchResult[] | null> {
  activeController?.abort();
  const controller = new AbortController();
  activeController = controller;

  try {
    const raw = await fetchJson(`/api/search?q=${encodeURIComponent(query)}`, {
      signal: controller.signal
    });
    return parseSearchResults(raw);
  } catch (error: unknown) {
    if (error instanceof DOMException && error.name === 'AbortError') {
      return null;
    }
    throw error;
  }
}
```

### Eliminate Accidental Sequential Waterfalls & Floating Promises

- **Parallel independent work**: Use `Promise.all` (fail-fast) or `Promise.allSettled` (partial success) instead of
  sequential `await` inside `for ... of` loops:

  ```typescript
  // Bad: sequential waterfall
  const profiles = [];
  for (const id of ids) {
    profiles.push(await loadProfile(id));
  }

  // Good: concurrent execution (bound batch size for large lists)
  const profiles = await Promise.all(ids.map((id) => loadProfile(id)));
  ```

- **Bounded concurrency**: For bulk fetches (`> 10` items), chunk or use a small worker-pool loop so you do not exhaust
  browser connection limits or rate-limit upstream APIs.

- **Zero floating promises**: Every promise must be `await`ed, returned, or explicitly attached to error handling
  (enforced mechanically by `oxlint --type-aware` `no-floating-promises`).

- **Microtask scheduling**: Use `queueMicrotask(fn)` instead of `setTimeout(fn, 0)` for microtask deferral.

---

## 4. Deterministic Resource Cleanup (Zero Memory Leaks)

Every subscription or browser handle allocated in a module, component, or effect must have a matching teardown path:

- **DOM Events**: Pass `{ signal: controller.signal }` to `addEventListener` so one `controller.abort()` removes every
  registered listener without keeping function references:

  ```typescript
  export function attachKeyboardShortcuts(target: Window, onClose: () => void): () => void {
    const controller = new AbortController();
    target.addEventListener(
      'keydown',
      (event) => {
        if (event.key === 'Escape') onClose();
      },
      { signal: controller.signal }
    );
    return () => controller.abort();
  }
  ```

- **Observers, Timers, Blobs & Streams**: Always pair `ResizeObserver` / `IntersectionObserver` / `MutationObserver`
  with `.disconnect()`, `setInterval`/`setTimeout` with `clearInterval`/`clearTimeout`, `URL.createObjectURL` with
  `URL.revokeObjectURL`, `WebSocket` with `.close()`, and Tauri `listen()` with calling its returned `unlisten()`.

---

## 5. Clean Function & Module Craft

- **Keep functions pure & decoupled**: Separate parsing, filtering, sorting, and formatting into pure `.ts` functions
  that take data and return data (zero DOM/Tauri/fetch globals), making them trivial to unit-test in Vitest.
- **Options object for `> 2` parameters**: Replace positional argument lists with a destructured typed `Options`
  parameter.
- **No boolean flag traps**: Split `saveRecord(record, isDraft: boolean)` into `saveRecord(record)` and
  `saveDraft(record)`.
- **Guard clauses over nesting**: Return early on invalid/empty states so the happy path stays flat.
- **Prefer functions & closures over OOP classes**: Do not create stateless `ServiceManager` or `HelperFactory` classes.
  Reserve `class` for stateful lifecycles, custom `Error` subclasses, or `.svelte.ts` reactive state containers.
