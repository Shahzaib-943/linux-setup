# description: Files: adds "Copy Path" to the right-click menu
require_gnome
log "Files: Copy Path in the right-click menu"

has_cmd nautilus || { skip "Files (nautilus) not installed, skipping"; exit 0; }

src="$CONFIG_DIR/nautilus/copy_path.py"
dest="$HOME/.local/share/nautilus-python/extensions/copy_path.py"

if has_cmd dpkg-query && dpkg-query -W -f='${Status}' python3-nautilus 2>/dev/null | grep -qx "install ok installed" \
   && cmp -s "$src" "$dest"; then
  skip "Copy Path is already set up"
  exit 0
fi

# Lets Files load extensions written in Python.
apt_install python3-nautilus
install -D -m 644 "$src" "$dest"
ok "installed the Copy Path extension"

# Files loads extensions only at startup.
nautilus -q 2>/dev/null || true
note "Open Files again to see Copy Path in the right-click menu."
