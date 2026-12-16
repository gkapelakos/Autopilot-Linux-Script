#!/usr/bin/env bash

# Keep script input separate from keystrokes, including curl | bash.
if [[ ! -t 1 || -z $TERM || $TERM == dumb ]] || ! { : </dev/tty; } 2>/dev/null; then
    echo "Autopilot requires an interactive terminal." >&2
    exit 1
fi
if ((BASH_VERSINFO[0] * 100 + BASH_VERSINFO[1] < 402)); then
    echo "Autopilot requires Bash 4.2 or newer." >&2
    exit 1
fi
# --- Core Configuration ---
VERSION="1.0.0"
TITLE="Autopilot Linux Installer"
GITHUB_RAW="https://raw.githubusercontent.com/gkapelakos/Autopilot-Linux-Script/main"

# --- Module Loader ---
# Enables both local development and one-liner remote execution
if [[ -n "${BASH_SOURCE[0]}" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
    SCRIPT_DIR=""
fi

load_module() {
    local path=$1
    if [[ -n "$SCRIPT_DIR" ]]; then
        source "$SCRIPT_DIR/$path" || exit 1
    else
        # A piped launcher must ignore modules in the current directory.
        # We use a temporary file to avoid issues with some shells and source <()
        local tmp_mod
        tmp_mod=$(mktemp) || exit 1
        if curl -fsSL "$GITHUB_RAW/$path" -o "$tmp_mod"; then
            source "$tmp_mod" || { rm -f "$tmp_mod"; exit 1; }
            rm "$tmp_mod"
        else
            echo -e "\e[31mError: Failed to load module $path from $GITHUB_RAW\e[0m" >&2
            rm -f "$tmp_mod"
            exit 1
        fi
    fi
}

# Load Data & Modules
load_module "data/packages.sh"
load_module "lib/utils.sh"
load_module "lib/os_detect.sh"
load_module "lib/ui.sh"
load_module "lib/installer.sh"
load_module "lib/profiles.sh"
load_module "lib/updater.sh"

# --- Globals & State ---
declare -A SELECTED
CURRENT_CAT_IDX=0
CURRENT_ITEM_IDX=0
SCROLL_OFFSET=0
FLATPAK_INSTALLED=false

leave_menu() {
    if [[ $in_menu == true ]]; then
        stty "$saved_tty" </dev/tty
        tput sgr0
        tput cnorm
        tput rmcup
        in_menu=false
    fi
}

browse() {
    local key tail
    in_menu=true
    tput smcup
    tput civis
    stty -echo || exit 1
    while true; do
        draw_ui
        IFS= read -rsn1 key || exit 1
        if [[ $key == "$KEY_ESC" ]]; then
            IFS= read -rsn2 -t 0.15 tail || continue
            key+=$tail
        fi
        case "$key" in
            q|Q) exit 0 ;;
        esac
        [[ $too_small == true ]] && continue
        case "$key" in
            "$KEY_UP"|k) ((CURRENT_ITEM_IDX > 0)) && ((CURRENT_ITEM_IDX--)) ;;
            "$KEY_DOWN"|j) ((CURRENT_ITEM_IDX + 1 < ${#apps[@]})) && ((CURRENT_ITEM_IDX++)) ;;
            "$KEY_LEFT"|h|"$KEY_RIGHT"|l)
                local step=1
                [[ $key == "$KEY_LEFT" || $key == h ]] && step=-1
                CURRENT_CAT_IDX=$(( (CURRENT_CAT_IDX + step + ${#cats[@]}) % ${#cats[@]} ))
                CURRENT_ITEM_IDX=0
                SCROLL_OFFSET=0 ;;
            ' ') toggle_selection "${apps[CURRENT_ITEM_IDX]}" ;;
            p|P) show_profiles_menu ;;
            ''|$'\r') ((count)) && return 0 ;;
        esac
    done
}

review() {
    local id answer
    local -a native=() flatpaks=() actions=() skipped=()
    for id in full-upgrade system-cleanup install-nerd-fonts flatpak-setup; do
        [[ ${SELECTED[$id]} == true ]] && actions+=("$id")
    done
    for id in "${!SELECTED[@]}"; do
        [[ ${SELECTED[$id]} == true ]] || continue
        case "$id" in
            full-upgrade|system-cleanup|install-nerd-fonts|flatpak-setup) continue ;;
        esac
        if is_installed "$id"; then
            skipped+=("$id")
        elif [[ $id == @(com|org|io|us|net).* ]]; then
            flatpaks+=("$id")
        else
            native+=("$id")
        fi
    done

    printf '\n%sAutopilot  /  %s  /  %s%s\n' "$BOLD" "$DISTRO_NAME" "$mode" "$RESET"
    for id in "${actions[@]}"; do printf '  Action   %s\n' "${APP_NAMES[$id]}"; done
    for id in "${native[@]}"; do printf '  %-8s %s\n' "$PKG_MGR" "$id"; done
    for id in "${flatpaks[@]}"; do printf '  Flathub  %s\n' "$id"; done
    for id in "${skipped[@]}"; do printf '  Skip     %s (installed)\n' "$id"; done

    if ((${#flatpaks[@]})) && [[ $FLATPAK_INSTALLED != true && ${SELECTED[flatpak-setup]} != true ]]; then
        echo "Select Flatpak setup first, or clear selections with P then 4."
    elif [[ $DRY_RUN == true ]]; then
        echo "Preview only. No packages changed."
    elif ((${#actions[@]} + ${#native[@]} + ${#flatpaks[@]} == 0)); then
        echo "Nothing to install."
    else
        read -rp "Apply these changes? [y/N] " answer || exit 1
        [[ $answer == [yY] ]] || return 0
        check_sudo
        if apply_plan; then
            echo "Changes applied."
            SELECTED=()
            check_flatpak_status
        else
            echo "Stopped at $task. Earlier changes may have applied." >&2
            log ERROR "Failed: $task"
        fi
    fi
    read -rp "Enter to return " answer || exit 1
}

# Uses the reviewed arrays from review(). Stop on the first failure.
apply_plan() {
    for task in "${actions[@]}"; do
        printf '\n%s\n' "${APP_NAMES[$task]}"
        case "$task" in
            full-upgrade) run_system_upgrade ;;
            system-cleanup) run_system_cleanup ;;
            install-nerd-fonts) run_nerd_fonts_install ;;
            flatpak-setup) run_flatpak_setup ;;
        esac || return 1
    done
    if ((${#native[@]})); then
        task="$PKG_MGR install"
        install_native_packages "${native[@]}" || return 1
    fi
    for task in "${flatpaks[@]}"; do
        install_flatpak_app "$task" || return 1
    done
    return 0
}

main() {
    init_logging
    for arg in "$@"; do
        case "$arg" in
            --debug) DEBUG_MODE=true ;;
            --dry-run) DRY_RUN=true ;;
            --update) check_for_updates; return ;;
            *) error_exit "Unknown option: $arg" ;;
        esac
    done
    mode=LIVE
    [[ $DRY_RUN == true ]] && mode=PREVIEW
    saved_tty=$(stty -g) || exit 1
    trap leave_menu EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    get_distro_info
    detect_pkg_manager
    check_flatpak_status
    while true; do
        browse
        leave_menu
        review
    done
}

main "$@" </dev/tty
