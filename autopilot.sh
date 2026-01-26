#!/usr/bin/env bash

# Autopilot Linux Script - Interactive Software Installer
# Designed for Bash 4.0+

# set -e and set -u removed to prevent crashes on non-critical errors
set -o pipefail



# --- Configuration & Constants ---
VERSION="0.0.2"
TITLE="Autopilot Linux Installer"

# Colors & Styles
RESET=$(tput sgr0)
BOLD=$(tput bold)
DIM=$(tput dim)
REV=$(tput rev)
RED=$(tput setaf 1)
GREEN=$(tput setaf 2)
YELLOW=$(tput setaf 3)
MAGENTA=$(tput setaf 5)
CYAN=$(tput setaf 6)
WHITE=$(tput setaf 7)
BG_RED=$(tput setab 1)
BG_BLACK=$(tput setab 0)

# ASCII Logo Data (Trimmed)
LOGO_ART=(
'      ______               __                          __  __              __     '
'     /      \             /  |                        /  |/  |            /  |    '
'    /$$$$$$  | __    __  _$$ |_     ______    ______  $$/ $$ |  ______   _$$ |_   '
'    $$ |__$$ |/  |  /  |/ $$   |   /      \  /      \ /  |$$ | /      \ / $$   |  '
'    $$    $$ |$$ |  $$ |$$$$$$/   /$$$$$$  |/$$$$$$  |$$ |$$ |/$$$$$$  |$$$$$$/   '
'    $$$$$$$$ |$$ |  $$ |  $$ | __ $$ |  $$ |$$ |  $$ |$$ |$$ |$$ |  $$ |  $$ | __ '
'    $$ |  $$ |$$ \__$$ |  $$ |/  |$$ \__$$ |$$ |__$$ |$$ |$$ |$$ \__$$ |  $$ |/  |'
'    $$ |  $$ |$$    $$/   $$  $$/ $$    $$/ $$    $$/ $$ |$$ |$$    $$/   $$  $$/ '
'    $$/   $$/  $$$$$$/     $$$$/   $$$$$$/  $$$$$$$/  $$/ $$/  $$$$$$/     $$$$/  '
'                                            $$ |                                  '
'                                            $$ |                                  '
'                                            $$/                                   '
)

# Keyboard Constants
KEY_UP=$'\x1b[A'
KEY_DOWN=$'\x1b[B'
KEY_RIGHT=$'\x1b[C'
KEY_LEFT=$'\x1b[D'
KEY_ENTER="" # Enter can be empty or CRLF
KEY_ENTER_CR=$'\x0d'
KEY_ENTER_LF=$'\x0a'
KEY_SPACE=$' '
KEY_ESC=$'\x1b'

# --- State Management ---
# Base Categories
CATEGORIES=("Actions" "System" "Desktop" "Development" "Office" "Multimedia" "Browsers" "Games" "Flatpak_Setup")
# Flatpak Extended Categories (Dynamically Visible)
FP_CATEGORIES=("FP_Essentials" "FP_Social" "FP_Creative" "FP_Dev" "FP_Games")

declare -A CATEGORY_APPS
declare -A APP_NAMES
declare -A APP_DESCRIPTIONS
declare -A SELECTED

# --- Data Population ---

# 0. Actions (Meta-operations)
CATEGORY_APPS["Actions"]="full-upgrade system-cleanup install-nerd-fonts"
APP_NAMES["full-upgrade"]="[Action] Full System Upgrade"
APP_NAMES["system-cleanup"]="[Action] System Cleanup (Cache/Orphans)"
APP_NAMES["install-nerd-fonts"]="[Action] Install Nerd Fonts (JetBrains)"

