#!/bin/bash
export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
export PATH="$PATH:$HOME/.local/bin:$PATH"

##
# CONSTANTS
##

export DEVELOPMENT_ROOT_FOLDER="$HOME/Development"
export OBSIDIAN_VAULT="${OBSIDIAN_VAULT:-Obsidian}"

# check_install() {
#   local installName="$1"
#   if [ $# -eq 2 ]; then
#     local software="$2"
#   else
#     local software="$1"
#   fi

#   if [[ ! $(which "$software") > /dev/null ]]; then
#     info "Installing $installName using brew"
#     brew install "$installName"
#   fi
# }

# check_install_cask() {
#   if [[ ! $# -eq 2 ]]; then
#     error "check_install_cask require two arguments"
#     return 1
#   fi

#   if [[ ! -d /Applications/"$2" ]]; then
#     info "Installing $1 using brew (cask)"
#     brew install --cask "$1"
#   fi
# }

check_install_vscode_extensions() {
	local vscodeToInstallExtensions=("$@")

	while IFS='' read -r line; do vscodeInstalledExtensions+=("$line"); done < <(code --list-extensions)

	for vscodeToInstallExtension in "${vscodeToInstallExtensions[@]}"; do
		if [[ ! ${vscodeInstalledExtensions[*]} =~ ${vscodeToInstallExtension} ]]; then
			info "installing $vscodeToInstallExtension Visual Studio Code extension"
			code --install-extension "${vscodeToInstallExtension}"
		fi
	done
}

create_folder() {
	if [[ ! -d "$1" ]]; then
		info "Creating folder $1"
		mkdir -p "$1"
	fi
}

link_config_files() {
	local source="$1"
	local destination="$2"

	# TODO Detect professional file

	# Detect file path from $source without file name
	local file_path
	file_path=$(dirname "$source")

	# Detect file name from $source
	local file_name
	file_name=$(basename "$source")
	# Detect extension from file name
	local file_extension="${file_name##*.}"
	# Detect file name without extension
	local file_name_without_extension="${file_name%.*}"

	# Generate professional file name
	local professional_file_name
	if [[ -n "$file_extension" ]]; then
		professional_file_name="${file_name_without_extension}-professional.${file_extension}"
	else
		professional_file_name="${file_name}-professional"
	fi
	if [[ -f "$file_path/$professional_file_name" ]]; then
		source="$file_path/$professional_file_name"
	fi

	# TODO check source
	# TODO check destination parent folder

	if [[ -d $source && -d $destination && ! -L $destination ]]; then
		warning "${destination} is a regular folder"
		info "Backuping destination folder to ${destination}.back!"
		mv "$destination"{,.back}
	fi

	if [[ -f $source && -f $destination && ! -L $destination ]]; then
		warning "${destination} is a regular file"
		info "Backuping destination file to ${destination}.back!"
		mv "$destination"{,.back}
	fi

	if [[ -L "$destination" && $(readlink "$destination") != "$source" ]]; then
		warning "Destination $(readlink "$destination") is not linked to ${source}"
		info "Unlinking ${destination} link"
		unlink "$destination"
	fi

	if [ ! -L "$destination" ]; then
		info "Linking ${destination} to ${source}"
		ln -s "$source" "$destination"
	fi

	return 0
}

unlink_config_files() {
	local destination="$1"
	if [ ! -L "$destination" ]; then
		info "Unlinking ${destination}"
		unlink "$destination"
	fi
}

