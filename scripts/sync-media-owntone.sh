#!/bin/bash

set -euo pipefail

OWNTONE_HOST="${OWNTONE_HOST:-owntone.local}"
OWNTONE_USER="${OWNTONE_USER:-pi}"
OWNTONE_REMOTE="${OWNTONE_REMOTE:-${OWNTONE_USER}@${OWNTONE_HOST}}"
OWNTONE_SSH_PORT="${OWNTONE_SSH_PORT:-22}"
OWNTONE_CONNECT_TIMEOUT="${OWNTONE_CONNECT_TIMEOUT:-3}"

MUSIC_SOURCE="${MUSIC_SOURCE:-${HOME}/Music/Music/Media.localized/Music/}"
MUSIC_DEST="${MUSIC_DEST:-${OWNTONE_REMOTE}:/media/pi/USB/Music/}"
PHOTOS_SOURCE="${PHOTOS_SOURCE:-${HOME}/Pictures/Photos Library.photoslibrary/}"
PHOTOS_DEST="${PHOTOS_DEST:-${OWNTONE_REMOTE}:/media/pi/USB/Pictures/}"

reachability_host="${OWNTONE_REMOTE#*@}"

if ! /usr/bin/nc -z -G "$OWNTONE_CONNECT_TIMEOUT" "$reachability_host" "$OWNTONE_SSH_PORT" >/dev/null 2>&1; then
	printf '[INFO] %s Host %s:%s is unreachable (off-network); skipping media sync.\n' \
		"$(date '+%Y-%m-%d %H:%M:%S')" "$reachability_host" "$OWNTONE_SSH_PORT"
	exit 0
fi

sync_source() {
	local label="$1"
	local source_dir="$2"
	local dest_target="$3"

	if [[ ! -d "$source_dir" ]]; then
		printf '[WARN] %s %s source directory not found; skipping: %s\n' \
			"$(date '+%Y-%m-%d %H:%M:%S')" "$label" "$source_dir" >&2
		return 0
	fi

	printf '[INFO] %s Syncing %s: %s -> %s\n' \
		"$(date '+%Y-%m-%d %H:%M:%S')" "$label" "$source_dir" "$dest_target"
	rsync -av --del -e "ssh -p ${OWNTONE_SSH_PORT} -o BatchMode=yes -o ConnectTimeout=${OWNTONE_CONNECT_TIMEOUT}" "${source_dir%/}/" "$dest_target"
}

sync_source "Music" "$MUSIC_SOURCE" "$MUSIC_DEST"
sync_source "Photos Library" "$PHOTOS_SOURCE" "$PHOTOS_DEST"

printf '[INFO] %s Owntone media sync completed.\n' "$(date '+%Y-%m-%d %H:%M:%S')"
