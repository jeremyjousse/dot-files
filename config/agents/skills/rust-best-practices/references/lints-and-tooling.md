# Rust Lints, Formatting & Tooling Baseline

Companion reference for [`rust-best-practices`](../SKILL.md), providing a production-grade compiler, Clippy, formatter,
and CI baseline so anti-patterns fail fast at compile time rather than in code review.

---

## 1. Workspace Lints (`Cargo.toml`)

Define lints once at the workspace root and inherit them in every member crate so no crate silently drifts without
linting.

### Root `Cargo.toml`

```toml
[workspace.lints.rust]
unsafe_code = "forbid"
missing_debug_implementations = "warn"
# Enable in library crates to catch overly broad visibility:
# unreachable_pub = "warn"

[workspace.lints.clippy]
all = { level = "warn", priority = -1 }
pedantic = { level = "warn", priority = -1 }

# Production safety & anti-slop guardrails (tests exempted via clippy.toml)
unwrap_used = "deny"
expect_used = "deny"
panic = "deny"
dbg_macro = "deny"
await_holding_lock = "deny"
todo = "warn"
unimplemented = "warn"
print_stdout = "warn"
print_stderr = "warn"
large_futures = "warn"

# Pragmatic pedantic relaxations (trim further per project needs)
module_name_repetitions = "allow"
missing_errors_doc = "allow"
missing_panics_doc = "allow"
```

*(For single-crate repositories without `[workspace]`, place the same tables under `[lints.rust]` and
`[lints.clippy]`.)*

### Member `Cargo.toml`

Every workspace member crate must inherit the root policy:

```toml
[lints]
workspace = true
```

---

## 2. `clippy.toml` (Production Strictness + Ergonomic Tests)

Pair `unwrap_used = "deny"` / `expect_used = "deny"` with a root `clippy.toml` so shipping code stays panic-free while
unit and integration tests remain concise:

```toml
allow-unwrap-in-tests = true
allow-expect-in-tests = true
allow-panic-in-tests = true
allow-dbg-in-tests = true
too-many-arguments-threshold = 7
cognitive-complexity-threshold = 25
```

---

## 3. `rustfmt.toml` (Minimal Stable Baseline)

Keep formatting deterministic across editors and CI without relying on nightly-only options:

```toml
edition = "2024"
max_width = 100
use_field_init_shorthand = true
use_try_shorthand = true
```

---

## 4. Prefer `#[expect(...)]` Over `#[allow(...)]` (Rust 1.81+)

Always prefer `#[expect(lint, reason = "...")]` when an exception is genuinely justified:

- If a later refactor removes the trigger, `rustc` warns (`unfulfilled_lint_expectations`) so stale suppressions are
  cleaned up automatically instead of rotting forever.
- Requiring `reason = "..."` documents why the trade-off is safe.

```rust
#[expect(
    clippy::cast_possible_truncation,
    reason = "amount_cents is validated against MAX_AMOUNT_CENTS before conversion"
)]
let cents = rounded as i64;
```

- **Never** silence `clippy::too_many_arguments` with `#[allow]` on functions taking 8–15 arguments—introduce a
  parameter struct or stateful type with `&mut self`.

---

## 5. Mandatory `mise.toml` Verification Tasks (SDLC Stage 4)

Define unified verification tasks in `mise.toml` and execute **raw `mise run verify` without `rtk`** during Stage 4
verification so Clippy warnings, Cargo manifest warnings, and exit-0 diagnostics are never truncated:

```toml
[tasks.lint]
description = "Lint Rust code with clippy and deny Cargo manifest warnings"
env = { CARGO_BUILD_WARNINGS = "deny" }
run = "cargo clippy --workspace --all-targets --all-features -- -D warnings"

[tasks."format:check"]
description = "Check Rust formatting"
run = "cargo fmt --all --check"

[tasks.format]
description = "Format Rust code"
run = "cargo fmt --all"

[tasks.test]
description = "Run Rust test suite"
run = "cargo test --workspace"

[tasks.verify]
description = "Run all verification checks (lint, format:check, test)"
depends = ["lint", "format:check", "test"]
```

---

## 6. Recommended CI & Maintenance Tools

| Tool | Purpose | Typical Command |
| --- | --- | --- |
| `cargo-nextest` | Faster, process-isolated test execution with clear summaries | `cargo nextest run --workspace` |
| `cargo-deny` | Enforce license policy, duplicate-version rules, and advisories | `cargo deny check` |
| `cargo-audit` | Scan `Cargo.lock` against the RustSec advisory database | `cargo audit` |
| `cargo-semver-checks` | Detect accidental SemVer breaks in public library APIs | `cargo semver-checks` |
| `cargo-machete` | Detect unused dependencies declared in `Cargo.toml` | `cargo machete` |
| `miri` (nightly) | Detect UB, aliasing violations, and leaks in `unsafe` code | `cargo +nightly miri test` |
