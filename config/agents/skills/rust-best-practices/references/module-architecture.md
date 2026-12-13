# Rust Module & File Architecture Reference

Companion reference for [`rust-best-practices`](../SKILL.md), defining balanced Rust 2018+ module and file layout
standards (synthesizing Microsoft's `M-BALANCED-MODULES`, the Google Rust Style Guide, and production workspace
lessons).

---

## 1. Two Opposite Failure Modes to Avoid

Without explicit layout discipline, Rust repositories drift toward one of two extremes:

| Failure Mode | Typical Shape | Concrete Cost |
| --- | --- | --- |
| **Monolithic God Files** | A handful of 1,000–2,200-line files (`pdf.rs`, `commands/payments.rs`) plus flat horizontal dump files (`models.rs`, `db.rs`, `error.rs`). | Hard-to-review diffs, circular module imports (`pdf` <-> `commands`), 300–500-line functions, cross-cutting OS helpers buried inside unrelated domain files, `pub` everything (leaking internal locks). |
| **Java Micro-File Explosion** | Hundreds of files where half are `<= 25` lines, 100+ pass-through `mod.rs` files, 6–7 nesting levels, 1-file-per-DTO directories, and empty placeholder folders (`aggregates/mod.rs`, `services/mod.rs`). | Constant tab switching, noisy re-exports, stuttering paths (`wanted::entities::wanted_track::WantedTrack`), inconsistent styles in the same folder (`beatport/{mod,client,dtos}.rs` beside `bpmsupreme/mod.rs`). |

---

## 2. Six Rust-Native Layout Rules

### Rule 1: Default to Rust 2018+ Sibling Modules (Zero `mod.rs`)

Use `foo.rs` alongside `foo/` as the default module structure unless a repository's `AGENTS.md` explicitly standardizes
on `mod.rs`:

```text
src/
├── lib.rs
├── payments.rs          # Public facade and core types for `payments`
└── payments/
    ├── queries.rs       # SQL queries for payments
    ├── validation.rs    # Validation and domain invariants
    └── listing.rs       # Payment listing projections
```

- **Why**: Eliminates dozens of indistinguishable `mod.rs` editor tabs and lets a single-file module (`payments.rs`)
  grow sub-modules (`payments/validation.rs`) without moving/renaming the parent file or breaking Git history.
- **Consistency**: Never mix `foo/mod.rs` and `bar.rs` inside the same parent directory.

### Rule 2: Slice Vertically by Subsystem (`M-BALANCED-MODULES`)

- Group modules semantically by domain capability or subsystem (`patients`, `payments`, `pdf`, `credentials`,
  `platforms`), not by horizontal technical buckets (`helpers.rs`, `utils.rs`, `types.rs`, `traits.rs`, `errors.rs`
  dumping grounds).
- Re-export essential crate-root items in `src/lib.rs` via `pub use` so callers discover the primary API immediately.
- Group cohesive boundary DTOs in one file per context or resource (`tauri/dto.rs`) instead of creating a 12-line file
  for every `Serialize`/`Deserialize` struct.

### Rule 3: Pragmatic Split Thresholds

- **Start in one file**: Keep a cohesive subsystem in a single file while it stays readable and focused.
- **Split when warranted**: Promote `foo.rs` to `foo.rs` + `foo/` when the file exceeds **~400–600 lines** OR mixes
  **2+ distinct responsibilities** (for example, low-level PDF binary encoding vs. document layout vs. invoice
  rendering).
- **Hard bans**:
  - **No single-file subdirectories**: `platforms/bpmsupreme/mod.rs` (with no sibling files) must simply be
    `platforms/bpmsupreme.rs`.
  - **No empty speculative scaffolding**: Never create empty `aggregates/mod.rs`, `services/mod.rs`, or `helpers/mod.rs`
    placeholders "for future use".

### Rule 4: Anti-Stuttering Module & Type Names

Let the module path carry domain context instead of repeating prefixes across directories, filenames, and type names:

```text
# Bad: path + filename + type name all repeat "wanted_track" and "dto"
crates/discory-wanted-infrastructure/src/adapters/primary/tauri/dtos/
├── mod.rs
├── wanted_track_add_command_dto.rs
├── wanted_track_update_command_dto.rs
└── wanted_track_list_response_dto.rs

# Good: concise vertical module + cohesive DTO file
crates/discory-wanted-infrastructure/src/tauri.rs
crates/discory-wanted-infrastructure/src/tauri/
├── commands.rs
└── dto.rs          # AddTrackRequest, UpdateTrackRequest, TrackListResponse
```

### Rule 5: Minimal Visibility Ladder

Always pick the narrowest visibility that compiles cleanly:

1. **Private (default)**: Implementation helpers, struct fields upholding invariants, internal locks (`RwLock`/`Mutex`).
2. **`pub(super)`**: Shared only with the immediate parent module.
3. **`pub(crate)`**: Internal across modules in the same crate (`*_inner` helpers, DB queries, internal DTOs).
4. **`pub`**: Strictly the intended public contract of the crate.

- Never mark internal lock fields `pub` (such as `pub pool: RwLock<Option<SqlitePool>>`) to appease integration tests—
  expose invariant-preserving methods or a dedicated `#[cfg(test)] mod test_support` fixture instead.

### Rule 6: Acyclic Imports, Proper Utility Placement & Workspace Hygiene

- **Keep module graphs acyclic**: If `pdf.rs` imports view/filter structs from `commands/*` while `commands/*` imports
  `crate::pdf`, extract shared view/input types into an upstream module (`report_types.rs` or `domain/`) so imports
  flow strictly in one direction.
- **Place cross-cutting utilities neutrally**: An OS utility (such as opening a file in macOS Preview) belongs in a
  dedicated `platform.rs` / `os.rs` module, never buried inside an unrelated domain module
  (`commands/document_scans.rs`) and cross-imported by sibling commands.
- **Zero unmounted or dead `.rs` files**: Delete unreferenced `.rs` files and 100%-commented-out legacy modules instead
  of leaving them on disk; Git preserves history.
- **Enforce workspace dependency boundaries**: When a workspace separates domain crates from infrastructure crates
  (e.g., Hexagonal Architecture), verify every domain `Cargo.toml` contains zero framework or I/O crates (`sqlx`,
  `tauri`, `reqwest`, `tokio` unless justified).

---

## 3. Single Crate vs. Cargo Workspace Members

- Start with a single crate (`src/lib.rs` + thin `src/main.rs`) and well-structured internal modules.
- Extract a Cargo workspace member only when the boundary delivers concrete value: independent reuse, parallel
  compilation of heavy subsystems, or compiler-enforced dependency isolation (for example, keeping a pure domain crate
  free of `sqlx`/`tauri`).
- Avoid splitting tightly coupled code into dozens of tiny crates that force redundant DTO/error translation layers on
  every boundary.
