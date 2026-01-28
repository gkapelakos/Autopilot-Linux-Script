#!/usr/bin/env bash

# Autopilot Linux Script - Modular Rebuild
# Version: 1.0.0
# Description: Interactive Bash-based software installer for Linux

# --- Core Setup ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="1.0.0"
TITLE="Autopilot Linux Installer"

# Source Data First
source "$SCRIPT_DIR/data/packages.sh"

# Source Modules
source "$SCRIPT_DIR/lib/utils.sh"
source "$SCRIPT_DIR/lib/os_detect.sh"
source "$SCRIPT_DIR/lib/ui.sh"
source "$SCRIPT_DIR/lib/installer.sh"
source "$SCRIPT_DIR/lib/profiles.sh"
source "$SCRIPT_DIR/lib/updater.sh"

# --- Globals & State ---
declare -A SELECTED
CURRENT_CAT_IDX=0
CURRENT_ITEM_IDX=0
SCROLL_OFFSET=0
MENU_HEIGHT=12
FLATPAK_INSTALLED=false
RUNNING=true

# --- Cleanup ---
cleanup() {
    tput cnorm; tput rmcup; stty echo
    echo -e "\n${YELLOW}Exiting Autopilot. Goodbye!${RESET}"
    log "INFO" "Session ended."
    exit 0
}
trap cleanup SIGINT SIGTERM

# --- Argument Parsing ---
parse_args() {
    while [[ "$#" -gt 0 ]]; do
        case $1 in
            --debug) DEBUG_MODE=true ;;
            --dry-run) DRY_RUN=true ;;
            --update) check_for_updates ;;
            *) echo "Unknown parameter: $1"; exit 1 ;;
        esac
        shift
    done
}