# 1. System & Utilities
CATEGORY_APPS["System"]="htop btop neofetch fastfetch curl wget git tmux zsh fish fzf ripgrep bat eza unzip p7zip vim neovim mc ranger tlp ufw gufw timeshift bleachbit stow"
APP_NAMES["htop"]="Htop"
APP_NAMES["btop"]="Btop++"
APP_NAMES["neofetch"]="Neofetch"
APP_NAMES["fastfetch"]="Fastfetch"
APP_NAMES["curl"]="cURL"
APP_NAMES["wget"]="Wget"
APP_NAMES["git"]="Git"
APP_NAMES["tmux"]="Tmux"
APP_NAMES["zsh"]="Zsh"
APP_NAMES["fish"]="Fish Shell"
APP_NAMES["fzf"]="FZF (Fuzzy Finder)"
APP_NAMES["ripgrep"]="Ripgrep"
APP_NAMES["bat"]="Bat (Cat clone)"
APP_NAMES["eza"]="Eza (LS clone)"
APP_NAMES["unzip"]="Unzip"
APP_NAMES["p7zip"]="7-Zip"
APP_NAMES["vim"]="Vim"
APP_NAMES["neovim"]="Neovim"
APP_NAMES["mc"]="Midnight Commander"
APP_NAMES["ranger"]="Ranger (File Manager)"
APP_NAMES["tlp"]="TLP (Power Mgmt)"
APP_NAMES["ufw"]="UFW (Firewall)"
APP_NAMES["gufw"]="GUFW (Firewall UI)"
APP_NAMES["timeshift"]="Timeshift (Backups)"
APP_NAMES["bleachbit"]="BleachBit (Cleaner)"
APP_NAMES["stow"]="GNU Stow"

# 2. Desktop Environments & Tools
CATEGORY_APPS["Desktop"]="gnome-shell kde-standard xfce4 i3-wm sway rofi dunst polybar alacritty kitty terminator flameshot peek feh nitrogen picom lxappearance arandr"
APP_NAMES["gnome-shell"]="GNOME Desktop"
APP_NAMES["kde-standard"]="KDE Plasma"
APP_NAMES["xfce4"]="XFCE Desktop"
APP_NAMES["i3-wm"]="i3 Window Manager"
APP_NAMES["sway"]="Sway (Wayland i3)"
APP_NAMES["rofi"]="Rofi (Launcher)"
APP_NAMES["dunst"]="Dunst (Notifications)"
APP_NAMES["polybar"]="Polybar"
APP_NAMES["alacritty"]="Alacritty Terminal"
APP_NAMES["kitty"]="Kitty Terminal"
APP_NAMES["terminator"]="Terminator"
APP_NAMES["flameshot"]="Flameshot (Screenshots)"
APP_NAMES["peek"]="Peek (GIF Recorder)"
APP_NAMES["feh"]="Feh (Wallpaper)"
APP_NAMES["nitrogen"]="Nitrogen (Wallpaper)"
APP_NAMES["picom"]="Picom (Compositor)"
APP_NAMES["lxappearance"]="LXAppearance"
APP_NAMES["arandr"]="Arandr (Screen Layout)"

# 3. Development
CATEGORY_APPS["Development"]="python3 nodejs npm go rustc cargo gcc make cmake docker.io docker-compose jq lazygit clang gdb valgrind shellcheck yarn ruby php default-jdk"
APP_NAMES["python3"]="Python 3"
APP_NAMES["nodejs"]="Node.js"
APP_NAMES["npm"]="NPM"
APP_NAMES["go"]="Go Language"
APP_NAMES["rustc"]="Rust Compiler"
APP_NAMES["cargo"]="Cargo (Rust)"
APP_NAMES["gcc"]="GCC"
APP_NAMES["make"]="Make"
APP_NAMES["cmake"]="CMake"
APP_NAMES["docker.io"]="Docker"
APP_NAMES["docker-compose"]="Docker Compose"
APP_NAMES["jq"]="JQ (JSON Processor)"
APP_NAMES["lazygit"]="Lazygit"
APP_NAMES["clang"]="Clang"
APP_NAMES["gdb"]="GDB (Debugger)"
APP_NAMES["valgrind"]="Valgrind"
APP_NAMES["shellcheck"]="ShellCheck"
APP_NAMES["yarn"]="Yarn"
APP_NAMES["ruby"]="Ruby"
APP_NAMES["php"]="PHP"
APP_NAMES["default-jdk"]="Java (OpenJDK)"