generate_local_gitconfig() {
	local ENV_FILE="$1"
	local GITCONFIG_FILE="$2"

	if [ -f "$ENV_FILE" ]; then
		# shellcheck source=/dev/null
		source "$ENV_FILE"

		if [ -n "$GIT_USER_NAME" ]; then
			if [ "$(git config --file "$GITCONFIG_FILE" user.name 2>/dev/null)" != "$GIT_USER_NAME" ]; then
				info "Generating local gitconfig with user.name=$GIT_USER_NAME"
				git config --file "$GITCONFIG_FILE" user.name "$GIT_USER_NAME"
			fi
		fi
		if [ -n "$GIT_USER_EMAIL" ]; then
			if [ "$(git config --file "$GITCONFIG_FILE" user.email 2>/dev/null)" != "$GIT_USER_EMAIL" ]; then
				info "Generating local gitconfig with user.email=$GIT_USER_EMAIL"
				git config --file "$GITCONFIG_FILE" user.email "$GIT_USER_EMAIL"
			fi
		fi
		if [ -n "$GIT_SIGNING_KEY" ]; then
			if [ "$(git config --file "$GITCONFIG_FILE" user.signingkey 2>/dev/null)" != "$GIT_SIGNING_KEY" ]; then
				info "Generating local gitconfig with user.signingkey=$GIT_SIGNING_KEY"
				git config --file "$GITCONFIG_FILE" user.signingkey "$GIT_SIGNING_KEY"
			fi
		fi
	else
		echo "⚠️  Warning: $ENV_FILE not found. Skipping gitconfig generation."
	fi
}

copy_config_files() {
	local source="$1"
	local destination="$2"

	if [[ -d $source && -d $destination && -L $destination ]]; then
		warning "${destination} is a symlink folder"
		info "Unlink destination folder to ${destination}!"
		unlink "$destination"
	fi

	# if [ ! -d "$destination" ]; then
	#   info "Creating destination folder ${destination}"
	#   mkdir -p "$destination"
	# fi

	cp -R "$source" "$destination"
}

sync_config_folder() {
	local source="$1"
	local destination="$2"

	if [[ ! -d "$source" ]]; then
		error "Source directory ${source} does not exist"
		return 1
	fi

	if [[ -L "$destination" ]]; then
		warning "${destination} is a symlink"
		info "Unlinking ${destination}"
		unlink "$destination"
	elif [[ -e "$destination" && ! -d "$destination" ]]; then
		warning "${destination} is not a directory"
		info "Backing up ${destination} to ${destination}.back!"
		mv "$destination" "${destination}.back"
	fi

	create_folder "$destination"
	info "Syncing ${source} to ${destination}"
	rsync -a --delete "${source%/}/" "${destination%/}/"
}

sync_pi_instructions() {
	local destination="$1"
	shift
	local marker="<!-- Managed by dot-files sync_pi_instructions -->"

	create_folder "$(dirname "$destination")"

	if [[ -L "$destination" ]]; then
		info "Unlinking legacy symlink ${destination}"
		unlink "$destination"
	elif [[ -f "$destination" ]] && ! grep -qF "$marker" "$destination"; then
		warning "${destination} is an unmanaged regular file"
		info "Backing up ${destination} to ${destination}.back!"
		mv "$destination" "${destination}.back"
	fi

	local tmp_file
	tmp_file="$(mktemp)" || return 1
	printf '%s\n' "$marker" >"$tmp_file"

	local src
	for src in "$@"; do
		if [[ ! -f "$src" ]]; then
			rm -f "$tmp_file"
			error "Instruction file ${src} does not exist"
			return 1
		fi
		printf '\n' >>"$tmp_file"
		awk 'NR==1 && /^---$/ { in_fm=1; next } in_fm && /^---$/ { in_fm=0; next } !in_fm { print }' "$src" >>"$tmp_file"
	done

	if [[ -f "$destination" ]] && cmp -s "$tmp_file" "$destination"; then
		rm -f "$tmp_file"
		return 0
	fi

	info "Updating ${destination}"
	mv "$tmp_file" "$destination"
}

sync_agents() {
	local repo_root="$1"

	sync_config_folder "${repo_root}/config/agents" "$HOME/.agents" || return 1

	if [[ -d "$HOME/.pi/agent" ]]; then
		sync_pi_instructions \
			"$HOME/.pi/agent/AGENTS.md" \
			"$HOME/.agents/instructions/sdlc-framework.instructions.md" \
			"$HOME/.agents/instructions/language-skills.instructions.md"
	fi
}

clone_github_repo() {
	local repo_url="$1"
	local destination="$2"

	if [ ! -d "$destination" ]; then
		info "Cloning Github repository $repo_url to $destination"
		gh repo clone "$repo_url" "$destination"
	fi
}

