---
name: rust-best-practices
description: "Must be loaded before creating, editing, or reviewing Rust files (*.rs, Cargo.toml) to enforce idiomatic patterns, memory safety, panic-free error handling, async correctness, balanced module architecture, API design, and performance."
---

# Rust Best Practices Skill

Idiomatic conventions, anti-slop guardrails, and design patterns for Rust development (Edition 2024 ready), synthesizing
the Rust API Guidelines, Microsoft Pragmatic Rust Guidelines, Google Rust Style Guide, Effective Rust, The Rust
Performance Book, [Rust Design Patterns](https://rust-unofficial.github.io/patterns/), and Apollo GraphQL standards.

## Progressive Disclosure References

Load only the reference file relevant to the active task:

| Reference | When to Read |
| --- | --- |
| [`references/module-architecture.md`](./references/module-architecture.md) | Creating or reorganizing crates, folders, and Rust 2018+ modules (`foo.rs` + `foo/`). |
| [`references/async-and-concurrency.md`](./references/async-and-concurrency.md) | Writing Tokio/async code, locks, `broadcast` channels, cancellation, or SQLite transactions. |
| [`references/lints-and-tooling.md`](./references/lints-and-tooling.md) | Configuring `[workspace.lints]`, `clippy.toml`, `rustfmt.toml`, `#[expect]`, `mise.toml`, or CI tools. |
| [`references/anti-patterns.md`](./references/anti-patterns.md) | Reviewing or studying concrete Bad/Good examples of recurring AI-generated Rust pitfalls. |
| [`references/patterns.md`](./references/patterns.md) | Designing custom `Deref` containers, doc-test helpers, AST Visitor/Fold, Command/Interpreter, or `extern "C"` FFI. |
| [`README.md`](./README.md) | External source links, top community Rust skills, and human learning path. |

---

## 0. Mindset, Edition & MSRV Gate

- **Inspect `Cargo.toml` first**: Check `edition` (`2021` vs `2024`), `rust-version` (MSRV), and `[workspace.lints]`
  before writing or refactoring code.
- **`AGENTS.md` Precedence & Reconciliation**: Follow explicit repository conventions in root `AGENTS.md` (e.g.,
  `mod.rs` module layout, workspace crate structure, or error-type conventions). When `AGENTS.md` diverges from this
  skill, honor `AGENTS.md` in edits and briefly flag the divergence during review or handoff.
- **Write Rust-shaped code**: Model errors with `Result`, resources with ownership/`Drop`, polymorphism with traits and
  enums, and absence with `Option`. Do not translate OOP inheritance, `Manager`/`Factory` wrappers, or null checks.
- **Prefer modern stdlib idioms (when MSRV allows)**: `std::sync::LazyLock` (1.80+), `#[expect(..., reason = "...")]`
  (1.81+), `Option::is_some_and`, `let ... else`, and `#[unsafe(no_mangle)]` on Edition 2024.

---

## 1. Ownership, Borrowing, Getters & Allocations

### Rule 1: Borrowed Arguments & Borrow-First Getters (`2.1`)

- Prefer `&T` / `&mut T` over taking ownership; never `.clone()` solely to appease the borrow checker.
- Accept borrowed deref targets: `&str` over `String`/`&String`, `&[T]` over `Vec<T>`/`&Vec<T>`, `&Path` over
  `PathBuf`/`&PathBuf`, `&T` over `&Box<T>`.
- **Borrow-first getters**: Return `&str`, `Option<&str>` (via `.as_deref()`), or `&[T]` from getters rather than
  cloning owned `String`/`Vec` fields (avoids cloning large buffers such as base64 images on `.is_some()` checks).
- Pass small `Copy` types by value; never derive `Copy` on large or heap-backed structs.

### Rule 2: Zero Wasteful Allocations, Static Caching & Linear Loops (`2.2`)

- Chain iterators instead of collecting intermediate `Vec<T>` values; use lazy combinators (`unwrap_or_else`,
  `ok_or_else`, `or_else`) when fallbacks allocate or compute.
- **Static caching**: Compile `Regex::new(...)` and HTML/CSS `Selector::parse(...)` once inside `std::sync::LazyLock`
  rather than per call or inside loops.
- **Avoid O(n²) string loops**: Use `trim_start_matches('.')` instead of `while s.starts_with('.') { s.remove(0); }`;
  never allocate a `String` per character (`chars().map(|c| String::from(...))`)—use `String::with_capacity` or
  installed crates (`urlencoding`, `reqwest::RequestBuilder::query`).
- Prefer `format!` for one-off mixed assembly, `String::with_capacity` + `push_str` in hot loops, and `write!(buf, ...)`
  (`std::io::Write`) directly into `Vec<u8>` instead of temporary `format!` strings.

### Rule 3: Temporary Mutability & `mem::{take, replace}` (`2.14`, `2.7`)

- Restrict `mut` bindings to setup/sorting via a lexical block
  (`let items = { let mut v = load(); v.sort_unstable(); v };`).
- Extract owned values from `&mut` enum/struct fields with `std::mem::take`, `std::mem::replace`, or `Option::take`
  instead of `.clone()`.

### Rule 4: Scoped Variable Rebinding for `move` Closures (`2.11`)

- Rebind cloned handles inside a dedicated block (`let w = { let c = Arc::clone(&c); move || work(&c) };`) instead of
  polluting outer scopes with `*_clone` variables.

### Rule 5: RAII Guards & Destructor Finalisation (`3.1.4`, `2.6`)

- Bind cleanup, lock release, and in-progress set removal to `Drop` guards so finalisation executes across `?` early
  returns, panics, and async cancellations.
- Bind scope-exit guards to a named `_guard` (`let _guard = Guard;`), never bare `let _ = Guard;` (which drops
  immediately). **Never panic inside `Drop::drop`**.

### Rule 6: Concurrency Primitives & `unsafe` Containment (`3.3.3`)

- Use `Rc`/`RefCell` only single-threaded; use `Arc` + `Mutex`/`RwLock` across threads.
- Isolate `unsafe` blocks and raw pointers in the smallest private submodule that enforces all invariants and exposes a
  safe API. Pair every `unsafe` block with `// SAFETY:` and every `unsafe fn` with `# Safety` rustdoc.

### Rule 7: Struct Decomposition for Independent Borrowing (`3.3.1`)

- Split large structs whose `&mut self` methods conflict with simultaneous borrows into cohesive sub-structs so the
  borrow checker tracks disjoint fields (`&mut self.pool`, `&self.config`) without cloning.

---

## 2. Panic Safety, Error Integrity & Control Flow

### Rule 8: Zero Production Panics, Safe Slicing & Numeric Bounds

- **Zero `unwrap()`, `expect()`, `panic!()`, or `dbg!()` in production code** (enforced via Clippy + `clippy.toml` test
  exemptions). Never log huge payloads (base64 images, full SQL rows) or PII at `INFO`.
- **Never byte-slice `&str` directly (`&s[..n]`)**: Multi-byte UTF-8 characters panic at runtime. Use `.get(..n)`,
  `strip_prefix`, `strip_suffix`, or `split_once`.
- **Never index untrusted splits or strided slices**: Replace `split(':').collect()[0]` with `split_once(':')` and
  `samples[i + 1]` with `samples.chunks_exact(2)`.
- **Numeric & monetary safety**: Guard unsigned subtraction (`saturating_sub` or `NonZeroU32`), validate bounds before
  `f64 as i64` casts (which silently saturate to `i64::MAX`), and represent money as integer `Cents(i64)`, never `f64`.

### Rule 9: Typed Error Chains & Recovery (`2.15`)

- **Libraries (`lib.rs`)**: Define typed error enums with `thiserror` implementing `Display` + `std::error::Error`.
- **Binaries (`main.rs`, CLIs, services)**: Use `anyhow` / `eyre` with `.context("...")`.
- **Preserve error chains**: Propagate typed errors via `?` and `#[from]` / `#[source]`; never flatten typed errors with
  `.map_err(|e| ...(e.to_string()))` when a `From` conversion exists or should exist.
- **Never silently swallow failures**: Do not discard persistence/config errors (`let _ = File::create(...)`) or strip
  configured HTTP timeouts via `Client::builder()...build().unwrap_or_default()`.
- Replace `unreachable!()` after validation builders with direct typed error constructors
  (`AppError::validation_single`).
- **Return consumed argument on error (`2.15`)**: Embed owned inputs in `Err(SendError(value))` when callers may retry.

### Rule 10: Idiomatic Control Flow & `Option` Iteration (`2.10`)

- Prefer guard `let PATTERN = EXPR else { ... };` for early exits and `matches!` for boolean variant checks.
- Pass `Option<T>` directly to `.extend(opt)` or `.chain(opt)` instead of `if let Some(v) = opt { vec.push(v); }`.

---

## 3. Type-Driven API Design, Serde & Extensibility

### Rule 11: Strong Typing, Data-Carrying Enums & `#[must_use]` (`3.1.3`)

- **Newtypes (`3.1.3`)**: Wrap domain IDs and units (`UserId(i64)`, `Cents(i64)`) to prevent argument transposition.
- **Make illegal states unrepresentable**: Replace magic integer/string constants, boolean mode flags, and parallel
  optional fields (`status + error: Option<String>`, `payment_type + check: Option<Check>`) with data-carrying enums
  (`Status::Failed(String)`, `PaymentMethod::Check(Check)`) or Type-State (`PhantomData<State>`).
- **Annotate pure functions, builders, and value-returning helpers with `#[must_use]`**.
- **Replace long argument lists** (`clippy::too_many_arguments`) with a parameter struct or stateful `&mut self` struct.

### Rule 12: Constructors (`new`), `Default`, Builders & SemVer (`2.3`, `2.4`, `3.2.1`, `2.12`)

- Expose `pub fn new(...) -> Self` as the primary constructor and derive/implement `Default` when a sensible empty state
  exists (implement both when `new()` takes no arguments).
- Provide a `*Builder` for types with 4+ optional parameters or cross-field invariants.
- Protect public library types with `#[non_exhaustive]` and/or private fields when fields or variants may grow.

### Rule 13: Traits, Conversions & Dispatch Hierarchy (`2.8`, `3.1.5`, `3.3.4`)

- Implement standard traits eagerly (`Debug`, `Clone`, `PartialEq`, `Eq`, `Default`, `Hash`, `AsRef`).
- **`From` is infallible; `TryFrom` is fallible**: Never implement `From<T>` with `.unwrap()` or panicking parsers.
- **Dependency hierarchy (`M-DI-HIERARCHY`)**: Prefer concrete types over generics, and generics (`impl Trait`) over
  `dyn Trait`. For local branching within one function, bind `&dyn Trait` / `&mut dyn Trait` on the stack (`2.8`) before
  allocating `Box<dyn Trait>`.
- Inject interchangeable algorithms via Strategy traits/closures (`3.1.5`) and collapse repeated higher-order `Fn`
  bounds into a focused trait with a blanket `impl` (`3.3.4`).

### Rule 14: Serde Boundary Hardening

- Annotate inbound DTOs, filters, and config structs with `#[serde(deny_unknown_fields)]` so caller typos fail loudly
  instead of silently deserializing `Option<T>` as `None`.
- Do not derive `Deserialize` on response-only output DTOs.

---

## 4. Module Layout, Async/DB, Testing & Tooling

### Rule 15: Balanced Rust 2018+ Module & File Architecture

Consult [`references/module-architecture.md`](./references/module-architecture.md) when creating or refactoring modules:

- **Default to Rust 2018+ sibling modules (`foo.rs` + `foo/`, zero `mod.rs`)** unless `AGENTS.md` explicitly mandates
  `mod.rs`. Never mix both styles in the same directory.
- **Slice vertically by subsystem (`M-BALANCED-MODULES`)**: Avoid both 1,000+ LOC god files and Java-style
  1-struct-per-file DTO sprawl; split around ~400–600 LOC or >= 2 distinct responsibilities, and ban single-file
  subdirectories or empty speculative folders.
- **Anti-stuttering & minimal visibility**: Let module paths carry context (`wanted::Track`), default to private ->
  `pub(super)` -> `pub(crate)` -> `pub` facade only (never `pub` internal locks), keep module graphs acyclic, place
  cross-cutting OS helpers neutrally, and delete unmounted/dead `.rs` files.
- Keep `src/main.rs` thin over `src/lib.rs`, follow RFC 430 naming, and group imports (`std`/`core`, external,
  workspace, `crate::`/`super::`).

### Rule 16: Async Runtime Safety, Locks & SQLite Boundaries

Consult [`references/async-and-concurrency.md`](./references/async-and-concurrency.md) for any async or DB code:

- **Zero blocking I/O on Tokio workers**: Offload `std::fs`, `std::process::Command`, keyring/AppleScript, and heavy CPU
  work via `tokio::fs`, `tokio::process`, or `tokio::task::spawn_blocking` (never fall back to sync CPU work on the
  async thread on `JoinError`).
- **Never hold locks across `.await` or blocking I/O**: Clone `Arc`-backed handles (`SqlitePool`, `reqwest::Client`) and
  drop guards before awaiting; merge co-dependent fields into a single lock.
- **Handle `broadcast::RecvError::Lagged(n)`**: Log and `continue` in a `loop`—never
  `while let Ok(ev) = rx.recv().await`.
- Use `std::sync::Mutex` for short non-await locks, never wrap immutable `Arc<dyn Trait>` in a `Mutex`, and protect
  in-progress sets with RAII `Drop` guards.
- **SQLite discipline**: Never hold a write transaction open across disk I/O; always wrap check-then-mutate flows in a
  transaction; batch N+1 loops; use `SELECT EXISTS(SELECT 1 ...)` over `SELECT COUNT(*)`.

### Rule 17: Testing Hygiene

- **Zero assertion-less smoke tests**: Every test must assert concrete invariants or error cases (never
  `println!`-only).
- **Zero `#[cfg(test)]` pollution in production types**: Never add `#[cfg(test)]` fields to production structs or
  test-only `impl` blocks on production types—introduce a small seam trait and share fixtures in
  `#[cfg(test)] mod test_support`.
- Prefer deterministic async controls (`tokio::time::pause()`, channels/barriers) over `std::thread::sleep`.

### Rule 18: Rustdoc, Workspace Lints & Mandatory `mise.toml`

Consult [`references/lints-and-tooling.md`](./references/lints-and-tooling.md) for copy-pasteable templates:

- Document public items with `///` (`# Examples`, `# Errors`, `# Panics`, `# Safety`), using Easy Doc Initialization
  ([`references/patterns.md`](./references/patterns.md#12-easy-doc-initialization-213)) for heavy setup.
- Configure `[workspace.lints.rust]` (`unsafe_code = "forbid"`) and `[workspace.lints.clippy]` (`all`, `pedantic`,
  `unwrap_used = "deny"`, `expect_used = "deny"`, `panic = "deny"`, `dbg_macro = "deny"`, `await_holding_lock = "deny"`)
  paired with `clippy.toml` test exemptions (`allow-unwrap-in-tests = true`, etc.), and prefer
  `#[expect(lint, reason = "...")]` over `#[allow(...)]`.
- Profile release builds (`criterion`, `samply`, `flamegraph`, `DHAT`) before micro-optimizing; use `rayon` for CPU
  parallelism and `tokio` for async I/O.
- Define `lint` (with `CARGO_BUILD_WARNINGS = "deny"`), `format:check`, `format`, `test`, and `verify` in `mise.toml`,
  and execute **raw `mise run verify` without `rtk`** during SDLC Stage 4 verification.

---

## 5. Pre-Commit & Review Quality Checklist

- [ ] **Lints & Verification**: `[workspace.lints]` + `clippy.toml` configured (`deny` on prod panics/locks/dbg with
      test exemptions); passes raw `mise run verify` (`cargo fmt --check`, `cargo clippy -- -D warnings`, `cargo test`)
      with zero warnings.
- [ ] **Panic & Numeric Safety**: Zero production `unwrap`/`expect`/`dbg!`, no raw `&s[..n]` UTF-8 slicing, no panicking
      `From`, bounded numeric casts, integer money (`Cents(i64)`).
- [ ] **Ownership & Allocations**: Borrowed args and getters (`Option<&str>`), `LazyLock` for regex/selectors,
      `mem::take` instead of borrow-checker `.clone()`, no O(n²) string loops.
- [ ] **Async & DB**: Zero blocking I/O on async workers, no locks across `.await`, `broadcast` handles `Lagged`,
      SQLite transactions exclude disk I/O and cover check-then-mutate flows.
- [ ] **Errors, Types & Serde**: Typed `thiserror`/`anyhow` chains preserved (no `e.to_string()` flattening),
      data-carrying enums/Newtypes, `#[must_use]` on pure functions, `#[serde(deny_unknown_fields)]` on inputs.
- [ ] **Modules & Tests**: Rust 2018+ `foo.rs` + `foo/` layout, balanced module sizes, minimal visibility
      (`pub(crate)`), acyclic imports, zero dead files, real assertions in all tests, and zero `#[cfg(test)]` fields in
      prod structs.
