# description: TablePro database app (PostgreSQL, MySQL, SQLite...), from its PPA (skipped if already installed)
log "TablePro"

if has_cmd tablepro || is_flatpak_installed app.tablepro.TablePro; then
  skip "TablePro is already installed"
  exit 0
fi

# The PPA only has packages for Ubuntu 26.04 and later (the app needs GNOME 50 libraries).
distro=$(. /etc/os-release && echo "$ID")
version=$(. /etc/os-release && echo "${VERSION_ID:-0}")
if [[ "$distro" != ubuntu ]] || ! dpkg --compare-versions "$version" ge 26.04; then
  warn "TablePro's PPA needs Ubuntu 26.04 or later; use the Flatpak from https://tablepro.app/download#linux"
  exit 0
fi

# Steps from https://tablepro.app/download#linux
apt_install software-properties-common
sudo add-apt-repository -y --no-update ppa:tablepro/tablepro
ok "added TablePro's PPA"

apt_refresh_needed
apt_install tablepro
