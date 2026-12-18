# Installation & Package Manifests

Package manifests and installation bundles for bootstrapping developer tools and applications on macOS.

## Overview

This directory contains Homebrew bundle manifests defining all CLI tools, development runtimes, GUI applications,
fonts, and Visual Studio Code extensions needed for a complete developer environment.

## Files

- **`Brewfile`**: Primary Homebrew bundle containing CLI tools and package managers:
  - **Taps**: Third-party tap repositories (e.g. Databricks, FluxCD).
  - **Shells & Prompts**: Shells, completions, prompts, and workspace managers (`carapace`, `starship`, `zellij`,
    `zoxide`).
  - **CLI Navigation & File Utilities**: Modern CLI tools (`bat`, `diffnav`, `dust`, `fd`, `git-delta`, `jq`, `kondo`,
    `lsd`, `ripgrep`, `tailspin`, `worktrunk`, `yq`).
  - **Shell Editors**: Terminal text editors (`helix`).
  - **Dev Languages & Runtimes**: Runtime managers and build tools (`mise`, `ruff`, `sccache`, `uv`, `xcodegen`).
  - **Containers & Orchestration**: Container runtimes and Kubernetes tools (`container`, `container-compose`, `flux`,
    `helm`, `kubectl`, `kubectx`, `podman`, `podman-compose`).
  - **AI & Agent Tools**: Local AI coding assistants and proxies (`codeburn`, `herdr`, `llmfit`, `rtk`).
  - **Cloud & SaaS CLIs**: Cloud platform CLIs (`databricks`, `gh`).
  - **Code Quality & Linters**: Linters and formatters (`rumdl`, `shellcheck`, `shfmt`).
  - **System, Security & Networking**: System tools and network utilities (`dockutil`, `gnupg`, `mas`, `wrk`).
  - **Libraries & Compilers**: Shared libraries and build tools (`ffmpeg`, `graphviz`, `pkg-config`).
- **`CaskBrewfile`**: GUI applications, tools, and fonts managed via Homebrew Cask:
  - **Browsers**: Primary web browser (`google-chrome`).
  - **Terminals**: Terminal emulator (`ghostty`).
  - **Development & IDEs**: Editors, DB clients, and IDEs (`dbdelve`, `visual-studio-code`, `winc`, `zed`).
  - **Developer Tools**: API clients and cloud CLIs (`bruno`, `gcloud-cli`).
  - **Productivity & Notes**: Cloud storage, AI assistant, and notes (`google-drive`, `google-gemini`, `obsidian`).
  - **macOS Utilities & Automation**: Mac automation and shortcut managers (`hammerspoon`, `hyperkey`, `keyclu`).
  - **Security & Passwords**: Password managers (`1password@7`).
  - **Media**: Media players (`vlc`).
  - **Fonts**: Patched fonts for terminal glyphs (`font-fira-code-nerd-font`, `font-meslo-lg-nerd-font`).
- **`MasBrewfile`**: Mac App Store packages managed via `mas` (disabled by default when `DOTFILES_PROFILE="work"`,
  overridable via `ENABLE_MAS_BREWFILE`).
- **`VscodeBrewfile`**: Curated Visual Studio Code extensions.
- **`ProfessionalBrewfile`** *(optional, uncommitted)*: Supplementary Homebrew bundle for work-specific or proprietary
  tools.

The CLI bundle includes **CodeBurn**, for tracking local AI token usage and costs, and **rtk**, a CLI proxy that
reduces LLM token consumption. CodeBurn is available through the `cb` shell alias (`cb status`, `cb overview`,
`cb models`); its OpenCode MCP server also exposes usage and savings tools when configured.

## Installation Procedure

### Automated Installation

1. Configure optional variables in `.env` before bootstrapping (such as `GIT_USER_NAME`, `GIT_USER_EMAIL`,
   `GIT_SIGNING_KEY`, `DOTFILES_PROFILE`, and `ENABLE_MAS_BREWFILE`).
2. Run `./bootstrap.sh` (or `make`) to link configurations and install all package bundles (`Brewfile`, `CaskBrewfile`,
   `VscodeBrewfile`, optional `ProfessionalBrewfile`, and `MasBrewfile` unless `DOTFILES_PROFILE="work"`).

```bash
./bootstrap.sh
```

Routine Homebrew updates use `make update`, which upgrades formulae only and leaves Casks untouched. Run
`make brew-packages` to install all Brewfiles without full bootstrap. Set `DOTFILES_PROFILE="work"` or
`ENABLE_MAS_BREWFILE=false` in `.env` to skip `MasBrewfile` on managed work Macs.

### Manual Installation

To install or synchronize packages directly using Homebrew Bundle:

```bash
brew bundle --file=install/Brewfile
brew bundle --file=install/CaskBrewfile
brew bundle --file=install/VscodeBrewfile
```

For Mac App Store apps and optional work-specific tools, run these separately:

```bash
brew bundle --file=install/MasBrewfile
brew bundle --file=install/ProfessionalBrewfile
```
