# linux-setup

My personal setup script for a fresh **Ubuntu (GNOME)** install. After reinstalling Linux,
run one command and get back my tools, extensions, shortcuts and desktop settings.

- **Safe to re-run:** each step checks first and skips what's already done.
- **Modular:** every piece of setup is its own small script, so you can run just one.
- **Settings as files:** desktop settings are saved as plain dconf files, so `git diff` shows what changed.

---

## Quick start on a fresh install

A fresh Ubuntu has `wget` but not `git`, so download the repo as an archive:

```bash
wget -qO- https://github.com/Shahzaib-943/linux-setup/archive/refs/heads/main.tar.gz | tar xz
cd linux-setup-main
./setup.sh
```

Or, if git is already installed:

```bash
git clone https://github.com/Shahzaib-943/linux-setup.git ~/code/personal/linux-setup
cd ~/code/personal/linux-setup
./setup.sh
```

During setup:

1. **Run it as your normal user**, not with `sudo`. It asks for your password when it installs packages.
2. When asked, type your **name and email** for git, and a passphrase for your SSH key (or press Enter for none).
3. If GNOME shows an **"Install extension?"** dialog, click **Install**.
4. If the script ends with **"Log out and back in"**, do that to finish.

---

## What it sets up

| Module | What it does |
|---|---|
| `base` | Installs `git`, `curl` and `wget`. |
| `git` | **Asks for your name and email** for git commits (not stored in this repo), then creates an **SSH key** (`~/.ssh/id_ed25519`) labelled with the computer's name and shows how to add it to GitHub. Skips whatever is already set up, and never replaces an existing key. |
| `extension-manager` | Installs the **Extension Manager** app for browsing and managing GNOME extensions (apt, or Flatpak on non-Ubuntu distros). |
| `clipboard-indicator` | Installs the **Clipboard Indicator** extension:<br>• **Super+V** opens clipboard history<br>• picking an item **pastes it straight away**<br>• the menu opens at the mouse cursor, with a search bar<br>Also moves GNOME's notification list to **Super+M** only, so Super+V isn't taken twice. |
| `dock` | Configures the **Ubuntu Dock**:<br>• click an app to focus it, **click again to minimize it**, and see previews when it has several windows<br>• dock at the bottom, auto-hides<br>• no Trash or drive icons |
| `search` | Sets up search in the overview (press **Super** and type):<br>• results from Calculator, Settings, Files and Brave, in my order<br>• no results from Characters, Clocks or Passwords and Keys<br>• no app store or web results |
| `nautilus-terminal` | In **Files**, press **F4** to open a terminal tab in the current folder (or in the selected folder). Also in right-click → Scripts → Terminal. Elsewhere, Ubuntu's **Ctrl+Alt+T** opens a terminal in your home folder. |
| `nautilus-copy-path` | Adds **Copy Path** to the right-click menu in **Files**, for files, folders and the empty space inside a folder. The path is copied in double quotes, and several selected items go one per line. |
| `terminal` | Sets up the **Ptyxis** terminal: the built-in **VS Code** color palette, dark style and an I-beam cursor. |
| `brave` | Installs the **Brave** browser from Brave's own apt repository, so it updates with `apt upgrade`. Skipped if Brave is already installed (apt, snap or Flatpak). |
| `vscode` | Installs **VS Code** from Microsoft's apt repository. Skipped if VS Code is already installed (apt, snap or Flatpak). |
| `nautilus-vscode` | In **Files**, press **.** (like on GitHub) to open the selected files or folders in VS Code, or the current folder if nothing is selected. Typing a dot in a text box, such as when renaming, still works as usual. Also adds **Open in VS Code** to the right-click menu. |
| `docker` | Installs **Docker Engine** and **Docker Compose** from Docker's apt repository, and adds you to the `docker` group so `docker` works without `sudo` (log out and back in once). To save RAM, Docker **doesn't start at boot**: it starts the first time you run a `docker` command. |
| `tablepro` | Installs **TablePro**, a lightweight app for PostgreSQL, MySQL, SQLite and other databases, from its PPA, so it updates with `apt upgrade`. Needs Ubuntu 26.04 or later. Skipped if TablePro is already installed (apt or Flatpak). |

List them from the terminal:

```bash
./setup.sh --list
```

---

## Usage

```bash
./setup.sh                            # run everything, in order
./setup.sh dock                       # run one module
./setup.sh dock clipboard-indicator   # run several
./setup.sh --list                     # list modules
./setup.sh --help
```

If a module fails, the others still run. At the end you get a summary and the exact command to re-run only the failed ones.

---

## Project structure

