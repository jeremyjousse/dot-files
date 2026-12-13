---
name: rust-senior-review
description: Use when reviewing Rust PRs or diffs to catch critical anti-slop/correctness blockers (Pass 1) and surface the highest-priority un-adopted pattern from rust-best-practices (Pass 2), then record adopted patterns in AGENTS.md.
---

# Rust Senior Pattern Review Skill

Perform a structured two-pass senior Rust review on Pull Request or working-tree changes:

- **Pass 1 — Anti-Slop & Correctness Blockers**: Always flag high-risk production bugs or AI-generated anti-patterns
  introduced in the diff, even if other files in the repository already follow better practices.
- **Pass 2 — Highest-Priority Un-Adopted Pattern**: Surface the **first (highest-priority) idiom or design pattern**
  from [`rust-best-practices`](../rust-best-practices/SKILL.md) that directly improves the modified code and is
  **not yet adopted in the target codebase**, then synchronize `AGENTS.md` once implemented.

---

## Core Guardrails & SDLC Rules

1. **Proposal & Rationale Confirmation Gate (MANDATORY)**:
   - **NEVER** modify code, edit `AGENTS.md`, stage changes, or create commits without explicit user confirmation.
   - Present the Pass 1 blocker assessment (if any) and Pass 2 pattern proposal with an explicit **Rationale** and
     **Proposed Action**, then **STOP AND WAIT** for human approval.
2. **Mandatory `AGENTS.md` Sync on Pattern Adoption**:
   - Whenever the user approves and a Pass 2 pattern is implemented in the target repository, **always update
     `AGENTS.md`** in that repository root to record the newly adopted pattern as an established convention.
3. **Commit Approval & Raw Verification Rule (SDLC Stage 4 — MANDATORY)**:
   - **NEVER** commit directly or automatically after applying fixes or updating `AGENTS.md`.
   - Execute verification using **raw `mise run verify` without `rtk`** (or raw
     `cargo clippy --workspace --all-targets --all-features -- -D warnings`, `cargo fmt --all --check`, and
     `cargo test --workspace` if `mise.toml` is absent) so warnings and exit-0 diagnostics are never masked.
   - Present `rtk git status` + changed files, propose a multi-line Conventional Commit message
     (`refactor(<scope>): ...` or `fix(<scope>): ...`), and wait for explicit user approval before running `git commit`.
4. **YAGNI Floor on Pass 2**:
   - Report **at most one** un-adopted pattern in Pass 2—the first catalog entry relevant to the diff and absent from
     both `AGENTS.md` and existing `*.rs` files.
   - Never force a pattern onto trivial code where plain Rust is clearer; every recommendation must eliminate a concrete
     allocation, `.clone()`, borrow-checker workaround, `unsafe` exposure, error-handling gap, or API hazard.
5. **Command Routing**:
   - Route inspection commands (`rtk gh pr diff`, `rtk git diff`, `rtk git status`, `rtk rg`) through `rtk`.
   - Run **verification commands (`mise run verify`, `cargo clippy`, `cargo fmt --check`, `cargo test`) raw without
     `rtk`**.

---

## Review & Adoption Workflow

Execute these six steps in strict sequence:

### 0. Context & Edition Gate (MANDATORY)

Before judging any diff hunk:

1. **Inspect `Cargo.toml`** (workspace root and affected member crate) to record:
   - Rust `edition` (`2018`, `2021`, `2024`) and `rust-version` (MSRV), so recommendations stay compatible (e.g.,
     `LazyLock` requires Rust 1.80+, `#[expect]` requires Rust 1.81+, `#[unsafe(no_mangle)]` on Edition 2024).
   - Existing `[workspace.lints]` / `[lints]`, `clippy.toml`, and `rustfmt.toml`.
2. **Read `AGENTS.md`** in the target repository root (plus linked Rust convention docs) to extract adopted patterns,
   error crates, module style overrides (e.g., explicit `mod.rs` opt-in), and architectural constraints.
3. **Read full enclosing items**: Always inspect the full enclosing function, struct, `impl`, or module around modified
   lines—never diagnose solely from an isolated diff hunk.

### 1. Inspect Modified Rust Code (PR or Diff)

- If a PR number or URL is provided:

  ```bash
  rtk gh pr diff <pr-number-or-url>
  ```

