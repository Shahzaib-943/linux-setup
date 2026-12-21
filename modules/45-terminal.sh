# description: Terminal (Ptyxis): VS Code colors, dark style, I-beam cursor
require_gnome
log "Terminal"

if ! has_schema org.gnome.Ptyxis; then
  skip "Ptyxis isn't installed, skipping"
  exit 0
fi

# The profile and its palette ('Vs Code' is built into Ptyxis, no file needed).
# Change in Ptyxis preferences, then run tools/save-settings.sh to update the repo.
load_dconf org.gnome.Ptyxis
