# Autopilot Linux Installer

A polished, interactive, and distro-agnostic terminal software installer for Linux. Built with pure Bash, it provides a professional TUI (Terminal User Interface) with no external dependencies like `dialog` or `whiptail`.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Shell](https://img.shields.io/badge/shell-bash-green.svg)

## Features

- **Interactive TUI**: Keyboard-only navigation (↑ ↓ ← →), space to select, enter to install.
- **Distro Agnostic**: Automatically detects `apt`, `dnf`, `pacman`, `zypper`, `apk`, and `xbps`.
- **Flatpak Integration**: Automatically detects/setups Flatpak and Flathub, unlocking dozens of additional apps.
- **Full System Upgrade**: Optional full system maintenance step.
- **Visual Progress Bar**: Real-time feedback with download speed indicators for Flatpak installs.
- **Scrollable Menus**: Handles large lists of software gracefully.
- **Restores Terminal**: Safely handles EXIT/CTRL+C to restore your terminal cursor and state.

## Quick Start

You can run the script directly from GitHub with:

```bash
curl -fsSL https://raw.githubusercontent.com/gkapelakos/Autopilot-Linux-Script/main/autopilot.sh | bash
```

*Note: Always inspect scripts from the internet before running them.*

## Usage

1. **Navigate**: Use the Arrow Keys to move between software items and categories.
2. **Select**: Press `Space` to toggle selections (indicated by a `✔`).
3. **Confirm**: Press `Enter` to start the installation of all selected items.
4. **Quit**: Press `Q` at any time to exit safely.

## Requirements

- **Bash 4.0+**
- **tput** (Standard on most Linux distributions)
- **sudo** permissions (The script will prompt for your password before installation begins)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
