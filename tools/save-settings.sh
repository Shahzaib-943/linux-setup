#!/usr/bin/env bash
# Copies this machine's current GNOME settings into config/dconf/, so the repo
# keeps up when you change something in Settings or an extension's preferences.
# Each file name is a dconf path: org.gnome.shell.keybindings.ini <- /org/gnome/shell/keybindings/
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/config/dconf"
STATE_KEYS="window-size|window-maximized"

for file in "$DIR"/*.ini; do
  name=$(basename "$file" .ini)
  # Leave out keys that only record window state, not a choice you made.
  dconf dump "/${name//.//}/" | grep -vE "^($STATE_KEYS)=" > "$file"
  echo "saved $name"
done
echo
echo "Review the changes with: git diff config/"
echo "To track a new dconf path, create an empty config/dconf/<path.with.dots>.ini and run this again."
