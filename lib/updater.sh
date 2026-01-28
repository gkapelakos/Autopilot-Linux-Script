#!/usr/bin/env bash

# Self-Update Module

GITHUB_REPO="gkapelakos/Autopilot-Linux-Script"
SCRIPT_PATH="/home/johnkap/Code Projects/Autopilot Linux Script"

check_for_updates() {
    log "INFO" "Checking for updates from GitHub..."
    if ! command -v git &>/dev/null; then
        log "ERROR" "Git not found, cannot self-update."
        return 1
    fi

    # Check if we are in a git repo
    if [[ ! -d "$SCRIPT_PATH/.git" ]]; then
        log "INFO" "Not a git repository, self-update skipped."
        return 1
    fi

    echo -e "${CYAN}Checking for updates...${RESET}"
    cd "$SCRIPT_PATH" || return 1
    
    # Fetch latest
    git fetch origin main &>/dev/null
    
    LOCAL=$(git rev-parse HEAD)
    REMOTE=$(git rev-parse @{u})

    if [ "$LOCAL" != "$REMOTE" ]; then
        echo -e "${YELLOW}A new version is available!${RESET}"
        read -p "Would you like to update? (y/n): " confirm
        if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
            log "INFO" "Updating script..."
            git pull origin main
            echo -e "${GREEN}Script updated. Please restart the application.${RESET}"
            exit 0
        fi
    else
        echo -e "${GREEN}You are on the latest version.${RESET}"
        sleep 1
    fi
}
