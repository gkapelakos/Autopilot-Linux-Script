#!/usr/bin/env bash

# UI and TUI Module

# ASCII Logo Data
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

# Header Bar
draw_header() {
    tput cup 0 0
    echo -e "${BG_RED}${BOLD}${WHITE}  $TITLE  ${RESET}${DIM} v$VERSION | System: ${RED}$PKG_MGR${RESET} ${DIM} | Distro: ${CYAN}$DISTRO_NAME${RESET}"
}

# Logo Drawing
draw_logo() {
    local start_row=1
    local start_col=2
    local i
    for i in "${!LOGO_ART[@]}"; do
        tput cup $((start_row + i)) $start_col
        echo -e "${RED}${LOGO_ART[$i]}${RESET}"
    done
}

# Progress Bar
draw_progress() {
    local current=$1
    local total=$2
    local msg=$3
    local width=40
    local i
    
    local percent=0
    if [[ $total -gt 0 ]]; then
        percent=$((current * 100 / total))
    fi
    
    local filled=$((percent * width / 100))
    local empty=$((width - filled))
    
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
    log "PROGRESS" "$percent% - $msg"
}

# Footer Drawing
draw_footer() {
    local rows=$(tput lines)
    local cols=$(tput cols)
    local i
    tput cup $((rows - 2)) 0
    local divider=""
    for ((i=0; i<cols; i++)); do divider+="─"; done
    echo -ne "${DIM}${divider}${RESET}"
    tput cup $((rows - 1)) 0
    echo -ne " ${RED}↑↓←→${RESET} Navigate  ${RED}SPACE${RESET} Select  ${RED}ENTER${RESET} Install  ${RED}P${RESET} Profiles  ${RED}Q${RESET} Exit"
}

# System Stats
get_resources() {
    RAM_USAGE=0
    CPU_USAGE="0.00"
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

# Core UI Draw Function
draw_ui() {
    tput cup 0 0
    draw_header
    draw_logo
    
    local ui_left=2
    local ui_start_row=15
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

    get_resources
    local rows=$(tput lines)
    tput cup $((rows - 3)) 2
    echo -e "${BOLD}CPU: ${RED}$CPU_USAGE${RESET} ${DIM}|${RESET} ${BOLD}RAM: ${RED}$RAM_USAGE%${RESET} ${DIM}|${RESET} ${BOLD}Mode: ${CYAN}$( [[ "$DRY_RUN" == "true" ]] && echo "DRY-RUN" || echo "LIVE" )${RESET}"
    
    draw_footer
}