# --- Globals & State ---
main() {
    parse_args "$@"
    init_logging
    get_distro_info
    check_sudo
    detect_pkg_manager
    check_flatpak_status
    
    while true; do
        RUNNING=true
        tput smcup; tput civis; stty -echo
        clear
        
        while [[ "$RUNNING" == "true" ]]; do
            draw_ui
            
            local key=""
            IFS= read -rsn1 k || true
            key="$k"
            
            if [[ -z "$key" ]]; then key="ENTER"; fi
            if [[ "$key" == "$KEY_ENTER_CR" || "$key" == "$KEY_ENTER_LF" ]]; then key="ENTER"; fi
            if [[ "$key" == "$KEY_ESC" ]]; then
                read -rsn2 -t 0.001 k2 || true
                key="$key$k2"
            fi
    
            case "$key" in
                "$KEY_UP")
                    if ((CURRENT_ITEM_IDX > 0)); then ((CURRENT_ITEM_IDX--)); fi ;;
                "$KEY_DOWN")
                    local cats=($(get_visible_categories))
                    local active_cat="${cats[$CURRENT_CAT_IDX]}"
                    local apps=(${CATEGORY_APPS["$active_cat"]})
                    if ((CURRENT_ITEM_IDX < ${#apps[@]} - 1)); then ((CURRENT_ITEM_IDX++)); fi ;;
                "$KEY_LEFT")
                    local cats=($(get_visible_categories))
                    if ((CURRENT_CAT_IDX > 0)); then ((CURRENT_CAT_IDX--)); else CURRENT_CAT_IDX=$((${#cats[@]} - 1)); fi
                    CURRENT_ITEM_IDX=0; SCROLL_OFFSET=0 ;;
                "$KEY_RIGHT")
                    local cats=($(get_visible_categories))
                    if ((CURRENT_CAT_IDX < ${#cats[@]} - 1)); then ((CURRENT_CAT_IDX++)); else CURRENT_CAT_IDX=0; fi
                    CURRENT_ITEM_IDX=0; SCROLL_OFFSET=0 ;;
                "$KEY_SPACE")
                    local cats=($(get_visible_categories))
                    local active_cat="${cats[$CURRENT_CAT_IDX]}"
                    local apps=(${CATEGORY_APPS["$active_cat"]})
                    if [[ ${#apps[@]} -gt 0 ]]; then toggle_selection "${apps[$CURRENT_ITEM_IDX]}"; fi ;;
                "p"|"P") show_profiles_menu ;;
                "ENTER") RUNNING=false ;;
                "q"|"Q") cleanup ;;
            esac
        done
    
        # Exit TUI for Installation Phase
        tput cnorm; tput rmcup; stty echo
        
        # --- Installation Phase ---
        clear
        echo -e "${BOLD}${CYAN}Initializing Deployment Phase...${RESET}\n"
    
        # Step Calculation
        local total_steps=0
        local current_step=0
        
        if [[ "${SELECTED["full-upgrade"]:-false}" == "true" ]]; then ((total_steps++)); fi
        if [[ "${SELECTED["system-cleanup"]:-false}" == "true" ]]; then ((total_steps++)); fi
        if [[ "${SELECTED["install-nerd-fonts"]:-false}" == "true" ]]; then ((total_steps++)); fi
        if [[ "${SELECTED["flatpak-setup"]:-false}" == "true" ]]; then ((total_steps+=2)); fi
        
        local native_to_install=()
        local fp_to_install=()
        
        for app in "${!SELECTED[@]}"; do
            if [[ "${SELECTED[$app]}" == "true" ]]; then
                if [[ "$app" == "full-upgrade" || "$app" == "system-cleanup" || "$app" == "install-nerd-fonts" || "$app" == "flatpak-setup" ]]; then
                    continue
                fi
                
                # Check if already installed
                if is_installed "$app"; then
                    log "INFO" "$app is already installed. Skipping."
                    continue
                fi

                if [[ "$app" == com.* || "$app" == org.* || "$app" == net.* || "$app" == io.* || "$app" == us.* ]]; then
                    fp_to_install+=("$app")
                    ((total_steps++))
                else
                    native_to_install+=("$app")
                fi
            fi
        done
        
        if [[ ${#native_to_install[@]} -gt 0 ]]; then ((total_steps++)); fi

        if [[ $total_steps -eq 0 ]]; then
            echo -e "${YELLOW}No new software selected or everything is already installed.${RESET}"
            read -rsn1 -p "Press any key to return..."
            continue
        fi

        # 1. System Actions
        if [[ "${SELECTED["full-upgrade"]:-false}" == "true" ]]; then
            ((current_step++))
            draw_progress $current_step $total_steps "System Upgrade"
            run_system_upgrade
        fi

        if [[ "${SELECTED["system-cleanup"]:-false}" == "true" ]]; then
            ((current_step++))
            draw_progress $current_step $total_steps "System Cleanup"
            run_system_cleanup
        fi

        if [[ "${SELECTED["install-nerd-fonts"]:-false}" == "true" ]]; then
            ((current_step++))
            draw_progress $current_step $total_steps "Installing Nerd Fonts"
            run_nerd_fonts_install
        fi
        
        if [[ "${SELECTED["flatpak-setup"]:-false}" == "true" ]]; then
            ((current_step++))
            draw_progress $current_step $total_steps "Installing Flatpak"
            run_flatpak_setup
            ((current_step++))
            draw_progress $current_step $total_steps "Adding Flathub"
        fi
    
        # 2. Native Apps
        if [[ ${#native_to_install[@]} -gt 0 ]]; then
            ((current_step++))
            draw_progress $current_step $total_steps "Installing Native Apps (${#native_to_install[@]})"
            install_native_packages "${native_to_install[@]}"
        fi
    
        # 3. Flatpak Apps
        for app in "${fp_to_install[@]}"; do
            ((current_step++))
            local name="${APP_NAMES[$app]:-$app}"
            draw_progress $current_step $total_steps "Installing $name (Flatpak)"
            install_flatpak_app "$app"
        done
    
        draw_progress $total_steps $total_steps "All Tasks Completed!"
        echo -e "\n\n${BOLD}${GREEN}Deployment finished successfully.${RESET}"
        
        SELECTED=()
        read -rsn1 -p "Press any key to return to menu..."
    done
}

main "$@"
