# description: Files: press . to open the selection in VS Code; also adds "Open in VS Code" to the right-click menu
require_gnome
log "Files: Open in VS Code (press . or right-click)"

has_cmd nautilus || { skip "Files (nautilus) not installed, skipping"; exit 0; }

src="$CONFIG_DIR/nautilus/open_in_vscode.py"
dest="$HOME/.local/share/nautilus-python/extensions/open_in_vscode.py"

if has_cmd dpkg-query && dpkg-query -W -f='${Status}' python3-nautilus 2>/dev/null | grep -qx "install ok installed" \
   && cmp -s "$src" "$dest"; then
  skip "Open in VS Code is already set up"
  exit 0
fi

# Lets Files load extensions written in Python.
apt_install python3-nautilus
install -D -m 644 "$src" "$dest"
ok "installed the Open in VS Code extension"

# Files loads extensions only at startup.
nautilus -q 2>/dev/null || true
note "Open Files again to use Open in VS Code (press . or right-click)."