- If reviewing the current branch PR or local working tree:

  ```bash
  rtk gh pr diff          # or: rtk git diff / rtk git diff main...HEAD -- '*.rs'
  ```

- Focus on added or modified hunks in `*.rs` and `Cargo.toml`. If no Rust files changed, stop and report that no Rust
  changes are present.

### 2. Pass 1 — Scan Diff for Anti-Slop & Correctness Blockers

Inspect modified/added Rust code against these critical failure classes (grounded in
[`references/anti-patterns.md`](../rust-best-practices/references/anti-patterns.md) and
[`references/async-and-concurrency.md`](../rust-best-practices/references/async-and-concurrency.md)). Report **every**
blocker introduced by the diff regardless of whether other files in the repository already avoid it:

1. **UTF-8 & Indexing Panics**: Raw byte slicing on `&str` (`&s[..n]`, `&s[n..]`), indexing untrusted splits
   (`split(...).collect()[0]`), `slice[i + 1]` striding, unguarded `page - 1` subtraction, or unbounded `f64 as i64`.
2. **Panicking Conversions & Debug Leftovers**: `impl From<T>` calling `.unwrap()` / panicking parsers (must be
   `TryFrom`), production `.unwrap()` / `.expect()` / `dbg!()`, or `INFO` logs dumping large payloads/PII.
3. **Blocking Async Workers**: Synchronous `std::fs::*`, `std::process::Command::status()`, keyring/AppleScript IPC, or
   CPU-heavy decoding inside `async fn` (including sync fallback on `spawn_blocking` `JoinError`).
4. **Lock & Channel Hazards**: Holding any lock guard across `.await` or blocking I/O, split locks for co-dependent
   state, `while let Ok(ev) = broadcast_rx.recv().await` (dies permanently on `RecvError::Lagged`), or manual
   `HashSet::remove` cleanup without an RAII `Drop` guard.
5. **SQLite Transaction Hazards**: Holding a write transaction across disk I/O or performing check-then-mutate outside a
   transaction (TOCTOU).
6. **Destroyed or Swallowed Errors**: `.map_err(|e| ...(e.to_string()))` bypassing an existing `From` / `thiserror`
   chain, `let _ = ...` ignoring critical persistence errors, or `Client::builder()...build().unwrap_or_default()`.
7. **Test Integrity Violations**: Assertion-less smoke tests (`println!`-only), `#[cfg(test)]` fields injected into
   production structs, or test-only trait `impl`s on production types.
8. **Severe File/Module Chaos**: Unmounted dead `.rs` files, 100%-commented legacy files, circular module imports,
   empty speculative `mod.rs` folders, or single-file subdirectories mixed inconsistently with sibling modules.

### 3. Pass 2 — Walk the Ordered Pattern Catalog (`#1` -> `#34`)

Traverse the catalog below in strict numerical priority order (`#1` first, `#34` last):

1. **Check Relevance to Modified Code**: Does an added or modified item in the diff match the pattern's **Diff Signal**
   with a genuine clarity, safety, or performance gain? If **No**, advance immediately without codebase searches.
2. **Verify Absence in `AGENTS.md` and Codebase**: When relevant:
   - Check whether `AGENTS.md` already lists the pattern as adopted or explicitly excluded.
   - Run the catalog's **Codebase Check** (`rtk rg`) across existing `*.rs` files (excluding newly added diff lines).
   - If already documented in `AGENTS.md` **or** implemented in existing `*.rs` files, record it as adopted and
     continue.
3. **Select First Un-Adopted Match & Stop**: Stop at the **first** un-adopted match and consult the linked reference in
   `../rust-best-practices/` to ground edge cases and trade-offs.

### 4. Present Proposal, Rationale & Await User Confirmation (MANDATORY)

Present Pass 1 blockers (if any) and Pass 2 pattern proposal using the **Required Output Format** below, and prompt the
user for explicit confirmation.

**STOP AND WAIT**: Do NOT modify code, edit `AGENTS.md`, or create commits until the user confirms.

### 5. Implement Approved Changes, Sync `AGENTS.md` & Verify (After Confirmation)

Once the user approves:

1. **Refactor Target Code**: Fix confirmed Pass 1 blockers and/or apply the approved Pass 2 pattern, preserving caller
   contracts and adding targeted tests where non-trivial invariants changed.
