# TypeScript Strictness & Type-Driven Patterns Reference

Companion reference for [`frontend-best-practices`](../SKILL.md), covering TypeScript 5.8+ strict compiler settings,
algebraic type modeling, runtime boundary validation (`valibot` / `zod` v4), and structured error contracts.

---

## 1. Compiler Strictness Baseline

Enable these compiler flags in `tsconfig.json` so type hazards fail at compile time instead of runtime:

```json
{
  "compilerOptions": {
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "verbatimModuleSyntax": true,
    "erasableSyntaxOnly": true,
    "exactOptionalPropertyTypes": true,
    "noImplicitOverride": true,
    "noFallthroughCasesInSwitch": true
  }
}
```

- **`noUncheckedIndexedAccess`**: Indexing `items[0]` or `record[key]` yields `T | undefined`, forcing explicit bounds
  handling.
- **`verbatimModuleSyntax`**: Requires `import type { ... }` for type-only imports so bundlers (Vite/Rolldown) drop
  types cleanly without side-effect ambiguity.
- **`erasableSyntaxOnly`** *(TS 5.8+)*: Bans runtime-emitting TS-only syntax (`enum`, `namespace`, constructor parameter
  properties), keeping code pure standard JS plus erasable types.
- **`exactOptionalPropertyTypes`**: Distinguishes an omitted property (`{}`) from an explicit `{ foo: undefined }`.
  *(If a third-party library conflicts with `exactOptionalPropertyTypes`, document the opt-out in `tsconfig.json`.)*

---

## 2. Type Modeling Patterns

### Discriminated Unions + Exhaustive `assertNever`

Eliminate invalid boolean/optional combinations ("optional soup") by modeling each state as a distinct union branch:

```typescript
export type AsyncState<T, E = string> =
  | { readonly status: 'idle' }
  | { readonly status: 'loading' }
  | { readonly status: 'success'; readonly data: T }
  | { readonly status: 'error'; readonly error: E };

export function assertNever(value: never): never {
  throw new Error(`Unhandled discriminated union member: ${JSON.stringify(value)}`);
}

export function describeState(state: AsyncState<number>): string {
  switch (state.status) {
    case 'idle':
      return 'Waiting';
    case 'loading':
      return 'Loading...';
    case 'success':
      return `Loaded ${state.data}`;
    case 'error':
      return `Failed: ${state.error}`;
    default:
      return assertNever(state);
  }
}
```

### `as const` Objects over TypeScript `enum`

Enums generate non-standard runtime IIFEs and violate `erasableSyntaxOnly`. Use `as const` objects with derived unions:

```typescript
export const ORDER_STATUS = {
  Draft: 'draft',
  Paid: 'paid',
  Cancelled: 'cancelled'
} as const;

export type OrderStatus = (typeof ORDER_STATUS)[keyof typeof ORDER_STATUS];
```

### `satisfies` for Validated Literal Configs

Use `satisfies` to verify a shape against a contract **without widening** literal keys or values:

```typescript
interface RouteMeta {
  readonly label: string;
  readonly requiresAuth: boolean;
}

export const ROUTES = {
  home: { label: 'Home', requiresAuth: false },
  settings: { label: 'Settings', requiresAuth: true }
} as const satisfies Record<string, RouteMeta>;

// Preserves exact literal keys ('home' | 'settings') instead of widening to string
export type RouteKey = keyof typeof ROUTES;
```

### Branded / Nominal Types for Domain Primitives

Prevent argument transposition between bare `string` or `number` identifiers (`(patientId, invoiceId)`):

```typescript
declare const BRAND: unique symbol;
export type Brand<T, Name extends string> = T & { readonly [BRAND]: Name };

export type PatientId = Brand<string, 'PatientId'>;
export type Cents = Brand<number, 'Cents'>;

export function asPatientId(raw: string): PatientId {
  const trimmed = raw.trim();
  if (trimmed.length === 0) {
    throw new RangeError('PatientId cannot be empty');
  }
  return trimmed as PatientId;
}
```

*(Only brand inside dedicated constructors or schema transforms—never sprinkle raw `as Brand` casts in feature code.)*

### `readonly`, `<const T>`, `NoInfer<T>` & `interface` vs `type`

- **Immutability by default**: Mark input arrays `readonly T[]`, maps `ReadonlyMap<K, V>`, and domain fields `readonly`.

- **Generic precision**: Use `<const T>` to infer readonly tuples/literals from callers, and `NoInfer<T>` (TS 5.4+) to
  prevent a fallback argument from widening the inferred generic type:

  ```typescript
  export function findOrDefault<T>(items: readonly T[], fallback: NoInfer<T>): T {
    return items[0] ?? fallback;
  }
  ```

- **`interface` vs `type`**: Use `interface` for object shapes intended for `implements` or public component `Props`;
  use `type` for unions, intersections, mapped/template-literal types, tuples, and schema-inferred outputs.

- **Avoid type gymnastics**: Stop before deeply nested recursive conditional types that obscure compiler errors; prefer
  explicit named types and explicit return types on exported functions.

---

## 3. Narrowing & Boundary Validation (`unknown` + `valibot`)

Never use `any`, unsafe `as Type` assertions on external payloads, or `!` non-null assertions. Treat every trust
boundary (`fetch` JSON, Tauri `invoke`, URL `searchParams`, `localStorage`, `FormData`, `postMessage`) as `unknown`:

```typescript
import * as v from 'valibot';

export const TrackSchema = v.object({
  id: v.pipe(v.string(), v.minLength(1)),
  title: v.string(),
  durationMs: v.pipe(v.number(), v.integer(), v.minValue(0))
});

export type Track = v.InferOutput<typeof TrackSchema>;

export function parseTracks(payload: unknown): Track[] {
  return v.parse(v.array(TrackSchema), payload);
}
```

- **Default to `valibot`** (`~1.4–2.7 KB` gzipped, modular tree-shaking); use **`zod` v4** if already installed in the
  repository—never install both.
- **Single source of truth**: Always derive TypeScript types from schemas (`v.InferOutput<typeof S>` /
  `z.infer<typeof S>`) instead of hand-maintaining duplicate interfaces.
- **Custom narrowing**: Write type predicates (`function isRecord(x: unknown): x is Record<string, unknown>`) or
  assertion functions (`asserts x is T`) when validating lightweight runtime checks without a schema.

---

## 4. Structured Error Strategy (`Result<T, E>` & `Error({ cause })`)

- **Expected domain/validation/IPC failures**: Return a discriminated `Result<T, E>` so callers handle errors explicitly
  without hidden exceptions:

  ```typescript
  export type Result<T, E> =
    | { readonly ok: true; readonly value: T }
    | { readonly ok: false; readonly error: E };
  ```

- **Unexpected faults**: Extend `Error` and always forward `options` (`{ cause }`) so original stack traces survive:

  ```typescript
  export class StorageError extends Error {
    constructor(message: string, options?: ErrorOptions) {
      super(message, options);
      this.name = 'StorageError';
    }
  }
  ```

- **Safe `catch` narrowing**: Treat caught values as `unknown`, never `any`; never leave empty `catch {}` blocks; never
  `throw "string"`:

  ```typescript
  export function getErrorMessage(error: unknown): string {
    if (error instanceof Error) {
      return error.message;
    }
    return 'Unexpected error';
  }
  ```