```
linux-setup/
├── setup.sh                 # entry point: picks and runs modules
├── lib/
│   └── common.sh            # shared helpers (logging, apt, extensions, dconf)
├── modules/                 # one file per piece of setup, run in number order
│   ├── 00-base.sh
│   ├── 10-extension-manager.sh
│   ├── 15-git.sh
│   ├── 20-clipboard-indicator.sh
│   ├── 30-dock.sh
│   ├── 35-search.sh
│   ├── 40-nautilus-terminal.sh
│   ├── 42-nautilus-copy-path.sh
│   ├── 45-terminal.sh
│   ├── 50-brave.sh
│   ├── 60-vscode.sh
│   ├── 65-nautilus-vscode.sh
│   ├── 70-docker.sh
│   └── 75-tablepro.sh
├── config/
│   ├── nautilus/
│   │   ├── Terminal         # the F4 script for Files
│   │   ├── copy_path.py     # the Copy Path extension for Files
│   │   └── open_in_vscode.py # the Open in VS Code extension for Files
│   └── dconf/               # saved GNOME settings
│       ├── org.gnome.Ptyxis.ini
│       ├── org.gnome.desktop.search-providers.ini
│       ├── org.gnome.shell.extensions.clipboard-indicator.ini
│       ├── org.gnome.shell.extensions.dash-to-dock.ini
│       └── org.gnome.shell.keybindings.ini
└── tools/
    └── save-settings.sh     # copies this machine's current settings into config/
```

---

## Keeping settings up to date

Settings are stored in `config/dconf/`. Each file's **name is the dconf path** it applies to:

| File | dconf path |
|---|---|
| `org.gnome.shell.keybindings.ini` | `/org/gnome/shell/keybindings/` |
| `org.gnome.shell.extensions.dash-to-dock.ini` | `/org/gnome/shell/extensions/dash-to-dock/` |

Only the keys in a file are applied. Every other setting stays as it is.

When you change something in GNOME Settings or an extension's preferences, copy it into the repo:

```bash
tools/save-settings.sh
git diff config/            # check what changed
git commit -am "Update settings"
```

**To track a new group of settings,** for example fonts and themes under `/org/gnome/desktop/interface/`:

```bash
touch config/dconf/org.gnome.desktop.interface.ini
tools/save-settings.sh
```

Then apply it from a module with `load_dconf org.gnome.desktop.interface`.

To find where a setting lives, run `dconf watch /` in a terminal and change the setting. The path appears as you change it.

---

## Adding a new module

Create `modules/NN-name.sh`. The number `NN` sets the run order, and `name` is what you type after `./setup.sh`.

```bash
# description: One line shown by ./setup.sh --list
require_gnome                               # optional: skip on non-GNOME desktops
log "My thing"

apt_install some-package another-package    # installs only what's missing
gnome_ext_install some-uuid@author.com      # GNOME extension from extensions.gnome.org
gnome_ext_enable  some-uuid@author.com
load_dconf org.gnome.desktop.interface      # applies config/dconf/org.gnome.desktop.interface.ini
```

Modules are plain bash, run with `set -euo pipefail`, and don't need a shebang or `chmod +x`.

### Helpers in `lib/common.sh`

| Helper | Purpose |
|---|---|
| `log`, `ok`, `skip`, `warn`, `die` | Formatted output |
| `note "text"` | Message shown once at the end, e.g. "log out to finish" |
| `has_cmd NAME` | Whether a command exists |
| `require_gnome` | Skip this module when not on GNOME |
| `has_schema SCHEMA` | Whether a gsettings schema is installed |
| `apt_install PKG...` | Install missing packages (runs `apt-get update` once per run) |
| `apt_refresh_needed` | Call after adding an apt repository, so the next `apt_install` updates package lists again |
| `is_flatpak_installed ID` | Whether a Flatpak app is installed |
| `fetch URL [FILE]` | Download with curl or wget |
| `gnome_ext_install UUID` | Install a GNOME extension for this GNOME version |
| `gnome_ext_enable UUID` | Enable it now, or at next login if it isn't loaded yet |
| `load_dconf NAME` | Apply `config/dconf/NAME.ini` |

---

## Requirements

- Ubuntu or another Debian-based distro (needs `apt`) with the **GNOME** desktop.
  On other distros, the GNOME parts still work but you install packages yourself.
- A graphical session. Run it from a terminal on the desktop, not over SSH, because it changes your desktop settings.

Tested on Ubuntu 26.04 with GNOME 50.

---

## Troubleshooting

**Super+V doesn't open the clipboard.**
Log out and back in. On Wayland, a newly installed extension only loads after you log in again.
Check that it's enabled in **Extension Manager**.

**"has no release for GNOME NN".**
The extension hasn't been updated for your GNOME version yet. Check its page on
[extensions.gnome.org](https://extensions.gnome.org) or try again later.

**"Run this as your normal user".**
You ran it with `sudo`. Run `./setup.sh` without it.

**The dock module says "skipping".**
Your desktop doesn't have Ubuntu Dock or Dash to Dock. Install **Dash to Dock** from Extension Manager and re-run `./setup.sh dock`.