2. **Update `AGENTS.md` (Mandatory for Pass 2)**:
   - Open `AGENTS.md` in the target repository root (create if missing).
   - Append a concise, deduplicated entry under the existing Rust conventions section (or add
     `## Adopted Rust Patterns`): `- **<Pattern Name>** (<Ref>): <1-line usage rule in this codebase>.`
3. **Run Local Quality Verification (Stage 4 — Raw Without `rtk`)**:
   - Run `mise run verify` (without `rtk`), or raw
     `cargo clippy --workspace --all-targets --all-features -- -D warnings`, `cargo fmt --all --check`, and
     `cargo test --workspace` if `mise.toml` is absent.
4. **Propose Conventional Commit & Await Human Approval (Stage 4 Commit Gate)**:
   - Run `rtk git status`, list changed files, propose a ready-to-run `git commit -F - <<'EOF'` Conventional Commit
     message (with semver impact and without AI `Co-authored-by` trailers), and **wait for explicit user approval**.

---

## Ordered Pattern Catalog (Priority `#1` -> `#34`)

### Tier 1: Safety, Ownership, Allocations & Runtime Discipline

1. **Workspace Clippy/Rust Lints & `#[expect]`** (Rule 18 /
   [`lints-and-tooling.md`](../rust-best-practices/references/lints-and-tooling.md))
   - **Diff Signal**: Diff touches `Cargo.toml` or adds `#[allow(clippy::...)]` while the repo lacks `[workspace.lints]`
     / `[lints]` (`pedantic` + `unwrap_used`/`expect_used`/`panic`/`dbg_macro`/`await_holding_lock` denied) +
     `clippy.toml` test exemptions, or uses `#[allow]` instead of `#[expect(..., reason = "...")]`.
   - **Codebase Check**: Check `AGENTS.md`, `Cargo.toml`, and `clippy.toml`;
     `rtk rg '\[workspace\.lints|\[lints\.clippy|#\[expect\(' -g '*.toml' -g '*.rs'`
2. **Borrowed Arguments & Borrow-First Getters** (`2.1` / Rule 1)
   - **Diff Signal**: Parameters take `&String`, `&Vec<T>`, `&PathBuf`, `&Box<T>`, or getters return cloned `String` /
     `Option<String>` instead of `&str` / `Option<&str>` (`.as_deref()`).
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'fn \w+\([^)]*(&str|&\[[^\]]+\]|&Path\b)' -g '*.rs'` (borrowed args)
     and `rtk rg '->\s*Option<&str>|\.as_deref\(\)' -g '*.rs'` (borrowed getters).
3. **`std::sync::LazyLock` for Static Regexes & Parsers** (Rule 2 /
   [`anti-patterns.md`](../rust-best-practices/references/anti-patterns.md))
   - **Diff Signal**: `Regex::new(...)` or `Selector::parse(...)` is compiled inside a function or loop instead of
     cached in a `static LazyLock<...>`.
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'LazyLock<' -g '*.rs'`
4. **Async Blocking Isolation & Lock Scoping** (Rule 16 /
   [`async-and-concurrency.md`](../rust-best-practices/references/async-and-concurrency.md))
   - **Diff Signal**: `async fn` runs blocking `std::fs`/`Command`/CPU work directly, holds a lock guard across
     `.await`, or splits co-dependent state across two `RwLock`s.
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'spawn_blocking|tokio::(fs|process)::' -g '*.rs'`
5. **`mem::{take, replace}` in Mutated Enums/Structs** (`2.7` / Rule 3)
   - **Diff Signal**: Mutating `&mut Enum` / `&mut Struct` clones owned fields or uses dummy `Option` swaps instead of
     `mem::take` / `mem::replace`.
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'mem::(take|replace)\b' -g '*.rs'`
6. **Temporary Mutability** (`2.14` / Rule 3)
   - **Diff Signal**: `let mut x` is mutated only during initialization/sorting and remains mutable across the rest of
     the function.
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg -U -P 'let \w+\s*=\s*\{\s*let mut |let (\w+)\s*=\s*\1;' -g '*.rs'`
7. **Struct Decomposition for Independent Borrowing** (`3.3.1` / Rule 7)
   - **Diff Signal**: Methods on a large struct clone fields because `&mut self` blocks disjoint field borrows.
   - **Codebase Check**: Check `AGENTS.md`; inspect parent structs in `src/` for composed sub-state structs.
8. **Contain Unsafety in Small Modules** (`3.3.3` / Rule 6)
   - **Diff Signal**: `unsafe` blocks or raw pointers sit inside a broad module alongside safe logic that can mutate
     private fields.
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg '\bunsafe\b' -g '*.rs'` and verify module containment.
9. **RAII Guards & Destructor Finalisation** (`3.1.4`, `2.6` / Rule 5)
   - **Diff Signal**: Cleanup, lock release, or `in_progress.remove(&id)` is duplicated across returns instead of bound
     to a `Drop` guard.
   - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'impl(<[^>]+>)?\s+Drop\s+for\b' -g '*.rs'`

### Tier 2: Error Handling, Control Flow & Allocations

10. **Typed Error Strategy (`thiserror` / `anyhow`)** (Rules 8–9)
    - **Diff Signal**: Production code uses `String` errors, `Box<dyn Error>`, or `AppError` lacking `Display`/`Error`
      instead of `thiserror` (libs) or `anyhow::Context` (bins).
    - **Codebase Check**: Check `AGENTS.md` and `Cargo.toml`;
      `rtk rg 'thiserror::Error|anyhow::(Context|Result)' -g '*.rs'`
11. **Guard `let ... else` Control Flow** (Rule 10)
    - **Diff Signal**: Deeply nested `match` / `if let` blocks exist solely to unwrap `Some`/`Ok` and diverge on
      failure.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '\blet\s+.+\s*=\s*.+\s+else\s*\{' -g '*.rs'`
