#!/bin/bash

set -euo pipefail

OBSIDIAN_SOURCE_DIR="${OBSIDIAN_SOURCE_DIR:-${HOME}/Mon Drive/Obsidian}"
OBSIDIAN_DEST_DIR="${OBSIDIAN_DEST_DIR:-${HOME}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Obsidian}"
OBSIDIAN_EXCLUDE_CONFIG="${OBSIDIAN_EXCLUDE_CONFIG:-true}"

if [[ ! -d "$OBSIDIAN_SOURCE_DIR" ]]; then
	printf '[ERROR] %s Source directory does not exist (Google Drive unmounted?): %s\n' \
		"$(date '+%Y-%m-%d %H:%M:%S')" "$OBSIDIAN_SOURCE_DIR" >&2
	exit 1
fi

if [[ -z "$(find "$OBSIDIAN_SOURCE_DIR" -mindepth 1 -maxdepth 1 ! -name '.DS_Store' -print -quit 2>/dev/null)" ]]; then
	printf '[ERROR] %s Source directory has no syncable content (aborting to protect destination): %s\n' \
		"$(date '+%Y-%m-%d %H:%M:%S')" "$OBSIDIAN_SOURCE_DIR" >&2
	exit 1
fi

dest_parent="$(dirname "$OBSIDIAN_DEST_DIR")"
if [[ ! -d "$dest_parent" ]]; then
	printf '[ERROR] %s Destination parent directory does not exist (iCloud Drive unavailable?): %s\n' \
		"$(date '+%Y-%m-%d %H:%M:%S')" "$dest_parent" >&2
	exit 1
fi

mkdir -p "$OBSIDIAN_DEST_DIR"

rsync_args=(
	-a
	--delete
	--exclude=.DS_Store
	--exclude=.Trash/
)

case "$OBSIDIAN_EXCLUDE_CONFIG" in
true | 1 | yes)
	rsync_args+=(--exclude=.obsidian/)
	;;
false | 0 | no) ;;
*)
	printf '[ERROR] %s Invalid OBSIDIAN_EXCLUDE_CONFIG value "%s" (expected true or false)\n' \
		"$(date '+%Y-%m-%d %H:%M:%S')" "$OBSIDIAN_EXCLUDE_CONFIG" >&2
	exit 2
	;;
esac

printf '[INFO] %s Syncing Obsidian vault: %s -> %s (exclude .obsidian: %s)\n' \
	"$(date '+%Y-%m-%d %H:%M:%S')" "$OBSIDIAN_SOURCE_DIR" "$OBSIDIAN_DEST_DIR" "$OBSIDIAN_EXCLUDE_CONFIG"

rsync "${rsync_args[@]}" "${OBSIDIAN_SOURCE_DIR%/}/" "${OBSIDIAN_DEST_DIR%/}/"

printf '[INFO] %s Obsidian iCloud sync completed.\n' "$(date '+%Y-%m-%d %H:%M:%S')"
