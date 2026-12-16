#!/usr/bin/env bash

check_for_updates() {
    if [[ -z $SCRIPT_DIR || ! -d $SCRIPT_DIR/.git ]]; then
        error_exit "Updates require a Git checkout."
    fi
    cd "$SCRIPT_DIR" || return 1
    if [[ $(git branch --show-current) != main ]]; then
        echo "Switch to main before updating." >&2
        return 1
    fi
    git fetch origin main || return 1
    if [[ $(git rev-parse HEAD) == "$(git rev-parse FETCH_HEAD)" ]]; then
        echo "Already up to date."
        return 0
    fi
    local confirm
    read -rp "Fast-forward to origin/main? [y/N] " confirm || return 1
    if [[ $confirm == [yY] ]]; then
        git merge --ff-only FETCH_HEAD
    fi
}
