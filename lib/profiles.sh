#!/usr/bin/env bash

# Profiles / Presets Module

# Selection Toggle Helper
toggle_selection() {
    local app_id=$1
    if [[ "${SELECTED[$app_id]:-false}" == "true" ]]; then
        SELECTED["$app_id"]="false"
    else
        SELECTED["$app_id"]="true"
    fi
}

# Apply a Profile
apply_profile() {
    local profile=$1
    log "INFO" "Applying profile: $profile"
    
    case "$profile" in
        "Minimal")
            local apps=("htop" "curl" "wget" "git" "vim" "unzip")
            for app in "${apps[@]}"; do SELECTED["$app"]="true"; done
            ;;
        "Dev")
            local apps=("htop" "git" "tmux" "zsh" "fzf" "ripgrep" "bat" "neovim" "python3" "nodejs" "npm" "docker.io" "jq" "gcc" "make")
            for app in "${apps[@]}"; do SELECTED["$app"]="true"; done
            ;;
        "Full")
            # Select everything in Essentials and System
            local p_cats=("System" "Development" "Browsers")
            for cat in "${p_cats[@]}"; do
                local apps=(${CATEGORY_APPS["$cat"]})
                for app in "${apps[@]}"; do SELECTED["$app"]="true"; done
            done
            ;;
    esac
}

# Profile Selection Menu (Simple overlay or handled in main)
show_profiles_menu() {
    tput smcup; clear
    echo -e "${BOLD}${RED}Select a Profile to Auto-Select Packages:${RESET}\n"
    echo -e " 1) ${BOLD}Minimal${RESET} - Essential CLI tools only"
    echo -e " 2) ${BOLD}Dev${RESET}     - Full development suite (Python, Node, Docker, etc.)"
    echo -e " 3) ${BOLD}Full${RESET}    - Large selection across categories"
    echo -e " 4) ${BOLD}Clear All${RESET}"
    echo -e "\n q) ${DIM}Return to Main Menu${RESET}"
    
    read -rsn1 choice
    case "$choice" in
        1) apply_profile "Minimal" ;;
        2) apply_profile "Dev" ;;
        3) apply_profile "Full" ;;
        4) SELECTED=() ;;
        q|Q) return ;;
    esac
}
