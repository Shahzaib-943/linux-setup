# description: Docker Engine + Compose, from Docker's own apt repository; lets you run docker without sudo
log "Docker"

if has_cmd docker; then
  skip "Docker is already installed"
else
  has_cmd apt-get || { warn "no apt here; install Docker yourself: https://docs.docker.com/engine/install/"; exit 0; }

  # Steps from https://docs.docker.com/engine/install/ubuntu/
  apt_install ca-certificates curl
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc

  codename=$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
  sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $codename
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF
  ok "added Docker's apt repository ($codename)"

  apt_refresh_needed
  apt_install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi

# Start Docker now and at every boot.
if systemctl is-enabled --quiet docker 2>/dev/null && systemctl is-active --quiet docker; then
  skip "Docker service already running and enabled"
else
  sudo systemctl enable --now docker
  ok "Docker service started and enabled at boot"
fi

# Membership in the docker group lets you run docker without sudo.
# (This is effectively root access, which is the usual trade-off on a personal machine.)
if id -nG "$USER" | tr ' ' '\n' | grep -qx docker; then
  skip "$USER is already in the docker group"
else
  sudo usermod -aG docker "$USER"
  ok "added $USER to the docker group"
  note "Log out and back in (or reboot) so you can run docker without sudo"
fi
