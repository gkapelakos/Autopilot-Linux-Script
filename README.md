# Autopilot

Choose software for a Linux machine, review what will change, then apply it.
Autopilot checks for installed packages and shows which ones it will skip.

```bash
git clone https://github.com/gkapelakos/Autopilot-Linux-Script.git
cd Autopilot-Linux-Script
./autopilot.sh --dry-run
```

Preview mode writes a session log under `./logs/`. It never requests sudo or
installs packages. Run `./autopilot.sh` for live mode.

```text
  AUTOPILOT    /    PREVIEW    /    1 selected
  Debian GNU/Linux 12   /   apt
------------------------------------------------
  < System >   2/9    Item 1/26
  [x] Htop
  [ ] Btop++
  [ ] Neofetch
  [ ] Fastfetch
------------------------------------------------
  ID   htop
  Arrows move   Space toggle   P profiles
  Enter review   Q quit
```

Use left and right to change categories, up and down to move within a list.
Vim keys work too. **P** adds a profile to your selection. **P** then **4**
clears it. Select Flatpak setup to reveal Flathub categories on a machine
without Flatpak.

**Enter** opens a review in the normal terminal so long lists stay in scrollback.
In live mode, type **y** and press Enter to apply. A blank answer returns to
the menu. Check system actions carefully. Upgrades and cleanup can replace
or remove packages. Autopilot does not roll back earlier steps after a failure.

## Requirements

Use Bash 4.2+, tput, stty and a controlling terminal at least 48 columns by
10 rows. After resizing, press a navigation key to redraw. Live installation
requires sudo. Font installation also needs curl or wget and unzip.

Autopilot detects apt, dnf, pacman, zypper, apk and xbps. Package names and
availability vary between distributions. Preview checks installed status,
without resolving dependencies or checking repository availability.

Use `--debug` for diagnostic output. Run `--update` separately from a Git
checkout on main to check for a fast-forward update.

## Terminal tests

With Python 3 and pexpect installed, run `python3 tests/terminal.py` from the
checkout. The piped launch test serves local modules through a curl stub.

[Contributing](CONTRIBUTING.md) · [MIT licence](LICENSE)
