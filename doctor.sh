#!/bin/bash

usage() {
	printf 'Usage: %s [--disk|--clean|--help]\n' "$0"
}

if [[ $# -gt 1 ]]; then
	usage >&2
	exit 2
fi

case "${1:-}" in
"" | --disk | --clean) ;;
-h | --help)
	usage
	exit 0
	;;
*)
	usage >&2
	exit 2
	;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/lib/lib.sh"

if [[ -f "$SCRIPT_DIR/.env" ]]; then
	# shellcheck source=/dev/null
	source "$SCRIPT_DIR/.env"
fi

case "${1:-}" in
--disk)
	source "$SCRIPT_DIR/lib/disk.sh" || exit 1
	disk_diagnostic
	exit $?
	;;
--clean)
	source "$SCRIPT_DIR/lib/cleanup.sh" || exit 1
	cleanup_menu
	exit $?
	;;
esac

# Check dependencies across all Brewfiles
EXIT_CODE=0

brew bundle check --file="$SCRIPT_DIR/install/Brewfile" || EXIT_CODE=1
brew bundle check --file="$SCRIPT_DIR/install/CaskBrewfile" || EXIT_CODE=1
if is_personal_job_enabled "${ENABLE_MAS_BREWFILE:-}"; then
	brew bundle check --file="$SCRIPT_DIR/install/MasBrewfile" || EXIT_CODE=1
fi
brew bundle check --file="$SCRIPT_DIR/install/VscodeBrewfile" || EXIT_CODE=1
if [ -f "$SCRIPT_DIR/install/ProfessionalBrewfile" ]; then
	brew bundle check --file="$SCRIPT_DIR/install/ProfessionalBrewfile" || EXIT_CODE=1
fi

CLEANUP_FILES=("$SCRIPT_DIR/install/Brewfile" "$SCRIPT_DIR/install/CaskBrewfile" "$SCRIPT_DIR/install/MasBrewfile" "$SCRIPT_DIR/install/VscodeBrewfile")
if [ -f "$SCRIPT_DIR/install/ProfessionalBrewfile" ]; then
	CLEANUP_FILES+=("$SCRIPT_DIR/install/ProfessionalBrewfile")
fi

cat "${CLEANUP_FILES[@]}" | brew bundle cleanup --file=- # --force

exit "$EXIT_CODE"
