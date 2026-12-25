# description: Overview search: choose which apps show results, and their order; no app store or web results
require_gnome
log "Search"

# Which apps show results when you press Super and type, and in what order.
# Change in Settings > Search, then run tools/save-settings.sh to update the repo.
load_dconf org.gnome.desktop.search-providers

# Ubuntu adds app store and web results through two built-in extensions.
for uuid in snapd-search-provider@canonical.com web-search-provider@ubuntu.com; do
  if ! ext_dir "$uuid" >/dev/null; then
    skip "$uuid not installed"
  elif gnome-extensions disable "$uuid"; then
    ok "disabled $uuid"
  else
    warn "couldn't disable $uuid; turn it off in Extension Manager"
  fi
done
