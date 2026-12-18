# Dotfiles directory
DOTFILES_DIR := $(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))

# OS
ARCH          := $(shell uname -p)

# Homebrew path
BREW_PATH     ?= /opt/homebrew

# Homebrew bin path
BREW_BIN      ?= $(BREW_PATH)/bin

# Homebrew executable
BREW          := $(BREW_BIN)/brew

# Profile file
PROFILE       := $(HOME)/.profile

# update path
PATH := $(HOMEBREW_PREFIX)/bin:$(DOTFILES_DIR)/bin:$(N_PREFIX)/bin:$(PATH)

install: boostrap

update:
	brew update
	brew upgrade --formula
	brew cleanup

boostrap:
	./bootstrap.sh

.PHONY: sync-agents
sync-agents:
	bash -c 'source "$(DOTFILES_DIR)/lib/lib.sh" && sync_agents "$(DOTFILES_DIR)"'

brew:
	is-executable brew || curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/install.sh | bash

brew-packages: brew
	brew bundle --file=$(DOTFILES_DIR)/install/Brewfile || true
	brew bundle --file=$(DOTFILES_DIR)/install/CaskBrewfile || true
	bash -c 'if [[ -f "$(DOTFILES_DIR)/.env" ]]; then source "$(DOTFILES_DIR)/.env"; fi; source "$(DOTFILES_DIR)/lib/lib.sh"; if is_personal_job_enabled "$${ENABLE_MAS_BREWFILE:-}"; then brew bundle --file="$(DOTFILES_DIR)/install/MasBrewfile" || true; else info "Skipping MasBrewfile (DOTFILES_PROFILE=$${DOTFILES_PROFILE:-personal})"; fi'
	brew bundle --file=$(DOTFILES_DIR)/install/VscodeBrewfile || true
	[ ! -f "$(DOTFILES_DIR)/install/ProfessionalBrewfile" ] || brew bundle --file="$(DOTFILES_DIR)/install/ProfessionalBrewfile" || true
