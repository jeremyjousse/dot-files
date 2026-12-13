# Rust Best Practices — Sources & Human Learning Guide

External reference library and study path behind [`SKILL.md`](./SKILL.md) and its companion guides in
[`references/`](./references/).

---

## Skill Structure

| File | Audience / When to Read |
| --- | --- |
| [`SKILL.md`](./SKILL.md) | Core write-time ruleset and checklist (Rust Edition 2024). |
| [`references/module-architecture.md`](./references/module-architecture.md) | Designing crates, folders, and Rust 2018+ modules without god files or Java-style micro-file sprawl. |
| [`references/async-and-concurrency.md`](./references/async-and-concurrency.md) | Tokio runtime safety, lock scoping, `broadcast` channels, cancellation safety, and SQLite transactions. |
| [`references/lints-and-tooling.md`](./references/lints-and-tooling.md) | Copy-pasteable `[workspace.lints]`, `clippy.toml`, `rustfmt.toml`, `#[expect]`, `mise.toml`, and CI tools. |
| [`references/anti-patterns.md`](./references/anti-patterns.md) | Bad/Good catalog of recurring production and AI-generated Rust pitfalls. |
| [`references/patterns.md`](./references/patterns.md) | Specialized owning containers (`Deref`), doc-test helpers, AST Visitor/Fold, Command/Interpreter, and FFI. |

---

## Recommended Human Learning Path

1. **Idiomatic Mindset**: Read *Effective Rust* (Items 1–18: types, `Option`/`Result`, traits, borrowing, avoiding
   panics) alongside [`references/anti-patterns.md`](./references/anti-patterns.md).
2. **Design & Scale**: Study the *Microsoft Pragmatic Rust Guidelines* (`M-BALANCED-MODULES`, `M-DI-HIERARCHY`,
   `M-APP-ERROR`) and the *Google Rust Style Guide* alongside
   [`references/module-architecture.md`](./references/module-architecture.md).
3. **Production Hardening**: Read Corrode's production articles (*Make Illegal States Unrepresentable*, *Don't Unwrap
   Options*, *Pedantic Clippy*) and adopt [`references/lints-and-tooling.md`](./references/lints-and-tooling.md).
4. **Concurrency & Performance**: Work through *Google Comprehensive Rust* (Concurrency/Async track), *The Rust
   Performance Book*, *Rust for Rustaceans*, and *Rust Atomics and Locks*.

---

## Canonical Rust Guides & Books

