# Tauri v2 IPC, Static Rendering & Frontend Security Reference

Companion reference for [`frontend-best-practices`](../SKILL.md), covering `@sveltejs/adapter-static`, subpath
deployments, Tauri v2 IPC adapter boundaries, proxy serialization, and frontend security invariants.

---

## 1. Static Site vs Tauri / SPA Rendering (`@sveltejs/adapter-static`)

Inspect `svelte.config.js` and `src/routes/+layout.ts` before writing route or asset code:

- **Static Prerendered Site** (e.g., GitHub Pages, documentation, marketing site):
  - Set `export const prerender = true;` in `src/routes/+layout.ts`.

  - Prefix internal manual links and static asset URLs with `base` from `$app/paths` (or SvelteKit's `resolve`) so
    subpath deployments (`/repo-name/...`) never 404:

    ```svelte
    <script lang="ts">
      import { base } from '$app/paths';
    </script>

    <a href="{base}/about">About</a>
    <img src="{base}/images/hero.webp" alt="Product overview" />
    ```

- **Tauri v2 Desktop App / Pure Client SPA**:
  - Set `export const ssr = false;` in `src/routes/+layout.ts` and configure `fallback: 'index.html'` (or `'404.html'`
    for static host SPA fallback) in `svelte.config.js`.
  - Do not create `+page.server.ts` or Form Actions—there is no Node server runtime in packaged Tauri apps.

---

## 2. Tauri v2 IPC Isolation Rules

### Never Import `@tauri-apps/api` in `.svelte` Components or Routes

Isolate all Tauri `invoke` and `listen` calls inside `src/lib/clients/` (or `src/lib/infrastructure/`) behind typed
service functions so UI components stay testable in Vitest without a running Tauri runtime:

```typescript
// src/lib/clients/patientsClient.ts
import { invoke } from '@tauri-apps/api/core';
import * as v from 'valibot';

const PatientSchema = v.object({
  id: v.string(),
  fullName: v.string()
});

export type Patient = v.InferOutput<typeof PatientSchema>;

export async function listPatients(): Promise<Patient[]> {
  const raw: unknown = await invoke('list_patients');
  return v.parse(v.array(PatientSchema), raw);
}
```

- **Generated bindings first**: When the Rust backend uses **`tauri-specta`** (or `ts-rs`), import generated IPC
  commands/types instead of hand-duplicating DTOs, and re-run `mise run generate` whenever Rust command signatures
  change. When generated bindings are absent, validate `invoke` outputs at the client boundary with `valibot`.
- **Always unwrap `$state` proxies before `invoke()`**: Pass `$state.snapshot(draft)` so Svelte 5 reactive proxies are
  converted into plain cloneable objects before IPC serialization.

### Structured Rust `AppError` Handling

Parse tagged JSON errors returned by Rust (`#[serde(tag = "code", content = "details")]`) into typed frontend `Result`
or user-safe UI messages—never display raw SQL/OS stack strings to users:

```typescript
import * as v from 'valibot';

export const IpcErrorSchema = v.object({
  code: v.string(),
  details: v.optional(v.string())
});

export type IpcError = v.InferOutput<typeof IpcErrorSchema>;

export function parseIpcError(error: unknown): IpcError {
  const parsed = v.safeParse(IpcErrorSchema, error);
  if (parsed.success) return parsed.output;
  return { code: 'UNKNOWN', details: error instanceof Error ? error.message : undefined };
}
```

### Always Clean Up Tauri Event Listeners (`unlisten`)

`listen()` returns a `Promise<UnlistenFn>`. Guard against unmount-before-resolve races so listeners never leak:

```svelte
<script lang="ts">
  import { subscribeSyncEvents } from '$lib/clients/eventsClient';

  $effect(() => {
    let active = true;
    let unlisten: (() => void) | undefined;

    void subscribeSyncEvents((event) => {
      if (active) handleEvent(event);
    }).then((fn) => {
      if (active) {
        unlisten = fn;
      } else {
        fn();
      }
    });

    return () => {
      active = false;
      unlisten?.();
    };
  });
</script>
```

---

## 3. Frontend & Tauri Security Baseline

- **Zero raw `{@html}` on untrusted input**: Never render user-supplied, API, or database HTML strings via `{@html}`
  without a strict allowlist sanitizer (e.g., DOMPurify) and documented rationale; prefer structured data + Svelte
  templates.
- **Strict CSP (`tauri.conf.json` / static headers)**: Define an explicit Content Security Policy; never allow
  `unsafe-inline` or `unsafe-eval` scripts.
- **Secrets & tokens**: Never store API keys, OAuth tokens, or passwords in `localStorage` or `sessionStorage`. In
  Tauri apps, persist secrets exclusively in the OS Keychain via Rust (`keyring`); in web apps, use `HttpOnly` secure
  cookies managed by the backend.
- **Least-privilege Tauri capabilities (`src-tauri/capabilities/*.json`)**: Request only exact scoped permissions; never
  add wildcard `fs:allow-*` or unrestricted shell execute permissions.
