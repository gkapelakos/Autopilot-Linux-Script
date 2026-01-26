# Autopilot Linux Installer

```text
      ______               __                          __  __              __     
     /      \             /  |                        /  |/  |            /  |    
    /$$$$$$  | __    __  _$$ |_     ______    ______  $$/ $$ |  ______   _$$ |_   
    $$ |__$$ |/  |  /  |/ $$   |   /      \  /      \ /  |$$ | /      \ / $$   |  
    $$    $$ |$$ |  $$ |$$$$$$/   /$$$$$$  |/$$$$$$  |$$ |$$ |/$$$$$$  |$$$$$$/   
    $$$$$$$$ |$$ |  $$ |  $$ | __ $$ |  $$ |$$ |  $$ |$$ |$$ |$$ |  $$ |  $$ | __ 
    $$ |  $$ |$$ \__$$ |  $$ |/  |$$ \__$$ |$$ |__$$ |$$ |$$ |$$ \__$$ |  $$ |/  |
    $$ |  $$ |$$    $$/   $$  $$/ $$    $$/ $$    $$/ $$ |$$ |$$    $$/   $$  $$/ 
    $$/   $$/  $$$$$$/     $$$$/   $$$$$$/  $$$$$$$/  $$/ $$/  $$$$$$/     $$$$/  
                                            $$ |                                  
                                            $$ |                                  
                                            $$/                                   
```

A polished, interactive, and distro-agnostic terminal software installer for Linux. Built with pure Bash, it provides a professional TUI (Terminal User Interface) with no external dependencies like `dialog` or `whiptail`.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Shell](https://img.shields.io/badge/shell-bash-green.svg)

## Features

- **Interactive TUI**: Keyboard-only navigation (↑ ↓ ← →), space to select, enter to install.
- **Distro Agnostic**: Automatically detects and uses `apt`, `dnf`, `pacman`, `zypper`, `apk`, and `xbps`.
- **Flatpak Integration**: Seamlessly sets up Flatpak/Flathub and installs sandboxed apps.
- **System Maintenance**: Built-in options for full system upgrades and cleanups.
- **Visual Feedback**: Real-time progress bars and download speed indicators.
- **Zero Dependencies**: Runs on any fresh install with just `bash` and `curl`.
- **Safe & Robust**: Handles interrupts (SIGINT) gracefully and restores your terminal state.

## Quick Start

You can run the script directly from GitHub with:

```bash
curl -fsSL https://raw.githubusercontent.com/gkapelakos/Autopilot-Linux-Script/main/autopilot.sh | bash
```

*Note: Always inspect scripts from the internet before running them.*

## Supported Applications

The script comes pre-loaded with curated categories of essential software:

### 🖥️ System & Utilities
`htop` `btop` `curl` `wget` `git` `tmux` `zsh` `fish` `fzf` `ripgrep` `bat` `eza` `unzip` `7zip` `vim` `neovim`

### 🎨 Desktop & Creative
`gnome-shell` `kde-plasma` `xfce4` `i3-wm` `sway` `rofi` `dunst` `polybar` `alacritty` `kitty` `terminator` `gimp` `inkscape` `blender` `obs-studio` `kdenlive` `darktable`

### 🛠️ Development
`python3` `nodejs` `npm` `go` `rust` `cargo` `gcc` `make` `cmake` `docker` `docker-compose` `jq` `vscode` `sublime-text` `postman` `android-studio`

### 🌐 Browsers & Social
`firefox` `chromium` `brave` `lynx` `discord` `slack` `telegram` `signal` `zoom` `teams`

### 🎮 Games & Multimedia
`steam` `lutris` `retroarch` `minetest` `vlc` `mpv` `ffmpeg` `spotify` `minecraft-launcher`

## Usage & Actions

The interface is designed for speed and simplicity.

| Key | Action |
| :--- | :--- |
| **Arrow Keys** | Navigate between categories (Left/Right) and items (Up/Down). |
| **Space** | Toggle selection of an item. |
| **Enter** | **Install**: Begin the installation process for selected items. |
| **Q** | **Quit**: Exit the script immediately. |

### Available Actions
1.  **Full System Upgrade**: Select the `[Full System Upgrade]` item in the System category to update all your existing packages before installing new ones.
2.  **Flatpak Setup**: Select `[Enable Flatpak & Flathub]` to automatically install the Flatpak daemon and add the Flathub remote repository.
3.  **Bulk Install**: Select multiple apps across different categories and install them all in one go.

## Requirements

- **Bash 4.0+**
- **tput** (Standard on most Linux distributions)
- **sudo** permissions (The script will prompt for your password before installation begins)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
