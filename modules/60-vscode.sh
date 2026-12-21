# description: VS Code, from Microsoft's apt repository (skipped if already installed)
log "VS Code"

if has_cmd code || is_flatpak_installed com.visualstudio.code; then
  skip "VS Code is already installed ($(command -v code || echo flatpak))"
  exit 0
fi
has_cmd apt-get || { warn "no apt here; install VS Code yourself from https://code.visualstudio.com/"; exit 0; }

# Steps from https://code.visualstudio.com/docs/setup/linux
apt_install wget gpg
fetch https://packages.microsoft.com/keys/microsoft.asc \
  | sudo gpg --dearmor --yes -o /usr/share/keyrings/microsoft.gpg

if [[ ! -e /etc/apt/sources.list.d/vscode.list ]]; then
  sudo tee /etc/apt/sources.list.d/vscode.sources >/dev/null <<'SRC'
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64,arm64
Signed-By: /usr/share/keyrings/microsoft.gpg
SRC
fi
ok "added Microsoft's apt repository"

# The package asks whether to add its own copy of the repository; we just did, so say no
# (this also stops the install from pausing on that question).
echo "code code/add-microsoft-repo boolean false" | sudo debconf-set-selections

apt_refresh_needed
apt_install code