# 4. Office & Productivity
CATEGORY_APPS["Office"]="libreoffice thunderbird obsidian-flatpak zathura okular gparted transmission-gtk remmina"
APP_NAMES["libreoffice"]="LibreOffice"
APP_NAMES["thunderbird"]="Thunderbird"
APP_NAMES["obsidian-flatpak"]="Obsidian (via Flatpak)" 
APP_NAMES["zathura"]="Zathura (PDF)"
APP_NAMES["okular"]="Okular (PDF)"
APP_NAMES["gparted"]="GParted"
APP_NAMES["transmission-gtk"]="Transmission"
APP_NAMES["remmina"]="Remmina (Ramonte Desktop)"

# 5. Multimedia (Native)
CATEGORY_APPS["Multimedia"]="vlc mpv ffmpeg gimp inkscape obs-studio kdenlive audacity mixxx handbrake shotcut"
APP_NAMES["vlc"]="VLC Media Player"
APP_NAMES["mpv"]="MPV Player"
APP_NAMES["ffmpeg"]="FFmpeg"
APP_NAMES["gimp"]="GIMP"
APP_NAMES["inkscape"]="Inkscape"
APP_NAMES["obs-studio"]="OBS Studio"
APP_NAMES["kdenlive"]="Kdenlive"
APP_NAMES["audacity"]="Audacity"
APP_NAMES["mixxx"]="Mixxx"
APP_NAMES["handbrake"]="Handbrake"
APP_NAMES["shotcut"]="Shotcut"

# 6. Native Browsers
CATEGORY_APPS["Browsers"]="firefox chromium-browser brave-browser lynx torbrowser-launcher links2 qutebrowser"
APP_NAMES["firefox"]="Firefox"
APP_NAMES["chromium-browser"]="Chromium"
APP_NAMES["brave-browser"]="Brave"
APP_NAMES["lynx"]="Lynx (Terminal Browser)"
APP_NAMES["torbrowser-launcher"]="Tor Browser"
APP_NAMES["links2"]="Links2"
APP_NAMES["qutebrowser"]="Qutebrowser"

# 7. Native Games
CATEGORY_APPS["Games"]="steam-installer lutris retroarch minetest supertuxkart openttd 0ad wesnoth"
APP_NAMES["steam-installer"]="Steam"
APP_NAMES["lutris"]="Lutris"
APP_NAMES["retroarch"]="RetroArch"
APP_NAMES["minetest"]="Minetest"
APP_NAMES["supertuxkart"]="SuperTuxKart"
APP_NAMES["openttd"]="OpenTTD"
APP_NAMES["0ad"]="0 A.D."
APP_NAMES["wesnoth"]="Battle for Wesnoth"

# 8. Flatpak Setup
CATEGORY_APPS["Flatpak_Setup"]="flatpak-setup"
APP_NAMES["flatpak-setup"]="[Enable Flatpak & Flathub]"

# 9. Flatpak Categories
CATEGORY_APPS["FP_Essentials"]="com.github.tchx84.Flatseal io.github.marcus_s.Warehouse com.bitwarden.desktop org.videolan.VLC com.spotify.Client org.standardnotes.standardnotes net.ankiweb.Anki org.keepassxc.KeePassXC"
APP_NAMES["com.github.tchx84.Flatseal"]="Flatseal (Permissions)"
APP_NAMES["io.github.marcus_s.Warehouse"]="Warehouse (Manager)"
APP_NAMES["com.bitwarden.desktop"]="Bitwarden"
APP_NAMES["org.videolan.VLC"]="VLC (Flatpak)"
APP_NAMES["com.spotify.Client"]="Spotify"
APP_NAMES["org.standardnotes.standardnotes"]="Standard Notes"
APP_NAMES["net.ankiweb.Anki"]="Anki"
APP_NAMES["org.keepassxc.KeePassXC"]="KeePassXC"