12. **Return Consumed Argument on Error** (`2.15` / Rule 9)
    - **Diff Signal**: Fallible function consumes an owned value and drops it on `Err`, forcing callers to `.clone()`
      before retrying.
    - **Codebase Check**: Check `AGENTS.md`; inspect custom error types and `into_inner` recovery methods in `*.rs`.
13. **Iterating over `Option`** (`2.10` / Rule 10)
    - **Diff Signal**: `if let Some(x) = opt { vec.push(x); }` replaces `.extend(opt)` or `.chain(opt)`.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '\.(extend|chain)\(' -g '*.rs'`
14. **Lazy Combinators & Iterator Pipelines** (Rule 2)
    - **Diff Signal**: Eager `.unwrap_or(alloc())` / `.ok_or(format!(...))` or intermediate `.collect::<Vec<_>>()`
      immediately re-iterated.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '\.(unwrap_or_else|ok_or_else|or_else)\(' -g '*.rs'`
15. **String & Buffer Assembly (`format!` / `with_capacity` / `write!`)** (`2.2` / Rule 2)
    - **Diff Signal**: Chained `+` builds a one-off string, `format!` allocates inside a tight loop, or temporary
      `format!` strings are pushed as bytes into `Vec<u8>` instead of `write!`.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'String::with_capacity\b|write!\(' -g '*.rs'`
16. **Scoped Variable Rebinding for `move` Closures** (`2.11` / Rule 4)
    - **Diff Signal**: Outer scope defines `*_clone` temporaries before `move || ...` instead of rebinding inside a
      block.
    - **Codebase Check**: Check `AGENTS.md`;
      `rtk rg -U '\{\s*let \w+\s*=\s*(\w+\.clone\(\)|Arc::clone|Rc::clone)[\s\S]{0,160}move\s*\|' -g '*.rs'`

### Tier 3: Type System, Serde, Module Architecture & API Extensibility

17. **Newtype Pattern** (`3.1.3` / Rule 11)
    - **Diff Signal**: Adjacent bare primitives (`user_id: i64, patient_id: i64`, `amount: f64`, raw `String` IDs) risk
      transposition or float-money drift.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '(pub\s+)?struct\s+\w+\((pub(\([^)]+\))?\s+)?\w+\);' -g '*.rs'`
18. **Data-Carrying Domain Enums & Type-State** (Rule 11)
    - **Diff Signal**: Magic integer/string constants, boolean mode flags, or parallel optional fields (`status +
      error: Option<String>`, `payment_type + check: Option<Check>`) allow illegal states.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'PhantomData<' -g '*.rs'` or inspect domain enums carrying state
      payloads.
19. **Serde Boundary Hardening (`deny_unknown_fields`)** (Rule 14 /
    [`anti-patterns.md`](../rust-best-practices/references/anti-patterns.md))
    - **Diff Signal**: Inbound DTOs, filters, or config structs derive `Deserialize` without
      `#[serde(deny_unknown_fields)]`, or output-only response views needlessly derive `Deserialize`.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'deny_unknown_fields' -g '*.rs'`