register_launch_agent() {
	local plist_path="$1"

	if [[ "$(uname -s)" != "Darwin" ]] || ! command -v launchctl >/dev/null 2>&1; then
		warning "launchctl is unavailable; skipping LaunchAgent registration for ${plist_path}"
		return 0
	fi

	if [[ ! -e "$plist_path" ]]; then
		error "LaunchAgent plist does not exist: ${plist_path}"
		return 1
	fi

	local label
	label="$(/usr/libexec/PlistBuddy -c 'Print :Label' "$plist_path" 2>/dev/null || basename "$plist_path" .plist)"
	local domain_target
	domain_target="gui/$(id -u)"

	if ! launchctl print "$domain_target" >/dev/null 2>&1; then
		warning "No active GUI launchd domain (${domain_target}); skipping registration for ${label}"
		return 0
	fi

	if launchctl print "${domain_target}/${label}" >/dev/null 2>&1; then
		info "Reloading LaunchAgent ${label}"
		launchctl bootout "${domain_target}/${label}" >/dev/null 2>&1 || true
		local attempts=0
		while launchctl print "${domain_target}/${label}" >/dev/null 2>&1 && ((attempts < 10)); do
			sleep 0.2
			((attempts++))
		done
	else
		info "Registering LaunchAgent ${label}"
	fi

	launchctl bootstrap "$domain_target" "$plist_path"
}

unregister_launch_agent() {
	local plist_path="$1"
	local label
	if [[ -e "$plist_path" ]]; then
		label="$(/usr/libexec/PlistBuddy -c 'Print :Label' "$plist_path" 2>/dev/null || basename "$plist_path" .plist)"
	else
		label="$(basename "$plist_path" .plist)"
	fi

	if [[ "$(uname -s)" == "Darwin" ]] && command -v launchctl >/dev/null 2>&1; then
		local domain_target
		domain_target="gui/$(id -u)"
		if launchctl print "${domain_target}/${label}" >/dev/null 2>&1; then
			info "Unregistering LaunchAgent ${label}"
			launchctl bootout "${domain_target}/${label}" >/dev/null 2>&1 || true
		fi
	fi

	if [[ -L "$plist_path" ]]; then
		info "Unlinking ${plist_path}"
		unlink "$plist_path"
	fi
}

is_personal_job_enabled() {
	local override
	override="$(printf '%s' "${1:-}" | tr '[:upper:]' '[:lower:]')"
	local profile
	profile="$(printf '%s' "${DOTFILES_PROFILE:-personal}" | tr '[:upper:]' '[:lower:]')"

	if [[ -n "$override" ]]; then
		case "$override" in
		true | 1 | yes) return 0 ;;
		false | 0 | no) return 1 ;;
		*)
			warning "Invalid sync override '${1}' (expected true or false); falling back to DOTFILES_PROFILE=${profile}"
			;;
		esac
	fi

	case "$profile" in
	work) return 1 ;;
	personal | "") return 0 ;;
	*)
		warning "Unknown DOTFILES_PROFILE '${DOTFILES_PROFILE}' (expected personal or work); disabling personal sync job"
		return 1
		;;
	esac
}

configure_launch_agent_job() {
	local enabled_override="$1"
	local script_src="$2"
	local script_dest="$3"
	local plist_src="$4"
	local plist_dest="$5"

	if is_personal_job_enabled "$enabled_override"; then
		link_config_files "$script_src" "$script_dest"
		link_config_files "$plist_src" "$plist_dest"
		register_launch_agent "$plist_dest"
	else
		unregister_launch_agent "$plist_dest"
		if [[ -L "$script_dest" ]]; then
			info "Unlinking ${script_dest}"
			unlink "$script_dest"
		fi
	fi
}

green_color='\033[0;32m'  # Green
red_color='\033[0;31m'    # Yellow
yellow_color='\033[0;33m' # Yellow
rest_color='\033[0m'      # Text Reset

warning() {
	printf '\n\r⚠️ %bWARNING%b %s' "$yellow_color" "$rest_color" "$1"
}

info() {
	printf '\n\rℹ️ %bINFO%b %s' "$green_color" "$rest_color" "$1"
}

error() {
	printf '\n\r⚠️ %bERROR%b %s' "$red_color" "$rest_color" "$1"
}

abort() {
	error "\n\r🚨 Aborting script"
	return 1
}