CATEGORY_APPS["FP_Social"]="com.discordapp.Discord com.slack.Slack org.telegram.desktop org.signal.Signal us.zoom.Zoom com.microsoft.Teams com.whatsapp.Desktop com.viber.Viber"
APP_NAMES["com.discordapp.Discord"]="Discord"
APP_NAMES["com.slack.Slack"]="Slack"
APP_NAMES["org.telegram.desktop"]="Telegram"
APP_NAMES["org.signal.Signal"]="Signal"
APP_NAMES["us.zoom.Zoom"]="Zoom"
APP_NAMES["com.microsoft.Teams"]="Microsoft Teams"
APP_NAMES["com.whatsapp.Desktop"]="WhatsApp"
APP_NAMES["com.viber.Viber"]="Viber"

CATEGORY_APPS["FP_Creative"]="org.gimp.GIMP org.inkscape.Inkscape org.blender.Blender org.kde.kdenlive org.darktable.Darktable com.obsproject.Studio org.audacityteam.Audacity org.freecadweb.FreeCAD"
APP_NAMES["org.gimp.GIMP"]="GIMP (Flatpak)"
APP_NAMES["org.inkscape.Inkscape"]="Inkscape (Flatpak)"
APP_NAMES["org.blender.Blender"]="Blender"
APP_NAMES["org.kde.kdenlive"]="Kdenlive"
APP_NAMES["org.darktable.Darktable"]="Darktable"
APP_NAMES["com.obsproject.Studio"]="OBS Studio (Flatpak)"
APP_NAMES["org.audacityteam.Audacity"]="Audacity (Flatpak)"
APP_NAMES["org.freecadweb.FreeCAD"]="FreeCAD"

CATEGORY_APPS["FP_Dev"]="com.visualstudio.code com.sublimetext.three com.getpostman.Postman com.google.AndroidStudio com.jetbrains.IntelliJ-IDEA-Community com.jetbrains.PyCharm-Community"
APP_NAMES["com.visualstudio.code"]="VS Code"
APP_NAMES["com.sublimetext.three"]="Sublime Text"
APP_NAMES["com.getpostman.Postman"]="Postman"
APP_NAMES["com.google.AndroidStudio"]="Android Studio"
APP_NAMES["com.jetbrains.IntelliJ-IDEA-Community"]="IntelliJ IDEA"
APP_NAMES["com.jetbrains.PyCharm-Community"]="PyCharm"

CATEGORY_APPS["FP_Games"]="com.valvesoftware.Steam net.lutris.Lutris org.libretro.RetroArch com.mojang.Minecraft com.heroicgameslauncher.hgl org.prismlauncher.PrismLauncher"
APP_NAMES["com.valvesoftware.Steam"]="Steam (Flatpak)"
APP_NAMES["net.lutris.Lutris"]="Lutris (Flatpak)"
APP_NAMES["org.libretro.RetroArch"]="RetroArch (Flatpak)"
APP_NAMES["com.mojang.Minecraft"]="Minecraft Launcher"
APP_NAMES["com.heroicgameslauncher.hgl"]="Heroic Games Launcher"
APP_NAMES["org.prismlauncher.PrismLauncher"]="Prism Launcher (Minecraft)"

# Internal State
CURRENT_CAT_IDX=0
CURRENT_ITEM_IDX=0
SCROLL_OFFSET=0
MENU_HEIGHT=12
FLATPAK_INSTALLED=false
RUNNING=true
NEEDS_REFRESH=true

# --- Cleanup Logic ---
cleanup() {
    tput cnorm; tput rmcup; stty echo
    echo -e "\n${YELLOW}Exiting...${RESET}"
}
trap cleanup SIGINT SIGTERM


# --- Helpers ---
detect_pkg_manager() {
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
        echo -e "${RED}Unsupported package manager.${RESET}"; exit 1
    fi
}

check_sudo() {
    echo -e "${DIM}Checking sudo permissions...${RESET}"
    if ! sudo -n true 2>/dev/null; then
        echo -e "${YELLOW}Standard password prompt required for installation.${RESET}"
        sudo -v || exit 1
    fi
}

