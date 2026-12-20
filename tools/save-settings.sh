#!/usr/bin/env bash
# Copies this machine's current GNOME settings into config/dconf/, so the repo
# keeps up when you change something in Settings or an extension's preferences.
# Each file name is a dconf path: org.gnome.shell.keybindings.ini <- /org/gnome/shell/keybindings/
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/config/dconf"

for file in "$DIR"/*.ini; do
  name=$(basename "$file" .ini)
  dconf dump "/${name//.//}/" > "$file"
  echo "saved $name"
done
echo
echo "Review the changes with: git diff config/"
echo "To track a new dconf path, create an empty config/dconf/<path.with.dots>.ini and run this again."