20. **`#[must_use]` on Pure Functions & Constructors** (Rule 11)
    - **Diff Signal**: Pure helpers, validators, calculators, or builder-style `with_*` methods lack `#[must_use]`.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '#\[must_use' -g '*.rs'`
21. **Balanced Rust 2018+ Module Architecture** (Rule 15 /
    [`module-architecture.md`](../rust-best-practices/references/module-architecture.md))
    - **Diff Signal**: Diff adds legacy `mod.rs` files (when `AGENTS.md` does not opt into `mod.rs`), grows a god file
      beyond ~600 LOC, splits 1 struct per DTO file, or leaks internal fields as `pub` instead of `pub(crate)`.
    - **Codebase Check**: Check `AGENTS.md`; inspect `src/` for `foo.rs` + `foo/` sibling layout and `pub(crate)` usage
      (`rtk rg 'pub\(crate\)' -g '*.rs'`).
22. **Constructors (`new`) & `Default` Trait** (`2.3`, `2.4` / Rule 12)
    - **Diff Signal**: Ad-hoc factory names (`create`, `make`) or repeated struct literals without `new` and `Default`.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '#\[derive\([^)]*Default|impl\s+Default\s+for\b' -g '*.rs'`
23. **Builder Pattern & Parameter Structs** (`3.2.1` / Rules 11–12)
    - **Diff Signal**: Constructors/functions take 4+ optional parameters or suppress `clippy::too_many_arguments`.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'struct\s+\w+Builder\b|derive\([^)]*Builder' -g '*.rs'`
24. **`#[non_exhaustive]` & Private Fields for Extensibility** (`2.12` / Rule 12)
    - **Diff Signal**: Public library structs/enums expose all fields/variants without `#[non_exhaustive]` or a private
      field.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '#\[non_exhaustive\]' -g '*.rs'`
25. **Standard Conversion Traits (`From`, `TryFrom`, `AsRef`)** (Rule 13)
    - **Diff Signal**: Custom `from_*`, `to_*`, or `as_*` helpers duplicate `From<T>`, `TryFrom<T>`, or `AsRef<T>`.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'impl(<[^>]+>)?\s+(From|TryFrom|AsRef)<' -g '*.rs'`
26. **On-Stack Dynamic Dispatch** (`2.8` / Rule 13)
    - **Diff Signal**: Local conditional branching allocates `Box<dyn Trait>` where `&dyn Trait` / `&mut dyn Trait`
      works on the stack.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg ':\s*&(mut\s+)?dyn\s+\w+' -g '*.rs'`
27. **Strategy / Policy Pattern** (`3.1.5` / Rule 13)
    - **Diff Signal**: Core workflow hardcodes growing `match` branches for interchangeable algorithms instead of
      accepting a policy trait or closure.
    - **Codebase Check**: Check `AGENTS.md`; inspect generic policy trait parameters in `src/`.
28. **Custom Traits to Avoid Complex Type Bounds** (`3.3.4` / Rule 13)
    - **Diff Signal**: Complex `Fn` / `FnMut` bounds repeat across types and `impl` blocks instead of a custom trait
      with a blanket `impl`.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'impl<[^>]*Fn(Mut|Once)?\(' -g '*.rs'`

### Tier 4: Specialized Structural, AST & FFI Patterns ([`references/patterns.md`](../rust-best-practices/references/patterns.md))

