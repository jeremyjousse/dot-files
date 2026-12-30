#!/bin/bash

disk_require_tool() {
	local tool="$1"
	if ! command -v "$tool" >/dev/null 2>&1; then
		error "Missing required tool: $tool (install via ./bootstrap.sh or make brew-packages)"$'\n' >&2
		return 1
	fi
}

disk_report_dir() {
	local directory="${1%/}"
	[[ -d "$directory" ]] || return 0

	printf '\n== %s ==\n' "$directory"
	dust -x -d 1 -n 20 -r -D -P -b --skip-total "$directory"
}

disk_diagnostic() (
	local exit_code=0
	local home="${HOME%/}"
	local cargo_cache_home="${CARGO_CACHE_HOME:-${CARGO_HOME:-$home/.cargo}}"

	printf 'Disk usage (read-only; sizes may overlap)\n\n'
	df -h "$home" || exit_code=1

	disk_require_tool dust || return 1
	disk_report_dir "$home" || exit_code=1
	disk_report_dir "$cargo_cache_home" || exit_code=1
	disk_report_dir "$home/.cache" || exit_code=1
	disk_report_dir "$home/Library/Caches" || exit_code=1
	disk_report_dir "$home/Library/Logs" || exit_code=1
	disk_report_dir "$home/Library/Application Support" || exit_code=1
	disk_report_dir "/private/var/log" || exit_code=1

	printf '\n== Development artifacts (%s) ==\n' "$DEVELOPMENT_ROOT_FOLDER"
	if [[ -d "$DEVELOPMENT_ROOT_FOLDER" ]]; then
		disk_require_tool kondo || return 1
		kondo --dry-run --same-filesystem "$DEVELOPMENT_ROOT_FOLDER" || exit_code=1
	else
		error "Development directory not found: $DEVELOPMENT_ROOT_FOLDER"$'\n' >&2
		exit_code=1
	fi

	return "$exit_code"
)
