#!/usr/bin/env bash

# OS and Package Manager Detection
detect_pkg_manager() {
    log "INFO" "Detecting package manager..."
    if command -v apt-get &>/dev/null; then
        PKG_MGR="apt"; INSTALL_CMD="sudo apt-get install -y"; CHECK_CMD="dpkg -s"
    elif command -v dnf &>/dev/null; then
        PKG_MGR="dnf"; INSTALL_CMD="sudo dnf install -y"; CHECK_CMD="rpm -q"
    elif command -v pacman &>/dev/null; then
        PKG_MGR="pacman"; INSTALL_CMD="sudo pacman -S --noconfirm"; CHECK_CMD="pacman -Qi"
    elif command -v zypper &>/dev/null; then
        PKG_MGR="zypper"; INSTALL_CMD="sudo zypper install -y"; CHECK_CMD="rpm -q"
    elif command -v apk &>/dev/null; then
        PKG_MGR="apk"; INSTALL_CMD="sudo apk add"; CHECK_CMD="apk info -e"
    elif command -v xbps-install &>/dev/null; then
        PKG_MGR="xbps"; INSTALL_CMD="sudo xbps-install -y"; CHECK_CMD="xbps-query -R"
    else
        error_exit "Unsupported package manager. Autopilot currently supports: apt, dnf, pacman, zypper, apk, xbps."
    fi
    log "INFO" "Detected package manager: $PKG_MGR"
}

check_flatpak_status() {
    log "INFO" "Checking Flatpak status..."
    if command -v flatpak &>/dev/null; then
        FLATPAK_INSTALLED=true
        log "INFO" "Flatpak is installed."
    else
        FLATPAK_INSTALLED=false
        log "INFO" "Flatpak is not installed."
    fi
}

get_distro_info() {
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        DISTRO_NAME=$NAME
        DISTRO_VERSION=$VERSION_ID
    else
        DISTRO_NAME="Unknown"
        DISTRO_VERSION="Unknown"
    fi
    log "INFO" "Distro: $DISTRO_NAME $DISTRO_VERSION"
}

get_visible_categories() {
    local visible=("${CATEGORIES[@]}")
    if [[ "$FLATPAK_INSTALLED" == "true" || "${SELECTED["flatpak-setup"]:-false}" == "true" ]]; then
        visible+=("${FP_CATEGORIES[@]}")
    fi
    echo "${visible[@]}"
}
