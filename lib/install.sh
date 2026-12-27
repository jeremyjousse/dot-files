#!/bin/bash

set -u

# source lib.sh

info "Installing dependencies"

###
# Homebrew
###

if [[ ! "$(which brew)" > /dev/null ]]; then
	info "Install Homebrew ..."
	/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	eval "$(homebrew/bin/brew shellenv)"
fi

###
# ZSH
###

# OH My ZSH (https://ohmyz.sh/) a framework for managing your Zsh configuration
if [ ! -f "$HOME"/.oh-my-zsh/oh-my-zsh.sh ]; then
	info "Install OH My ZSH"
	sh -c "$(curl -fsSL https://raw.github.com/robbyrussell/oh-my-zsh/master/tools/install.sh)"
fi

# OH My ZSH Autosuggestions (https://github.com/zsh-users/zsh-autosuggestions) suggests commands based on history and completions.
if [ ! -d "$HOME"/.oh-my-zsh/custom/plugins/zsh-autosuggestions ]; then
	info "Install OH My ZSH Autosuggestions"
	git clone https://github.com/zsh-users/zsh-autosuggestions "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
fi

# OH My ZSH syntax highlighting (https://github.com/zsh-users/zsh-syntax-highlighting) Fish shell like syntax highlighting for Zsh.
if [ ! -d "$HOME"/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting ]; then
	info "Install OH My syntax highlighting"
	git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
fi

# zsh-defer (https://github.com/romkatv/zsh-defer) deferred execution of zsh commands
if [ ! -d "$HOME"/.zsh-defer ]; then
	info "Install zsh-defer"
	git clone https://github.com/romkatv/zsh-defer.git ~/.zsh-defer
fi

###
# Brew install using Brewfiles
###

brew bundle --file="$PWD/install/Brewfile"

brew bundle --file="$PWD/install/CaskBrewfile"
if is_personal_job_enabled "${ENABLE_MAS_BREWFILE:-}"; then
	brew bundle --file="$PWD/install/MasBrewfile"
else
	info "Skipping MasBrewfile (DOTFILES_PROFILE=${DOTFILES_PROFILE:-personal})"
fi

brew bundle --file="$PWD/install/VscodeBrewfile"
[ -f "$PWD/install/ProfessionalBrewfile" ] && brew bundle --file="$PWD/install/ProfessionalBrewfile"

###
# uv tools
###

if ! command -v pynglish &>/dev/null; then
	info "Install pynglish uv tool"
	uv tool install "$DEVELOPMENT_ROOT_FOLDER/Personal/pynglish"
fi

###
# RTK plugins
###

RTK_STATUS=$(rtk init --show | grep 'OpenCode: plugin installed')
if [ -z "$RTK_STATUS" ]; then
	info "Install Open code plugins"
	rtk init -g --agent opencode
fi

PI_RTK_EXTENSION="$HOME/.pi/agent/extensions/rtk.ts"
if [ ! -f "$PI_RTK_EXTENSION" ]; then
	info "Install Pi plugins"
	rtk init -g --agent pi
fi
