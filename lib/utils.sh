#!/usr/bin/env bash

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

# Log File Configuration
LOG_DIR="./logs"
LOG_FILE="$LOG_DIR/autopilot_$(date +%Y%m%d_%H%M%S).log"
DEBUG_MODE=false
DRY_RUN=false

# Initialize Logging
init_logging() {
    mkdir -p "$LOG_DIR"
    touch "$LOG_FILE"
    log "INFO" "Autopilot Linux Script session started."
}

# Logger Function
log() {
    local level=$1
    local msg=$2
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    echo "[$timestamp] [$level] $msg" >> "$LOG_FILE"
    
    if [[ "$DEBUG_MODE" == "true" ]]; then
        echo -e "${DIM}[DEBUG] $msg${RESET}" >&2
    fi
}

# Error Handler
error_exit() {
    log "ERROR" "$1"
    echo -e "${RED}${BOLD}ERROR: $1${RESET}"
    exit 1
}

# Check Sudo Permissions
check_sudo() {
    log "INFO" "Checking sudo permissions..."
    if ! sudo -n true 2>/dev/null; then
        echo -e "${YELLOW}Standard password prompt required for installation.${RESET}"
        sudo -v || error_exit "Sudo permissions required."
    fi
}
