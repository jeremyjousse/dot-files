# Dot files

Bootstrap and manage a macOS developer workstation from scratch.

## Quick Start

1. Clone this repository into `~/Development/Personal/dot-files`.
2. Configure optional environment variables in `.env` (see `.env.sample`, e.g. `GIT_USER_NAME`, `GIT_USER_EMAIL`,
   `GIT_SIGNING_KEY`, `DOTFILES_PROFILE`).
3. Run the default setup:

```bash
make
```

This runs `bootstrap.sh` to link configurations and install packages from `Brewfile`, `CaskBrewfile`,
`VscodeBrewfile`, optional `ProfessionalBrewfile`, and `MasBrewfile` (skipped when `DOTFILES_PROFILE="work"`).

To install or sync package bundles without running full configuration linking, run:

```bash
make brew-packages
```

Run `make update` to update Homebrew formulae without upgrading GUI applications.

## Disk Usage

Run the read-only disk diagnostic:

```bash
./doctor.sh --disk
```

The report lists large home directories, caches, logs, and project artifacts using `dust` and `kondo --dry-run`.
Sizes can overlap, and the report does not decide whether an artifact is safe to delete.

Run the interactive cleanup menu:

```bash
./doctor.sh --clean
```

The menu cleans project artifacts (`kondo`), Cargo `build-dir`, Cargo `registry`/`git`, `sccache`, `uv`, Homebrew, and
`pnpm`.
Each action asks for confirmation before deleting files.
Run `./bootstrap.sh` (or `make brew-packages`) to install `dust`, `kondo`, and `sccache` from `install/Brewfile`.

Cargo `build-dir` (`${CARGO_CACHE_HOME:-${CARGO_HOME:-~/.cargo}}/build`) holds per-workspace intermediate artifacts.
The Cargo `registry` and `git` cache action removes `${CARGO_HOME:-~/.cargo}/{registry,git}` and keeps `bin/` and
`config.toml`.
The `sccache` action clears the shared Rust compilation cache across branches and worktrees.
Stop `cargo`, `rustc`, `rust-analyzer`, `clippy-driver`, and `rustdoc` before deleting either Rust cache.
Also stop `sccache` before deleting `build-dir`.
Cache cleanup can slow down subsequent builds or trigger package downloads.

## Repository Directory Map

Each key folder contains a dedicated `README.md` documenting its configuration and usage:

- **[`config/`](config/)**: Tool and application configurations linked or synced into `$HOME`:
  - **[`agents/`](config/agents/README.md)**: Centralized AI skills and universal instructions shared across OpenCode,
    Pi, and GitHub Copilot CLI.
  - **[`alacritty/`](config/alacritty/README.md)**: Fast GPU-accelerated terminal emulator configuration.
  - **[`cargo/`](config/cargo/README.md)**: Global Cargo configuration (`sccache` wrapper and per-workspace
    `build-dir`).
  - **[`gh-dash/`](config/gh-dash/README.md)**: GitHub CLI terminal dashboard for PRs and issues.
  - **[`ghostty/`](config/ghostty/README.md)**: Ghostty terminal emulator configuration.
  - **[`git/`](config/git/README.md)**: Git configuration, aliases, and Delta syntax-highlighting pager.
  - **[`hammerspoon/`](config/hammerspoon/README.md)**: macOS window management and automation with Hammerspoon.
  - **[`launchd/`](config/launchd/)**: macOS `launchd` LaunchAgent plists (`fr.jousse.*`) for scheduled sync jobs.
  - **[`mise/`](config/mise/README.md)**: Multi-language runtime version manager (`mise-en-place`).
  - **[`nix-darwin/`](config/nix-darwin/README.md)**: Nix-darwin system configuration.
  - **[`nushell/`](config/nushell/README.md)**: Nushell configuration and scripts.
  - **[`nvim/`](config/nvim/README.md)**: Neovim configuration using `lazy.nvim`.
  - **[`opencode/`](config/opencode/README.md)**: OpenCode harness settings, commands, capability-tier agents, and MCP
    server configuration.
  - **[`starship/`](config/starship/README.md)**: Starship cross-shell prompt configuration.
  - **[`vscode/`](config/vscode/README.md)**: Visual Studio Code settings, extensions, and snippets.
  - **[`zed/`](config/zed/README.md)**: Zed editor settings.
  - **[`zellij/`](config/zellij/README.md)**: Terminal workspace and multiplexer configuration.
  - **[`zsh/`](config/zsh/README.md)**: Zsh configuration, Oh My Zsh plugins, and custom aliases.
- **[`install/`](install/README.md)**: Homebrew bundle manifests (`Brewfile`, `CaskBrewfile`, `MasBrewfile`,
  `VscodeBrewfile`) for CLI tools, runtimes, casks, and extensions.
- **[`lib/`](lib/README.md)**: Shell automation libraries, symlink helpers, and dependency installers.
- **[`macOs-defaults/`](macOs-defaults/README.md)**: macOS system preferences and sensible defaults scripts.
- **[`scripts/`](scripts/)**: Standalone automation and scheduled `rsync` sync scripts linked into `~/.local/bin/`.

## Scheduled Sync & LaunchAgents

`bootstrap.sh` links standalone sync scripts into `~/.local/bin/`, links LaunchAgent plists from `config/launchd/` into
`~/Library/LaunchAgents/`, and idempotently registers them with `launchctl` when enabled by `.env`:

