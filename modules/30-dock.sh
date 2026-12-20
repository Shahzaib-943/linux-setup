# description: Ubuntu Dock: click an open app's icon again to minimize it, dock at bottom, auto-hide
require_gnome
log "Dock"

if ! has_schema org.gnome.shell.extensions.dash-to-dock; then
  skip "Ubuntu Dock / Dash to Dock not installed, skipping"
  exit 0
fi

# click-action='focus-minimize-or-previews':
#   click an app to focus it, click again to minimize it,
#   and when it has several windows, show previews to pick one.
# dock-fixed=false auto-hides the dock; dock-position puts it at the bottom.
load_dconf org.gnome.shell.extensions.dash-to-dock