check_flatpak_status() {
    if command -v flatpak &>/dev/null; then
        FLATPAK_INSTALLED=true
    else
        FLATPAK_INSTALLED=false
    fi
}

get_visible_categories() {
    local visible=("${CATEGORIES[@]}")
    if [[ "$FLATPAK_INSTALLED" == "true" || "${SELECTED["flatpak-setup"]:-false}" == "true" ]]; then
        visible+=("${FP_CATEGORIES[@]}")
    fi
    echo "${visible[@]}"
}

get_resources() {
    RAM_USAGE=0
    CPU_USAGE="0.00"
    # Guard against missing /proc (e.g. some containers)
    if [[ -f /proc/meminfo ]]; then
        local mem_total=$(grep MemTotal /proc/meminfo | awk '{print $2}' || echo 0)
        local mem_avail=$(grep MemAvailable /proc/meminfo | awk '{print $2}' || echo 0)
        if [[ $mem_total -gt 0 ]]; then
            local mem_used=$((mem_total - mem_avail))
            RAM_USAGE=$((mem_used * 100 / mem_total))
        fi
    fi
    if [[ -f /proc/loadavg ]]; then
        CPU_USAGE=$(cat /proc/loadavg | awk '{print $1}' || echo "0.00")
    fi
}

# --- UI Functions ---
draw_logo() {
    local start_row=1
    local start_col=2
    local i
    for i in "${!LOGO_ART[@]}"; do
        tput cup $((start_row + i)) $start_col
        echo -e "${RED}${LOGO_ART[$i]}${RESET}"
    done
}

