# description: Clipboard history: Super+V opens it, picking an item pastes it
require_gnome
log "Clipboard Indicator"

UUID="clipboard-indicator@tudmotu.com"
gnome_ext_install "$UUID"
gnome_ext_enable "$UUID"

# GNOME binds Super+V to the notification list by default. Keep only Super+M for
# that so Super+V is free for the clipboard.
load_dconf org.gnome.shell.keybindings

# Super+V shortcut, paste-on-select, open at cursor, and which buttons show.
# Change in the extension's settings, then run tools/save-settings.sh to update the repo.
load_dconf org.gnome.shell.extensions.clipboard-indicator
