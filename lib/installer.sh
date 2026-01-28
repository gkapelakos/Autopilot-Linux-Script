#!/usr/bin/env bash

# Installation Logic Module

# Check if application is already installed
is_installed() {
    local app=$1
    log "DEBUG" "Checking if $app is installed..."
    
    # Handle custom actions
    if [[ "$app" == "full-upgrade" || "$app" == "system-cleanup" || "$app" == "install-nerd-fonts" || "$app" == "flatpak-setup" ]]; then
        return 1 # Treat as not installed to allow execution
    fi

    # Handle Flatpaks
    if [[ "$app" == com.* || "$app" == org.* || "$app" == net.* || "$app" == io.* || "$app" == us.* ]]; then
        if command -v flatpak &>/dev/null; then
            flatpak list --installed | grep -q "$app" && return 0
        fi
        return 1
    fi

    # Handle Native Packages
    case "$PKG_MGR" in
        apt) dpkg-query -W -f='${Status}' "$app" 2>/dev/null | grep -q "ok installed" && return 0 ;;
        dnf) rpm -q "$app" &>/dev/null && return 0 ;;
        pacman) pacman -Qi "$app" &>/dev/null && return 0 ;;
        zypper) rpm -q "$app" &>/dev/null && return 0 ;;
        apk) apk info -e "$app" &>/dev/null && return 0 ;;
        xbps) xbps-query -R "$app" &>/dev/null && return 0 ;;
    esac

    return 1
}

# System Upgrade Action
run_system_upgrade() {
    log "INFO" "Running system upgrade..."
    if [[ "$DRY_RUN" == "true" ]]; then
        log "DRY-RUN" "Would run system upgrade for $PKG_MGR"
        return 0
    fi

    case "$PKG_MGR" in
        apt) sudo apt-get update && sudo apt-get full-upgrade -y ;;
        dnf) sudo dnf upgrade -y ;;
        pacman) sudo pacman -Syu --noconfirm ;;
        zypper) sudo zypper dup -y ;;
        apk) sudo apk upgrade ;;
        xbps) sudo xbps-install -Su -y ;;
    esac
}

# System Cleanup Action
run_system_cleanup() {
    log "INFO" "Running system cleanup..."
    if [[ "$DRY_RUN" == "true" ]]; then
        log "DRY-RUN" "Would run system cleanup for $PKG_MGR"
        return 0
    fi

    case "$PKG_MGR" in
        apt) sudo apt-get autoremove -y && sudo apt-get autoclean ;;
        dnf) sudo dnf autoremove -y && sudo dnf clean all ;;
        pacman) sudo pacman -Rns $(pacman -Qdtq) --noconfirm 2>/dev/null; sudo pacman -Sc --noconfirm ;;
        zypper) sudo zypper clean --all ;;
        apk) log "INFO" "Skipping cleanup for apk" ;;
        xbps) sudo xbps-remove -Oy ;;
    esac
}

# Install Nerd Fonts Action
run_nerd_fonts_install() {
    log "INFO" "Installing JetBrains Mono Nerd Font..."
    if [[ "$DRY_RUN" == "true" ]]; then
        log "DRY-RUN" "Would install Nerd Fonts"
        return 0
    fi

    local font_dir="$HOME/.local/share/fonts"
    mkdir -p "$font_dir"
    local font_url="https://github.com/ryanoasis/nerd-fonts/releases/download/v3.1.1/JetBrainsMono.zip"
    
    if command -v curl &>/dev/null; then
        curl -fLo "$font_dir/JetBrainsMono.zip" "$font_url"
    elif command -v wget &>/dev/null; then
        wget -O "$font_dir/JetBrainsMono.zip" "$font_url"
    else
        log "ERROR" "Neither curl nor wget found. Cannot download fonts."
        return 1
    fi
    
    if [[ -f "$font_dir/JetBrainsMono.zip" ]]; then
        if command -v unzip &>/dev/null; then
            unzip -o "$font_dir/JetBrainsMono.zip" -d "$font_dir" >/dev/null 2>&1
            rm "$font_dir/JetBrainsMono.zip"
            if command -v fc-cache &>/dev/null; then
                fc-cache -f "$font_dir"
            fi
        else
            log "ERROR" "unzip not found. Cannot extract fonts."
            return 1
        fi
    fi
}

# Flatpak Setup Action
run_flatpak_setup() {
    log "INFO" "Setting up Flatpak..."
    if [[ "$DRY_RUN" == "true" ]]; then
        log "DRY-RUN" "Would setup Flatpak and Flathub"
        return 0
    fi

    if ! command -v flatpak &>/dev/null; then
        $INSTALL_CMD flatpak
    fi
    sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    FLATPAK_INSTALLED=true
}

# Native Package Installation
install_native_packages() {
    local pkgs=("$@")
    if [[ ${#pkgs[@]} -eq 0 ]]; then return 0; fi

    log "INFO" "Installing native packages: ${pkgs[*]}"
    if [[ "$DRY_RUN" == "true" ]]; then
        log "DRY-RUN" "Would install native packages: ${pkgs[*]}"
        return 0
    fi

    $INSTALL_CMD "${pkgs[@]}"
}

# Flatpak Installation
install_flatpak_app() {
    local app=$1
    log "INFO" "Installing Flatpak app: $app"
    if [[ "$DRY_RUN" == "true" ]]; then
        log "DRY-RUN" "Would install Flatpak app: $app"
        return 0
    fi

    local cmd="flatpak install -y flathub $app"
    if command -v stdbuf &>/dev/null; then
        cmd="stdbuf -oL $cmd"
    fi

    ($cmd 2>&1) | while read -r line; do
        if [[ "$line" =~ ([0-9.]+\ [KMG]B/s) ]]; then
            speed="${BASH_REMATCH[1]}"
            # We can't easily update the outer UI progress from here without a pipe or shared state
            # but we log it.
            log "DEBUG" "Download speed for $app: $speed"
        fi
    done
}