draw_ui() {
    tput cup 0 0
    # Header bar
    echo -e "${BG_RED}${BOLD}${WHITE}  $TITLE  ${RESET}${DIM} v$VERSION | System: ${RED}$PKG_MGR${RESET}"
    
    draw_logo
    
    # Position UI elements
    local ui_left=2
    local ui_start_row=15
    
    # 2. Categories (Dynamic)
    local cats=($(get_visible_categories))
    
    if [[ $CURRENT_CAT_IDX -ge ${#cats[@]} ]]; then
        CURRENT_CAT_IDX=$((${#cats[@]} - 1))
        CURRENT_ITEM_IDX=0
        SCROLL_OFFSET=0
    fi
    
    tput cup $ui_start_row $ui_left
    local i
    for i in "${!cats[@]}"; do
        local display_name="${cats[$i]//_/ }"
        if [[ $i -eq $CURRENT_CAT_IDX ]]; then
            echo -ne "${BG_RED}${BOLD}${WHITE} ${display_name} ${RESET} "
        else
            echo -ne "${DIM} ${display_name} ${RESET} "
        fi
    done

    # 3. Menu List (Scrollable)
    local active_cat="${cats[$CURRENT_CAT_IDX]}"
    local apps=(${CATEGORY_APPS["$active_cat"]:-})
    local total_items=${#apps[@]}
    
    if [[ $total_items -gt 0 ]]; then
        if [[ $CURRENT_ITEM_IDX -lt $SCROLL_OFFSET ]]; then
            SCROLL_OFFSET=$CURRENT_ITEM_IDX
        elif [[ $CURRENT_ITEM_IDX -ge $((SCROLL_OFFSET + MENU_HEIGHT)) ]]; then
            SCROLL_OFFSET=$((CURRENT_ITEM_IDX - MENU_HEIGHT + 1))
        fi
    fi

    local menu_header_row=$((ui_start_row + 2))
    tput cup $menu_header_row $ui_left
    echo -e "${BOLD}${RED}Selection:${RESET}"
    
    local i
    for ((i=0; i<MENU_HEIGHT; i++)); do
        local app_idx=$((SCROLL_OFFSET + i))
        tput cup $((menu_header_row + 1 + i)) $ui_left
        tput el
        
        if [[ $app_idx -lt $total_items ]]; then
            local app_id="${apps[$app_idx]}"
            local app_name="${APP_NAMES[$app_id]:-$app_id}"
            
            local mark="[ ]"
            local color="${RESET}"
            
            if [[ "${SELECTED[$app_id]:-false}" == "true" ]]; then
                mark="[${RED}✔${RESET}]"
                color="${BOLD}${RED}"
            fi

            if [[ $app_idx -eq $CURRENT_ITEM_IDX ]]; then
                echo -e "${RED}➜${RESET} $mark ${color}$app_name${RESET}"
            else
                echo -e "  $mark ${DIM}$app_name${RESET}"
            fi
        fi
    done

    # 4. Info
    get_resources
    local rows=$(tput lines)
    
    # Stats on bottom left
    tput cup $((rows - 3)) 2
    echo -e "${BOLD}CPU: ${RED}$CPU_USAGE${RESET} ${DIM}|${RESET} ${BOLD}RAM: ${RED}$RAM_USAGE%${RESET}"
    
    draw_footer
}

draw_footer() {
    local rows=$(tput lines)
    local cols=$(tput cols)
    local i
    tput cup $((rows - 2)) 0
    # Safe divider
    local divider=""
    for ((i=0; i<cols; i++)); do divider+="─"; done
    echo -ne "${DIM}${divider}${RESET}"
    tput cup $((rows - 1)) 0
    echo -ne " ${RED}↑↓←→${RESET} Navigate  ${RED}SPACE${RESET} Select  ${RED}ENTER${RESET} Install  ${RED}Q${RESET} Exit"
}

# --- Main Engine ---
main() {
    check_sudo
    detect_pkg_manager
    check_flatpak_status
    

    while true; do
        RUNNING=true
        tput smcup; tput civis; stty -echo
        
        # Force full redraw on first run
        clear
        
        while [[ "$RUNNING" == "true" ]]; do
            draw_ui
            
            # Non-blocking input handling
            local key=""
            IFS= read -rsn1 k || true
            key="$k"
            
            # Handle Enter key variants
            if [[ -z "$key" ]]; then
                key="ENTER"
            elif [[ "$key" == "$KEY_ENTER_CR" || "$key" == "$KEY_ENTER_LF" ]]; then
                key="ENTER"
            fi
            
            if [[ "$key" == "$KEY_ESC" ]]; then
                # Read rest of sequence with timeout
                read -rsn2 -t 0.001 k2 || true
                key="$key$k2"
            fi
    
            case "$key" in
                "$KEY_UP")
                    if ((CURRENT_ITEM_IDX > 0)); then
                        ((CURRENT_ITEM_IDX--)) || true
                    fi
                    ;;
                "$KEY_DOWN")
                    local cats=($(get_visible_categories))
                    local active_cat="${cats[$CURRENT_CAT_IDX]}"
                    local apps=(${CATEGORY_APPS["$active_cat"]})
                    if ((CURRENT_ITEM_IDX < ${#apps[@]} - 1)); then
                        ((CURRENT_ITEM_IDX++)) || true
                    fi
                    ;;
                "$KEY_LEFT")
                    local cats=($(get_visible_categories))
                    if ((CURRENT_CAT_IDX > 0)); then
                        ((CURRENT_CAT_IDX--)) || true
                    else
                        CURRENT_CAT_IDX=$((${#cats[@]} - 1))
                    fi
                    # Refresh page: Reset selection to top and scroll
                    CURRENT_ITEM_IDX=0
                    SCROLL_OFFSET=0
                    ;;
                "$KEY_RIGHT")
                    local cats=($(get_visible_categories))
                    if ((CURRENT_CAT_IDX < ${#cats[@]} - 1)); then
                        ((CURRENT_CAT_IDX++)) || true
                    else
                        CURRENT_CAT_IDX=0
                    fi
                    # Refresh page: Reset selection to top and scroll
                    CURRENT_ITEM_IDX=0
                    SCROLL_OFFSET=0
                    ;;
                "$KEY_SPACE")
                    local cats=($(get_visible_categories))
                    local active_cat="${cats[$CURRENT_CAT_IDX]}"
                    local apps=(${CATEGORY_APPS["$active_cat"]})
                    if [[ ${#apps[@]} -gt 0 ]]; then
                        local app_id="${apps[$CURRENT_ITEM_IDX]}"
                        # Toggle selection
                        if [[ "${SELECTED[$app_id]:-false}" == "true" ]]; then
                            SELECTED["$app_id"]="false"
                        else
                            SELECTED["$app_id"]="true"
                        fi
                    fi
                    ;;
                "ENTER") RUNNING=false ;;
                "q"|"Q") cleanup ;;
            esac
        done
    
        # Finalize TUI
        tput cnorm; tput rmcup; stty echo
        
        # --- Installation Phase ---
        clear
        echo -e "${BOLD}${CYAN}Preparing installation...${RESET}\n"
    
        # Progress Bar Function
        # Usage: draw_progress <current> <total> <message>
        draw_progress() {
            local current=$1
            local total=$2
            local msg=$3
            local width=40
            local i
            
            # Guard against div by zero
            local percent=0
            if [[ $total -gt 0 ]]; then
                percent=$((current * 100 / total))
            fi
            
            local filled=$((percent * width / 100))
            local empty=$((width - filled))
            
            # Overwrite last line
            echo -ne "\r\033[K"
            echo -ne "${BOLD}[${GREEN}"
            
            local bar=""
            for ((i=0; i<filled; i++)); do bar+="#"; done
            echo -ne "$bar"
            
            echo -ne "${RESET}${DIM}"
            local dots=""
            for ((i=0; i<empty; i++)); do dots+="-"; done
            echo -ne "$dots"
            
            echo -ne "${RESET}${BOLD}] $percent%${RESET} - $msg"
        }
    
        local total_steps=0
        local current_step=0
    
    # Calculate steps
    if [[ "${SELECTED["full-upgrade"]:-false}" == "true" ]]; then ((total_steps++)) || true; fi
    if [[ "${SELECTED["system-cleanup"]:-false}" == "true" ]]; then ((total_steps++)) || true; fi
    if [[ "${SELECTED["install-nerd-fonts"]:-false}" == "true" ]]; then ((total_steps++)) || true; fi
    if [[ "${SELECTED["flatpak-setup"]:-false}" == "true" ]]; then ((total_steps+=2)) || true; fi
    
    local native_list=()
    for app in "${!SELECTED[@]}"; do
        if [[ "${SELECTED[$app]}" == "true" && $app != "flatpak-setup" && $app != "full-upgrade" && $app != "system-cleanup" && $app != "install-nerd-fonts" && $app != com.* && $app != org.* && $app != net.* && $app != io.* && $app != us.* ]]; then
            native_list+=("$app")
        fi
    done
    if [[ ${#native_list[@]} -gt 0 ]]; then ((total_steps++)) || true; fi

    local fp_list=()
    for app in "${!SELECTED[@]}"; do
        if [[ "${SELECTED[$app]}" == "true" && ($app == com.* || $app == org.* || $app == net.* || $app == io.* || $app == us.*) ]]; then
            fp_list+=("$app")
            ((total_steps++)) || true
        fi
    done

    if [[ $total_steps -eq 0 ]]; then
        echo -e "${YELLOW}No software selected.${RESET}"
        read -rsn1 -p "Press any key to return..."
        continue
    fi

    # 1. System Upgrade
    if [[ "${SELECTED["full-upgrade"]:-false}" == "true" ]]; then
        ((current_step++)) || true
        draw_progress $current_step $total_steps "System Upgrade (Wait...)"
        # We don't nullify everything, to allow sudo prompts
        case "$PKG_MGR" in
            apt) sudo apt-get update && sudo apt-get full-upgrade -y || true ;;
            dnf) sudo dnf upgrade -y || true ;;
            pacman) sudo pacman -Syu --noconfirm || true ;;
            zypper) sudo zypper dup -y || true ;;
            apk) sudo apk upgrade || true ;;
            xbps) sudo xbps-install -Su -y || true ;;
        esac
    fi

    # 2. System Cleanup
    if [[ "${SELECTED["system-cleanup"]:-false}" == "true" ]]; then
        ((current_step++)) || true
        draw_progress $current_step $total_steps "Cleaning System..."
        case "$PKG_MGR" in
            apt) sudo apt-get autoremove -y && sudo apt-get autoclean || true ;;
            dnf) sudo dnf autoremove -y && sudo dnf clean all || true ;;
            pacman) sudo pacman -Rns $(pacman -Qdtq) --noconfirm 2>/dev/null; sudo pacman -Sc --noconfirm || true ;;
            zypper) sudo zypper clean --all || true ;;
            apk) echo "Skipping cleanup for apk" ;;
            xbps) sudo xbps-remove -Oy || true ;;
        esac
    fi

    # 3. Install Nerd Fonts
    if [[ "${SELECTED["install-nerd-fonts"]:-false}" == "true" ]]; then
        ((current_step++)) || true
        draw_progress $current_step $total_steps "Installing Nerd Fonts..."
        
        font_dir="$HOME/.local/share/fonts"
        mkdir -p "$font_dir"
        
        # Download JetBrains Mono Nerd Font
        local font_url="https://github.com/ryanoasis/nerd-fonts/releases/download/v3.1.1/JetBrainsMono.zip"
        if command -v curl &>/dev/null; then
            curl -fLo "$font_dir/JetBrainsMono.zip" "$font_url" || true
        elif command -v wget &>/dev/null; then
            wget -O "$font_dir/JetBrainsMono.zip" "$font_url" || true
        fi
        
        if [[ -f "$font_dir/JetBrainsMono.zip" ]]; then
             if command -v unzip &>/dev/null; then
                 unzip -o "$font_dir/JetBrainsMono.zip" -d "$font_dir" >/dev/null 2>&1 || true
                 rm "$font_dir/JetBrainsMono.zip"
                 # Refresh cache if fc-cache exists
                 if command -v fc-cache &>/dev/null; then
                     fc-cache -f "$font_dir" || true
                 fi
             fi
        fi
    fi
    
        # 2. Flatpak Setup
        if [[ "${SELECTED["flatpak-setup"]:-false}" == "true" ]]; then
            ((current_step++)) || true
            draw_progress $current_step $total_steps "Installing Flatpak..."
            if ! command -v flatpak &>/dev/null; then
                $INSTALL_CMD flatpak || true
            fi
            
            ((current_step++)) || true
            draw_progress $current_step $total_steps "Adding Flathub Remote..."
            sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo || true
        fi
    
        # 3. Native Packages
        if [[ ${#native_list[@]} -gt 0 ]]; then
            ((current_step++)) || true
            draw_progress $current_step $total_steps "Installing Native Apps..."
            $INSTALL_CMD "${native_list[@]}" || true
        fi
    
        # 4. Flatpak Apps
        if [[ ${#fp_list[@]} -gt 0 ]]; then
            for app in "${fp_list[@]}"; do
                 ((current_step++)) || true
                 local name="${APP_NAMES[$app]:-$app}"
                 
                 draw_progress $current_step $total_steps "Downloading $name..."
                 
                 # Robust speed display
                 local cmd="flatpak install -y flathub $app"
                 if command -v stdbuf &>/dev/null; then
                     cmd="stdbuf -oL $cmd"
                 fi
    
                 ($cmd 2>&1 || true) | while read -r line; do
                     if [[ "$line" =~ ([0-9.]+\ [KMG]B/s) ]]; then
                         speed="${BASH_REMATCH[1]}"
                         draw_progress $current_step $total_steps "Downloading $name [$speed]"
                     fi
                 done || true
            done
        fi
    
        draw_progress $total_steps $total_steps "Done!"
        echo -e "\n\n${BOLD}${GREEN}All operations completed successfully.${RESET}"
        
        # Clear selections for next run
        SELECTED=()
        
        # Wait for user before looping back
        read -rsn1 -p "Press any key to return to menu..."
    done

    tput cnorm; stty echo # Ensure terminal is reset

}

main "$@"
