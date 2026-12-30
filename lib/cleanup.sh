#!/bin/bash

cleanup_confirm() {
	local answer
	printf '\n%s [y/N] ' "$1"
	IFS= read -r answer || return 1
	[[ "$answer" == "y" || "$answer" == "Y" ]]
}

cleanup_ensure_stopped() {
	local process status
	for process in "$@"; do
		pgrep -x "$process" >/dev/null
		status=$?
		if [[ $status -eq 0 ]]; then
			error "$process is running; cache was not removed"$'\n' >&2
			return 1
		elif [[ $status -ne 1 ]]; then
			error "Could not check for running $process processes"$'\n' >&2
			return 1
		fi
	done
}

cleanup_require_tool() {
	local tool="$1"
	if ! command -v "$tool" >/dev/null 2>&1; then
		error "Missing required tool: $tool (install via ./bootstrap.sh or make brew-packages)"$'\n' >&2
		return 1
	fi
}

cleanup_projects() {
	cleanup_require_tool kondo || return 1
	if [[ ! -d "$DEVELOPMENT_ROOT_FOLDER" ]]; then
		error "Development directory not found: $DEVELOPMENT_ROOT_FOLDER"$'\n' >&2
		return 1
	fi

	printf '\nkondo scans %s for project artifacts (node_modules, target, .next, .venv, etc.).\n' "$DEVELOPMENT_ROOT_FOLDER"
	printf 'kondo asks for confirmation before deleting each project.\n'
	if cleanup_confirm 'Launch kondo?'; then
		kondo --same-filesystem "$DEVELOPMENT_ROOT_FOLDER"
	fi
}

cleanup_cargo_build_dir() {
	local answer
	local cargo_cache_home="${CARGO_CACHE_HOME:-${CARGO_HOME:-$HOME/.cargo}}"
	local build_dir="${cargo_cache_home%/}/build"

	if [[ ! -d "$build_dir" || -L "$build_dir" || "$build_dir" == "/" ]]; then
		error "Expected a non-symlinked directory: $build_dir"$'\n' >&2
		return 1
	fi

	printf '\nCargo per-workspace build-dir (all workspaces/worktrees): %s\n' "$build_dir"
	du -shx "$build_dir" || return 1
	warning $'Close cargo, rustc, rust-analyzer, clippy-driver, rustdoc, and sccache before continuing. Future builds will be slower.\n'
	printf 'Type DELETE to remove this directory: '
	IFS= read -r answer || return 1
	[[ "$answer" == "DELETE" ]] || return 0

	cleanup_ensure_stopped cargo rustc rust-analyzer clippy-driver rustdoc sccache || return 1
	rm -rf -- "$build_dir"
}

cleanup_cargo_registry() {
	local answer dir cargo_home="${CARGO_HOME:-$HOME/.cargo}"
	local targets=()

	for dir in "${cargo_home%/}/registry" "${cargo_home%/}/git"; do
		if [[ -d "$dir" && ! -L "$dir" && "$dir" != "/" ]]; then
			targets+=("$dir")
		fi
	done
	if [[ ${#targets[@]} -eq 0 ]]; then
		info "No Cargo registry or git cache found under ${cargo_home%/}"$'\n'
		return 0
	fi

	printf '\nCargo registry & git cache (preserves bin/ and config.toml):\n'
	du -shx "${targets[@]}" || return 1
	warning $'Close cargo, rustc, rust-analyzer, clippy-driver, and rustdoc before continuing. Future builds will re-download crates.\n'
	printf 'Type DELETE to remove these directories: '
	IFS= read -r answer || return 1
	[[ "$answer" == "DELETE" ]] || return 0

	cleanup_ensure_stopped cargo rustc rust-analyzer clippy-driver rustdoc || return 1
	rm -rf -- "${targets[@]}"
}

cleanup_sccache() {
	local answer stats cache_dir
	cleanup_require_tool sccache || return 1

	stats="$(sccache --show-stats)" || return 1
	printf '\n%s\n' "$stats"

	cache_dir="$(printf '%s\n' "$stats" | sed -n 's/^Cache location[[:space:]]*Local disk: "\(.*\)"$/\1/p')"
	if [[ -z "$cache_dir" ]]; then
		error $'sccache cache is not a local disk directory; refusing to delete\n' >&2
		return 1
	fi
	if [[ ! -d "$cache_dir" || -L "$cache_dir" || "$cache_dir" == "/" ]]; then
		error "Expected a non-symlinked directory: $cache_dir"$'\n' >&2
		return 1
	fi

	printf '\nShared sccache directory: %s\n' "$cache_dir"
	du -shx "$cache_dir" || return 1
	warning $'Close cargo, rustc, rust-analyzer, clippy-driver, and rustdoc before continuing. Future builds across all worktrees will be slower.\n'
	printf 'Type DELETE to remove this cache: '
	IFS= read -r answer || return 1
	[[ "$answer" == "DELETE" ]] || return 0

	cleanup_ensure_stopped cargo rustc rust-analyzer clippy-driver rustdoc || return 1
	sccache --stop-server >/dev/null 2>&1 || true
	rm -rf -- "$cache_dir"
}

cleanup_uv() {
	local action="$1"
	uv cache size || return 1
	case "$action" in
	prune) printf '\nRemove unused uv cache entries; the exact size is not known in advance.\n' ;;
	clean) warning $'Remove the entire uv cache. Packages may need to be downloaded again.\n' ;;
	*) return 1 ;;
	esac
	if cleanup_confirm "Run uv cache $action?"; then
		uv cache "$action"
	fi
}

cleanup_homebrew() {
	brew cleanup --dry-run || return 1
	if cleanup_confirm 'Run brew cleanup?'; then
		brew cleanup
	fi
}

cleanup_pnpm() {
	printf '\nRemove unreferenced packages from the pnpm store.\n'
	if cleanup_confirm 'Run pnpm store prune?'; then
		pnpm store prune
	fi
}

cleanup_menu() {
	local choice status
	local cargo_home="${CARGO_HOME:-$HOME/.cargo}"
	local cargo_cache_home="${CARGO_CACHE_HOME:-$cargo_home}"
	if [[ ! -t 0 || ! -t 1 ]]; then
		error $'Cleanup requires an interactive terminal\n' >&2
		return 1
	fi
	while true; do
		printf '\n1. Project artifacts (kondo)\n'
		printf '2. Cargo build-dir (%s/build)\n' "${cargo_cache_home%/}"
		printf '3. Cargo registry & git cache (%s/{registry,git})\n' "${cargo_home%/}"
		printf '4. sccache (shared Rust cache)\n'
		printf '5. Prune uv cache\n'
		printf '6. Clear uv cache\n'
		printf '7. Homebrew\n'
		printf '8. pnpm store\n'
		printf '0. Exit\n'
		printf 'Choice: '
		IFS= read -r choice || return 0
		status=0
		case "$choice" in
		1) cleanup_projects || status=$? ;;
		2) cleanup_cargo_build_dir || status=$? ;;
		3) cleanup_cargo_registry || status=$? ;;
		4) cleanup_sccache || status=$? ;;
		5) cleanup_uv prune || status=$? ;;
		6) cleanup_uv clean || status=$? ;;
		7) cleanup_homebrew || status=$? ;;
		8) cleanup_pnpm || status=$? ;;
		0) return 0 ;;
		*)
			error $'Invalid choice\n' >&2
			continue
			;;
		esac
		if [[ $status -ne 0 ]]; then
			error "Cleanup action failed (exit $status)"$'\n' >&2
		fi
	done
}
