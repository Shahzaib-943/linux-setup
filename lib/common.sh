#!/usr/bin/env bash
# Shared helpers. setup.sh sources this once; every module can use these functions.

ROOT_DIR="${ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
CONFIG_DIR="$ROOT_DIR/config"

# ---------- output ----------
if [[ -t 1 ]]; then
  C_BLUE=$'\e[1;34m' C_GREEN=$'\e[1;32m' C_YELLOW=$'\e[1;33m' C_RED=$'\e[1;31m' C_DIM=$'\e[2m' C_OFF=$'\e[0m'
else
  C_BLUE='' C_GREEN='' C_YELLOW='' C_RED='' C_DIM='' C_OFF=''
fi

log()  { printf '%s==>%s %s\n' "$C_BLUE" "$C_OFF" "$*"; }
ok()   { printf '  %s✓%s %s\n' "$C_GREEN" "$C_OFF" "$*"; }
skip() { printf '  %s-%s %s\n' "$C_DIM" "$C_OFF" "$*"; }
warn() { printf '  %s!%s %s\n' "$C_YELLOW" "$C_OFF" "$*" >&2; }
die()  { printf '%s✗%s %s\n' "$C_RED" "$C_OFF" "$*" >&2; exit 1; }

# A message shown once at the very end of setup.sh (e.g. "log out to finish").
note() {
  if [[ -n "${SETUP_NOTES_FILE:-}" ]]; then printf '%s\n' "$*" >> "$SETUP_NOTES_FILE"; else warn "$*"; fi
}

# ---------- checks ----------
has_cmd() { command -v "$1" >/dev/null 2>&1; }

is_gnome() { [[ "${XDG_CURRENT_DESKTOP:-}" == *GNOME* ]] && has_cmd gnome-shell; }

# Use at the top of a module that only makes sense on GNOME.
require_gnome() {
  is_gnome || { skip "not a GNOME session, skipping"; exit 0; }
}

has_schema() { gsettings list-schemas 2>/dev/null | grep -xF "$1" >/dev/null; }

# ---------- downloads ----------
# fetch URL [OUTFILE]   (prints to stdout when OUTFILE is omitted)
fetch() {
  local url="$1" out="${2:--}"
  if has_cmd curl; then curl -fsSL -o "$out" "$url"
  elif has_cmd wget; then wget -qO "$out" "$url"
  else die "need curl or wget to download $url"
  fi
}

