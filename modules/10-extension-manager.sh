# description: Extension Manager app for browsing and installing GNOME extensions
require_gnome
log "Extension Manager"

if has_cmd apt-get; then
  apt_install gnome-shell-extension-manager
elif has_cmd flatpak; then
  if flatpak info com.mattjakeman.ExtensionManager >/dev/null 2>&1; then
    skip "already installed"
  else
    flatpak install -y flathub com.mattjakeman.ExtensionManager
    ok "installed from Flathub"
  fi
else
  warn "no apt or flatpak; install Extension Manager yourself"
fi