| Category | Resource | Link | Key Contribution |
| --- | --- | --- | --- |
| **Industry / LLM** | **Microsoft Pragmatic Rust Guidelines** | [Website](https://microsoft.github.io/rust-guidelines/) · [Repo](https://github.com/microsoft/rust-guidelines) · [Agents Edition](https://microsoft.github.io/rust-guidelines/agents/index.html) | Production `M-*` rules (`M-BALANCED-MODULES`, `M-DI-HIERARCHY`, `M-APP-ERROR`, `M-AVOID-WRAPPERS`) with LLM-ready condensations. |
| **Style Guide** | **Google Rust Style Guide** | [Guide](https://google.github.io/styleguide/rustguide.html) | API design, naming, visibility, imports, comments, and cross-codebase consistency. |
| **Official Checklist** | **Rust API Guidelines** | [Book](https://rust-lang.github.io/api-guidelines/) | Canonical `C-*` checklist for traits, conversions, `Debug`/`Send`/`Sync`, and SemVer future-proofing. |
| **Patterns** | **Rust Design Patterns** | [Book](https://rust-unofficial.github.io/patterns/) | Idioms (`2.x`), design patterns (`3.x`), and anti-patterns (`Deref` polymorphism, borrow-checker `.clone()`). |
| **Book (Free)** | **Effective Rust** (David Drysdale) | [Online Book](https://www.lurklurk.org/effective-rust/) | 35 actionable items bridging basic syntax to idiomatic Rust types, traits, errors, and dependencies. |
| **Performance** | **The Rust Performance Book** (Nicholas Nethercote) | [Online Book](https://nnethercote.github.io/perf-book/) | Allocations, type sizes, hashing, iterators, compile times, and profiling (`samply`, `DHAT`, `cargo-llvm-lines`). |
| **Production Blog** | **Corrode Rust Consulting** (Matthias Endler) | [Idiomatic Resources](https://corrode.dev/blog/idiomatic-rust-resources) · [Long-Term Maintenance](https://corrode.dev/blog/long-term-rust-maintenance) | Practical production essays on illegal states, defensive Rust, data races vs. race conditions, and pedantic Clippy. |
| **Security** | **Secure Rust Guidelines (ANSSI)** | [Guide](https://anssi-fr.github.io/rust-guide/) | Memory safety boundaries, numeric casts, secret hygiene, and hardened build/Cargo defaults. |
| **Course** | **Google Comprehensive Rust** | [Course](https://google.github.io/comprehensive-rust/) | Structured curriculum with dedicated Concurrency/Async and FFI/bare-metal tracks. |
| **Senior Books** | *Rust for Rustaceans* (Jon Gjengset) · *Rust Atomics and Locks* (Mara Bos) · *100 Exercises to Learn Rust* (Luca Palmieri) | [Rust for Rustaceans](https://rust-for-rustaceans.com/) · [Atomics & Locks](https://marabos.nl/atomics/) · [100 Exercises](https://rust-exercises.com/) | Deep mastery of traits/lifetimes, low-level concurrency/memory ordering, and hands-on idiomatic practice. |

---

## Reference Rust Agent Skills & Handbooks

| Repository / Skill | Link | Notable Patterns Adopted or Referenced |
| --- | --- | --- |
| **Apollo GraphQL Rust Best Practices** | [Handbook](https://github.com/apollographql/rust-best-practices/tree/main) · [Skill](https://github.com/apollographql/skills/tree/main/skills/rust-best-practices) | Borrowing vs. cloning, Clippy setup, performance mindset, and library vs. app error strategies. |
| **BeautifulRust** (Morgan Linton) | [Repo](https://github.com/morganlinton/BeautifulRust) · [Google Style Digest](https://github.com/morganlinton/BeautifulRust/blob/main/skills/rust-best-practices/references/google-rust-style-guide.md) | Synthesized multi-guide digests plus compile-verified `lints.toml` and `clippy.toml` baselines. |
| **OutlineDriven Idiomatic Rust** | [SKILL.md](https://github.com/OutlineDriven/outline-driven-development/blob/main/.devin/skills/idiomatic-rust/SKILL.md) · Chapters: [01](https://github.com/OutlineDriven/outline-driven-development/blob/main/.devin/skills/idiomatic-rust/references/chapter_01.md), [03](https://github.com/OutlineDriven/outline-driven-development/blob/main/.devin/skills/idiomatic-rust/references/chapter_03.md), [04](https://github.com/OutlineDriven/outline-driven-development/blob/main/.devin/skills/idiomatic-rust/references/chapter_04.md), [05](https://github.com/OutlineDriven/outline-driven-development/blob/main/.devin/skills/idiomatic-rust/references/chapter_05.md), [06](https://github.com/OutlineDriven/outline-driven-development/blob/main/.devin/skills/idiomatic-rust/references/chapter_06.md), [09](https://github.com/OutlineDriven/outline-driven-development/blob/main/.devin/skills/idiomatic-rust/references/chapter_09.md) | Chapter-structured idiomatic Rust references for agent progressive loading. |
| **rewrite-rs Skills** | [Repo](https://github.com/rewrite-rs/skills) | Modular Rust craft skills across idioms, ownership, types, async, unsafe, performance, and review workflows. |
| **leonardomso/rust-skills** | [Repo](https://github.com/leonardomso/rust-skills) | 265 rules across 26 categories using prefix-based progressive disclosure and compilable Bad/Good examples. |
| **Trail of Bits `rust-review`** | [Skill](https://github.com/trailofbits/skills/tree/main/plugins/rust-review/skills/rust-review) | Security-first audit methodology for safe/unsafe boundaries, panic-DoS, async runtime bugs, and FFI. |
| **full-stack-skills/rust-skills** | [Repo](https://github.com/full-stack-skills/rust-skills) | API Guidelines <-> Clippy lint mapping, CI-validated examples, and performance profiling workflows. |
| **Beagle `rust-code-review`** | [Skill](https://github.com/existential-birds/beagle/tree/main/plugins/beagle-rust/skills/rust-code-review) | Sequenced review gate: inspect `Cargo.toml` (`edition`/MSRV) and read full enclosing functions before judging. |
| **eschwim/claude-rust-best-practices** | [Repo](https://github.com/eschwim/claude-rust-best-practices) | Concise production synthesis emphasizing `#[expect]` over `#[allow]`, `tracing`, cancellation safety, and `matches!`. |
| **po4yka/rust-skills** | [Repo](https://github.com/po4yka/rust-skills) | Deep focused skills on `rust-send-sync`, `rust-async-internals`, `rust-variance`, and `cargo semver-checks`. |
| **actionbook/rust-skills** | [Repo](https://github.com/actionbook/rust-skills) | Meta-cognitive Domain -> Design -> Mechanics reasoning to prevent knee-jerk `.clone()` fixes, plus `unsafe-checker`. |