- **`.env` profile gating**:
  - `DOTFILES_PROFILE` (default: `"personal"`): Set `DOTFILES_PROFILE="work"` in `.env` on work machines to skip
    `MasBrewfile` and personal sync jobs. Existing personal LaunchAgents are booted out and unlinked automatically.
  - `ENABLE_MAS_BREWFILE`, `ENABLE_SYNC_OBSIDIAN_ICLOUD`, and `ENABLE_SYNC_MEDIA_OWNTONE` (`true` | `false`, optional):
    Override the `DOTFILES_PROFILE` default per feature.
- **`scripts/sync-obsidian-icloud.sh`** (`fr.jousse.sync-obsidian-icloud.plist`, every 30 minutes): One-way
  `rsync -a --delete` mirror from the Google Drive Obsidian vault to the iCloud Drive Obsidian folder. Aborts before
  deleting if the source directory is missing or empty, and excludes `.DS_Store`, `.Trash/`, and by default
  `.obsidian/`.
- **`scripts/sync-media-owntone.sh`** (`fr.jousse.sync-media-owntone.plist`, daily at 20:00): One-way `rsync -av --del`
  backup of Apple Music and Photos Library to `pi@owntone.local`. Checks TCP port 22 reachability first so off-network
  runs exit cleanly with status `0`.

Logs are written to `~/Library/Logs/fr.jousse.<job>.log` (with `/tmp/fr.jousse.<job>.{out,err}.log` as `launchd`
fallbacks).

### Configurable Environment Variables

Override defaults via environment variables when invoking scripts manually or testing:

- `sync-obsidian-icloud.sh`:
  - `OBSIDIAN_SOURCE_DIR` (default: `~/Mon Drive/Obsidian`)
  - `OBSIDIAN_DEST_DIR` (default: `~/Library/Mobile Documents/iCloud~md~obsidian/Documents/Obsidian`)
  - `OBSIDIAN_EXCLUDE_CONFIG` (default: `true`; set `false` to include `.obsidian/`)
- `sync-media-owntone.sh`:
  - `OWNTONE_HOST` (default: `owntone.local`), `OWNTONE_USER` (default: `pi`), `OWNTONE_REMOTE`
    (default: `pi@owntone.local`)
  - `OWNTONE_SSH_PORT` (default: `22`), `OWNTONE_CONNECT_TIMEOUT` (default: `3`)
  - `MUSIC_SOURCE` (default: `~/Music/Music/Media.localized/Music/`), `MUSIC_DEST`
    (default: `pi@owntone.local:/media/pi/USB/Music/`)
  - `PHOTOS_SOURCE` (default: `~/Pictures/Photos Library.photoslibrary/`), `PHOTOS_DEST`
    (default: `pi@owntone.local:/media/pi/USB/Pictures/`)

### macOS Prerequisites

- **Full Disk Access**: Background `launchd` runs accessing `~/Library/Mobile Documents/` or
  `~/Pictures/Photos Library.photoslibrary/` require granting Full Disk Access to `/usr/bin/rsync` and `/bin/sh` (and
  your terminal app for manual runs) in **System Settings > Privacy & Security > Full Disk Access**.
- **Offline Files**: Ensure the Google Drive Obsidian vault folder is marked **Available offline** in Google Drive for
  Desktop (and Photos uses **Download Originals to this Mac** if iCloud Photos is enabled) so `rsync` reads real local
  files rather than unhydrated cloud placeholders.

## AI & Developer Tooling

This environment includes tooling and configurations for local AI coding assistants:

- **[CodeBurn](https://codeburn.app/)**: Local AI token consumption and cost tracking across coding assistants
  (OpenCode, Claude Code, Copilot, Gemini CLI).
  - Shell alias: `cb` (e.g. `cb status`, `cb overview`, `cb models`).
  - OpenCode MCP server: configured in `config/opencode/opencode.jsonc` (`codeburn mcp`) providing `get_usage`
    and `get_savings` tools for agent queries.
  - Package: installed via Homebrew (`install/Brewfile`).
- **[Svelte MCP (`@sveltejs/mcp`)](https://svelte.dev/docs/ai/mcp)**: Official local stdio MCP server configured in
  `config/opencode/opencode.jsonc` providing live Svelte 5 / SvelteKit 2 documentation and `svelte-autofixer` static
  analysis.
- **[rtk](https://www.rtk-ai.app/)**: CLI proxy reducing LLM token consumption for shell commands.

## Quality Checks

Prerequisites installed via Homebrew (`install/Brewfile`) and `mise` (`mise.toml`):

- `mise`, `node` (`pnpm`), `rumdl`, `shellcheck`, `shfmt`

Run local lint and format checks via `mise`:

```bash
mise run verify        # Run lint and format:check
mise run lint          # Run oxlint, shellcheck (lint:sh), and rumdl check (lint:md)
mise run format:check  # Check oxfmt, shfmt (format:sh:check), and rumdl fmt --check (format:md:check)
mise run format        # Auto-format code, shell scripts, and Markdown with rumdl fmt
```

## Inspirations

- [macOS defaults list](https://macos-defaults.com/)
- [dotfiles of Omer Hamerman](https://github.com/omerxx/dotfiles)
- [dotfiles of Mathias Bynens](https://github.com/mathiasbynens/dotfiles)
- [dotfiles of Lars Kappert](https://github.com/webpro/dotfiles)
- [tones of macOS system setup](https://github.com/joeyhoer/starter)
