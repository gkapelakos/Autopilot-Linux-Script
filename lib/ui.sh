#!/usr/bin/env bash

# Compose a complete frame before writing it. Leave the last column unused.
row() {
    local line
    printf -v line '\033[%d;1H%s%s%s\033[K' "$line_no" "$1" "${2:0:width}" "$RESET"
    frame+=$line
    ((line_no++))
}

draw_ui() {
    local rows cols width height frame='' line_no=1 id i label mark style rule
    read -r rows cols < <(stty size)
    if ((rows < 10 || cols < 48)); then
        too_small=true
        printf '\033[H\033[JResize to 48x10  /  Q quit'
        return
    fi
    too_small=false
    width=$((cols - 1))
    height=$((rows - 8))
    read -ra cats <<< "$(get_visible_categories)"
    if ((CURRENT_CAT_IDX >= ${#cats[@]})); then
        CURRENT_CAT_IDX=0
        CURRENT_ITEM_IDX=0
    fi
    local cat=${cats[CURRENT_CAT_IDX]}
    read -ra apps <<< "${CATEGORY_APPS[$cat]}"
    count=0
    for id in "${!SELECTED[@]}"; do
        [[ ${SELECTED[$id]} == true ]] && ((count++))
    done

    printf -v rule '%*s' "$width" ''
    row "$BOLD$CYAN" "  AUTOPILOT    /    $mode    /    $count selected"
    row "" "  $DISTRO_NAME $DISTRO_VERSION   /   $PKG_MGR"
    row "$DIM" "${rule// /-}"
    row "$BOLD" "  < ${cat//_/ } >   $((CURRENT_CAT_IDX+1))/${#cats[@]}    Item $((CURRENT_ITEM_IDX+1))/${#apps[@]}"
    ((CURRENT_ITEM_IDX < SCROLL_OFFSET)) && SCROLL_OFFSET=$CURRENT_ITEM_IDX
    ((CURRENT_ITEM_IDX >= SCROLL_OFFSET + height)) && SCROLL_OFFSET=$((CURRENT_ITEM_IDX-height+1))
    for ((i=SCROLL_OFFSET; i<SCROLL_OFFSET+height; i++)); do
        id=${apps[i]}
        if [[ -z $id ]]; then
            row "" ""
            continue
        fi
        mark='[ ]'
        style=''
        if [[ ${SELECTED[$id]} == true ]]; then
            mark='[x]'
            style=$CYAN
        fi
        ((i == CURRENT_ITEM_IDX)) && style=$REV
        label=${APP_NAMES[$id]:-$id}
        printf -v label '  %s %-*s' "$mark" "$((width-6))" "$label"
        row "$style" "$label"
    done
    row "$DIM" "${rule// /-}"
    row "$CYAN" "  ID   ${apps[CURRENT_ITEM_IDX]}"
    row "" "  Arrows move   Space toggle   P profiles"
    row "$BOLD" "  Enter review   Q quit"
    printf '%s\033[J' "$frame"
}