# ---------- packages ----------
# apt_install PKG...   installs only what's missing; runs apt-get update once per setup run.
apt_install() {
  has_cmd apt-get || { warn "apt-get not found; install these yourself: $*"; return 1; }
  local missing=() p
  for p in "$@"; do
    [[ "$(dpkg-query -W -f='${Status}' "$p" 2>/dev/null)" == "install ok installed" ]] || missing+=("$p")
  done
  if (( ${#missing[@]} == 0 )); then skip "already installed: $*"; return 0; fi

  local marker="${SETUP_STATE_DIR:-/tmp}/.apt-updated"
  if [[ ! -e "$marker" ]]; then
    apt_disable_install_media
    log "Updating package lists"
    sudo apt-get update
    touch "$marker"
  fi
  sudo apt-get install -y "${missing[@]}"
  ok "installed: ${missing[*]}"
}

# The Ubuntu installer leaves an apt source pointing at the install USB/DVD (file:///cdrom).
# Once that's gone, apt-get update errors out, so switch it off (Enabled: no, nothing deleted).
apt_disable_install_media() {
  local f
  for f in /etc/apt/sources.list.d/*.sources; do
    [[ -f "$f" ]] || continue
    grep -qE '^URIs:.*(file:/+cdrom|cdrom:)' "$f" || continue
    grep -qE '^Enabled:' "$f" && continue
    sudo sed -i '1i Enabled: no' "$f"
    ok "switched off the install-media apt source ($f)"
  done
  if [[ -f /etc/apt/sources.list ]] && grep -qE '^[[:space:]]*deb(-src)?[[:space:]].*cdrom:' /etc/apt/sources.list; then
    sudo sed -i -E 's/^([[:space:]]*deb(-src)?[[:space:]].*cdrom:)/# \1/' /etc/apt/sources.list
    ok "switched off the install-media line in /etc/apt/sources.list"
  fi
}

# apt_refresh_needed   call after adding an apt repository, so the next apt_install
# runs apt-get update again and sees the new packages.
apt_refresh_needed() { rm -f "${SETUP_STATE_DIR:-/tmp}/.apt-updated"; }

# is_flatpak_installed APP_ID
is_flatpak_installed() { has_cmd flatpak && flatpak info "$1" >/dev/null 2>&1; }

# ---------- settings ----------
# load_dconf NAME   applies config/dconf/NAME.ini to the dconf path NAME describes,
# e.g. org.gnome.shell.keybindings -> /org/gnome/shell/keybindings/
# Only the keys in the file change; everything else stays as it is.
load_dconf() {
  local name="$1" file="$CONFIG_DIR/dconf/$1.ini"
  [[ -f "$file" ]] || die "missing settings file: $file"
  dconf load "/${name//.//}/" < "$file"
  ok "applied $name settings"
}

# ---------- GNOME extensions ----------
ext_dir() {
  local d
  for d in "$HOME/.local/share/gnome-shell/extensions/$1" "/usr/share/gnome-shell/extensions/$1"; do
    [[ -d "$d" ]] && { printf '%s\n' "$d"; return 0; }
  done
  return 1
}

# gnome_ext_install UUID   installs from extensions.gnome.org for this GNOME version.
gnome_ext_install() {
  local uuid="$1"
  if ext_dir "$uuid" >/dev/null; then skip "$uuid already installed"; return 0; fi

  # Best way: ask GNOME Shell to install it, so it loads right away with no logout.
  # GNOME shows a confirmation dialog for this.
  local reply=""
  log "Installing $uuid: click Install in the dialog GNOME opens"
  reply=$(gdbus call --session --timeout 300 \
            --dest org.gnome.Shell.Extensions --object-path /org/gnome/Shell/Extensions \
            --method org.gnome.Shell.Extensions.InstallRemoteExtension "$uuid" 2>/dev/null) || true
  if [[ "$reply" == *successful* ]]; then ok "installed $uuid"; return 0; fi
  warn "dialog install didn't complete (${reply:-no reply}); downloading the zip instead"

  # Fallback: download the zip that matches this GNOME version and install it.
  local shell_ver="" info url tmp
  [[ "$(gnome-shell --version)" =~ ([0-9]+) ]] && shell_ver="${BASH_REMATCH[1]}"
  info=$(fetch "https://extensions.gnome.org/extension-info/?uuid=${uuid}&shell_version=${shell_ver}") \
    || die "$uuid has no release for GNOME $shell_ver"
  url=$(python3 -I -c 'import json,sys; print(json.load(sys.stdin)["download_url"])' <<<"$info") \
    || die "unexpected reply from extensions.gnome.org for $uuid"
  tmp=$(mktemp --suffix=.zip)
  fetch "https://extensions.gnome.org${url}" "$tmp"
  gnome-extensions install --force "$tmp"
  rm -f "$tmp"
  ok "installed $uuid"
  note "Log out and back in to load $uuid (on Wayland, GNOME can't load new extensions until then)."
}

# gnome_ext_enable UUID   enables now if GNOME has it loaded, otherwise at next login.
gnome_ext_enable() {
  local uuid="$1"
  if [[ "$(gsettings get org.gnome.shell disable-user-extensions)" == "true" ]]; then
    gsettings set org.gnome.shell disable-user-extensions false
  fi
  if gnome-extensions enable "$uuid" 2>/dev/null; then ok "enabled $uuid"; return 0; fi

  local list
  list=$(gsettings get org.gnome.shell enabled-extensions)
  if [[ "$list" != *"'$uuid'"* ]]; then
    list=$(python3 -I -c '
import ast, sys
items = ast.literal_eval(sys.argv[1].replace("@as ", ""))
items.append(sys.argv[2])
print(str(items))' "$list" "$uuid")
    gsettings set org.gnome.shell enabled-extensions "$list"
  fi
  ok "$uuid will be enabled at next login"
}
