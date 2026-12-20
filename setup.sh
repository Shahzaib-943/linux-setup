#!/usr/bin/env bash
# Sets up a fresh Ubuntu (GNOME) install the way I like it.
# Safe to re-run: each module skips whatever is already done.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export ROOT_DIR
# shellcheck source=lib/common.sh
source "$ROOT_DIR/lib/common.sh"

usage() {
  cat <<EOF
Usage: ./setup.sh [module...]

  (no arguments)   run every module, in order
  module...        run only these, e.g.  ./setup.sh dock clipboard-indicator
  -l, --list       list the modules
  -h, --help       show this help
EOF
}

# modules/20-clipboard-indicator.sh -> clipboard-indicator
module_name() { local b; b=$(basename "$1" .sh); printf '%s\n' "${b#[0-9][0-9]-}"; }
module_desc() { sed -n '/^# description: /{s///p;q}' "$1"; }

ALL=("$ROOT_DIR"/modules/*.sh)

case "${1:-}" in
  -h|--help) usage; exit 0 ;;
  -l|--list)
    for m in "${ALL[@]}"; do printf '  %-22s %s\n' "$(module_name "$m")" "$(module_desc "$m")"; done
    exit 0 ;;
  -*) usage; exit 1 ;;
esac

(( EUID != 0 )) || die "Run this as your normal user, not with sudo. It asks for sudo itself when needed."

selected=()
if (( $# )); then
  for want in "$@"; do
    found=""
    for m in "${ALL[@]}"; do [[ "$(module_name "$m")" == "$want" ]] && found="$m"; done
    [[ -n "$found" ]] || die "unknown module '$want' (see ./setup.sh --list)"
    selected+=("$found")
  done
else
  selected=("${ALL[@]}")
fi

SETUP_STATE_DIR=$(mktemp -d)
SETUP_NOTES_FILE="$SETUP_STATE_DIR/notes"
export SETUP_STATE_DIR SETUP_NOTES_FILE
trap 'rm -rf "$SETUP_STATE_DIR"' EXIT

# Each module runs in its own subshell: one failing doesn't stop the others.
failed=()
for m in "${selected[@]}"; do
  set +e
  ( set -euo pipefail; source "$m" )
  rc=$?
  set -e
  (( rc == 0 )) || { warn "module $(module_name "$m") failed"; failed+=("$(module_name "$m")"); }
done

echo
if [[ -s "$SETUP_NOTES_FILE" ]]; then
  log "To finish:"
  sort -u "$SETUP_NOTES_FILE" | sed 's/^/  • /'
fi
if (( ${#failed[@]} )); then
  die "Failed: ${failed[*]}. Fix the problem and re-run: ./setup.sh ${failed[*]}"
fi
log "All done."
