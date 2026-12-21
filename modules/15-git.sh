# description: Git name and email (asks you), and an SSH key labelled with this computer's name
log "Git and SSH key"

has_cmd git || apt_install git
has_cmd ssh-keygen || apt_install openssh-client

# Questions need a keyboard: skip this module when setup runs without a terminal.
if ! { : < /dev/tty; } 2>/dev/null; then
  warn "no terminal to ask questions in, skipping"
  note "Run ./setup.sh git in a terminal to set your git name, email and SSH key."
  exit 0
fi

# ask "Question" -> prints the answer (asks again while it's empty)
ask() {
  local answer=""
  while [[ -z "$answer" ]]; do
    read -r -p "  $1: " answer < /dev/tty
  done
  printf '%s\n' "$answer"
}

# ---------- name and email (kept out of this public repo: asked for on each new machine) ----------
name=$(git config --global --get user.name || true)
if [[ -n "$name" ]]; then
  skip "git name already set: $name"
else
  name=$(ask "Your name for git commits")
  git config --global user.name "$name"
  ok "git name set: $name"
fi

email=$(git config --global --get user.email || true)
if [[ -n "$email" ]]; then
  skip "git email already set"
else
  email=$(ask "Your email for git commits")
  while [[ "$email" != *@*.* ]]; do
    warn "that doesn't look like an email address"
    email=$(ask "Your email for git commits")
  done
  git config --global user.email "$email"
  ok "git email set"
fi
skip "to change them later: git config --global user.name \"New Name\" (or user.email)"

# ---------- SSH key ----------
key="$HOME/.ssh/id_ed25519"
if [[ -e "$key" ]]; then
  skip "SSH key already exists ($key), leaving it alone"
  exit 0
fi

mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
label=$(hostname)
log "Creating an SSH key labelled \"$label\""
echo "  ssh-keygen asks for a passphrase: type one to protect the key, or press Enter twice for none."
ssh-keygen -t ed25519 -C "$label" -f "$key" < /dev/tty
ok "created $key"

echo
echo "  Your public key (safe to share):"
echo
sed 's/^/    /' "$key.pub"
echo
note "Add your SSH key to GitHub: copy the output of  cat ~/.ssh/id_ed25519.pub  into https://github.com/settings/ssh/new"
