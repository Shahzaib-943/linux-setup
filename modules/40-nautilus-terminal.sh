# description: Files: press F4 to open a terminal tab in the current folder
require_gnome
log "Files: F4 opens a terminal here"

has_cmd nautilus || { skip "Files (nautilus) not installed, skipping"; exit 0; }

scripts_dir="$HOME/.local/share/nautilus/scripts"
accels="$HOME/.config/nautilus/scripts-accels"
mkdir -p "$scripts_dir" "$(dirname "$accels")"

install -m 755 "$CONFIG_DIR/nautilus/Terminal" "$scripts_dir/Terminal"
ok "installed script (also in right-click > Scripts > Terminal)"

# scripts-accels lines are "<key> <script name>". Drop any old F4 line, then add ours.
touch "$accels"
sed -i -e '/^F4[[:space:]]/d' -e '/[[:space:]]Terminal$/d' "$accels"
echo "F4 Terminal" >> "$accels"
ok "bound F4"

# Files reads the shortcut only at startup.
nautilus -q 2>/dev/null || true
note "Open Files again for the F4 shortcut to take effect."
