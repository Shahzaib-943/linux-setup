# description: Brave browser, from Brave's own apt repository (skipped if already installed)
log "Brave browser"

if has_cmd brave-browser || has_cmd brave || is_flatpak_installed com.brave.Browser; then
  skip "Brave is already installed"
  exit 0
fi
has_cmd apt-get || { warn "no apt here; install Brave yourself from https://brave.com/linux/"; exit 0; }

# Steps from https://brave.com/linux/ (release channel)
apt_install curl
base="https://brave-browser-apt-release.s3.brave.com"
sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg "$base/brave-browser-archive-keyring.gpg"
sudo curl -fsSLo /etc/apt/sources.list.d/brave-browser-release.sources "$base/brave-browser.sources"
ok "added Brave's apt repository"

apt_refresh_needed
apt_install brave-browser
