# Bootstrap & Helper Scripts

Shell automation libraries and helper scripts supporting repository bootstrapping, symlink management, and package
installation.

## Overview

This directory provides modular shell functions and procedures called by the root `bootstrap.sh` script
to configure and provision a macOS workstation idempotently.

## Script Overview

- **`lib.sh`**: Core utility library providing:
  - `create_folder`: Safe folder creation (`mkdir -p`).
  - `link_config_files`: Idempotent symbolic link management with automated backup (`.back`) of existing
    non-symlink files/directories and override support for `-professional` file variants.
  - `unlink_config_files`: Safe symlink removal.
  - `copy_config_files`: Directory copying with existing symlink cleanup.
  - `sync_config_folder`: Idempotent directory mirror (`rsync -a --delete`) that unlinks an existing symlink or backs up
    a conflicting non-directory file before syncing.
  - `sync_pi_instructions`: Assembles `~/.pi/agent/AGENTS.md` from shared instruction files, unlinking legacy symlinks
    and backing up unmanaged files (`.back`).
  - `sync_agents`: Mirrors `config/agents/` into `~/.agents/` and refreshes `~/.pi/agent/AGENTS.md` when `~/.pi/agent`
    exists.
  - `generate_local_gitconfig`: Generates Git user identity (`user.name`, `user.email`, `user.signingkey`)
    dynamically from a local `.env` file.
  - `check_install_vscode_extensions`: Batch verification and installation of Visual Studio Code extensions.
  - `clone_github_repo`: Clones target GitHub repositories via GitHub CLI (`gh`).
  - `register_launch_agent`: Idempotently bootstraps or reloads macOS `launchd` user agents (`gui/<uid>`).
  - `unregister_launch_agent`: Idempotently boots out and unlinks macOS `launchd` user agents.
  - `is_personal_job_enabled` / `configure_launch_agent_job`: Gates personal features (`MasBrewfile` and LaunchAgents)
    using `DOTFILES_PROFILE` and optional `ENABLE_*` overrides.
  - Terminal formatting helpers (`info`, `warning`, `error`).
- **`install.sh`**: Installs base tool dependencies:
  - Homebrew package manager (if absent).
  - Oh My Zsh and community plugins (`zsh-autosuggestions`, `zsh-syntax-highlighting`, `zsh-defer`).
  - Packages defined in `install/Brewfile`, `install/CaskBrewfile`, `install/VscodeBrewfile`, and optional
    `install/ProfessionalBrewfile`. `MasBrewfile` requires `DOTFILES_PROFILE="personal"` or `ENABLE_MAS_BREWFILE=true`.
  - Python tools managed via `uv tool` (e.g. `pynglish`).
  - OpenCode agent plugins via `rtk init`.
- **`prepare.sh`**: Initial macOS preparation tasks (e.g. accepting Xcode license agreement).
- **`git_repositories.sh`**: Clones personal development repositories into `$DEVELOPMENT_ROOT_FOLDER/Personal/`.
- **`disk.sh`**: Runs the read-only disk diagnostic for `doctor.sh --disk` using `dust` and `kondo --dry-run`.
- **`cleanup.sh`**: Runs the interactive cleanup menu for `doctor.sh --clean` (`kondo`, Cargo `build-dir`, Cargo
  `registry`/`git`, `sccache`, `uv`, Homebrew, and `pnpm`).
- **`update.sh`**: Updates installed language runtimes via `mise upgrade`.

## Usage & Execution Order

`bootstrap.sh` orchestrates the provisioning scripts. `doctor.sh` loads the disk and cleanup libraries on demand.
Individual scripts can also be sourced in interactive Bash/Zsh sessions when troubleshooting.