29. **Collections Are Smart Pointers (`Deref`)** (`2.5` / Ref `1.1`)
    - **Diff Signal**: Custom owning buffer manually forwards slice methods instead of `Deref<Target = [T]>` (never
      suggest `Deref` for OOP struct inheritance).
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'impl(<[^>]+>)?\s+Deref\s+for\b' -g '*.rs'`
30. **Easy Doc Initialization** (`2.13` / Ref `1.2`)
    - **Diff Signal**: Public methods on complex structs skip `/// # Examples` or repeat heavy setup boilerplate instead
      of `# fn helper(...)`.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg '///\s*#\s*fn\s+\w+\(' -g '*.rs'`
31. **Prefer Small Crates** (`3.3.2` / Ref `2.1`)
    - **Diff Signal**: Diff adds a large, reusable subsystem with independent dependencies into a monolithic crate.
    - **Codebase Check**: Check `AGENTS.md` and root `Cargo.toml` for `[workspace]`.
32. **Visitor / Fold** (`3.1.6`, `3.2.2` / Ref `3.1`–`3.2`)
    - **Diff Signal**: Recursive AST/tree passes tangle traversal with inspection (`Visitor`) or rewriting (`Folder`).
    - **Codebase Check**: Check `AGENTS.md`;
      `rtk rg 'trait\s+\w*(Visitor|Folder)\b|fn\s+(visit|walk|fold)_\w+' -g '*.rs'`
33. **Command / Interpreter** (`3.1.1`, `3.1.2` / Ref `3.3`–`3.4`)
    - **Diff Signal**: Action sequences need undo/rollback/queueing (`Command`), or repetitive rules warrant a small AST
      evaluator or `macro_rules!` DSL (`Interpreter`).
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'fn\s+(undo|rollback)\b|macro_rules!' -g '*.rs'`
34. **FFI Idioms & Wrappers** (`2.9`, `3.4` / Ref `4.1`–`4.5`)
    - **Diff Signal**: `extern "C"` code risks dangling `CString::new(...)?.as_ptr()`, leaks panics, or exports raw
      borrowed iterators.
    - **Codebase Check**: Check `AGENTS.md`; `rtk rg 'extern\s+"C"|CStr::from_ptr|CString::new' -g '*.rs'`

---

## Required Output Format

### Case A: Blockers and/or Un-Adopted Pattern Found

````markdown
## Rust Senior Pattern Review

- **Crate Context**: `edition = "<2021|2024>"`, `rust-version = "<msrv or unset>"`, lints = `<summary>`

### Pass 1: Anti-Slop & Correctness Blockers
- <`None detected in modified Rust hunks.` OR concise bullet list of `<file>:<line>` — `<blocker class>`: `<concrete fix>`>

### Pass 2: Pattern Adoption Proposal
- **Recommended Pattern**: `<Pattern Name>` (Catalog `#<Rank>` — `<Ref>`) *(or `None — all applicable patterns already adopted / YAGNI`)*
- **Target Location**: `<file_path>:<line_number>`
- **Codebase Adoption Check**:
  - `AGENTS.md`: <Not listed / Checked summary>
  - Existing `*.rs` search: `<rtk rg query summary>` -> 0 prior occurrences in codebase
  - Skipped higher-priority candidates: <None, or `#Rank Name (already in codebase / AGENTS.md)`>
- **Rationale**:
  - **Problem in Diff**: <Concrete risk, needless allocation/clone, borrow-checker workaround, or API hazard.>
  - **Why This Pattern**: <Why this idiom fits, passes YAGNI, and what trade-off applies.>
- **Proposed Action**:
  1. **Code Refactoring** (`<file_path>:<line_number>`):
     **Current**:
     ```rust
     // <concise excerpt from diff>
     ```
     **Proposed (`<Pattern Name>`)**:
     ```rust
     // <idiomatic refactored implementation>
     ```
  2. **`AGENTS.md` Update** (`## Adopted Rust Patterns` or existing Rust conventions section):
     ```markdown
     - **<Pattern Name>** (<Ref>): <1-line usage rule in this codebase>.
     ```

### User Confirmation Gate
> *"Please review the Pass 1 blockers and Pass 2 pattern proposal above. Confirm which changes you approve implementing (and syncing into `AGENTS.md`), or specify any adjustments."*
````

### Case B: Clean Diff (No Blockers & No Missing Pattern)

````markdown
## Rust Senior Pattern Review

- **Crate Context**: `edition = "<2021|2024>"`, `rust-version = "<msrv or unset>"`, lints = `<summary>`
- **Pass 1 (Anti-Slop Blockers)**: None detected
- **Pass 2 (Pattern Adoption)**: No un-adopted pattern recommended
- **Rationale**: <Technical justification listing matched established patterns in `AGENTS.md`/codebase or explaining why remaining catalog patterns violate YAGNI.>
````
