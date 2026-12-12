# Cargo Configuration

Global [Cargo](https://doc.rust-lang.org/cargo/) build configuration for sharing compilation caches across branches and
Git worktrees without lock contention.

## Configuration Details

- **File**: `config.toml`
- **`rustc-wrapper = "sccache"`**: Shares compiled Rust crate artifacts across branches and worktrees via
  [sccache](https://github.com/mozilla/sccache).
- **`build-dir = "{cargo-cache-home}/build/{workspace-path-hash}"`**: Stores intermediate build artifacts per
  workspace/worktree path hash under `~/.cargo/build/`, avoiding large duplicated `target/` directories inside
  `.worktrees/*` while keeping each worktree isolated from `.cargo-lock` contention.
- **No shared `CARGO_TARGET_DIR`**: `CARGO_TARGET_DIR` is intentionally left unset so concurrent worktree builds never
  block each other on `.cargo-lock`.

## Symlink Location

Linked by `bootstrap.sh`:

- `config/cargo/config.toml` &rarr; `~/.cargo/config.toml`
