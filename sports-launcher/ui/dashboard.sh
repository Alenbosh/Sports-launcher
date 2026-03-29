#!/bin/bash
# =============================================================
# Sports Launcher v3 — Terminal Dashboard
# Live polling score board, refreshes every POLL_INTERVAL seconds
# Requires: jq (for MLB), curl
# =============================================================

SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"
source "$SCRIPT_DIR/../core/config.sh"
source "$SCRIPT_DIR/../leagues/mlb.sh"
source "$SCRIPT_DIR/../leagues/isl.sh"
source "$SCRIPT_DIR/../leagues/ipl.sh"

# --- Colors (ANSI) ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'
LIVE_BADGE="${RED}${BOLD}● LIVE${RESET}"

draw_header() {
    local now
    now=$(date "+%A %d %b  %H:%M:%S")
    local width
    width=$(tput cols 2>/dev/null || echo 80)

    printf "${BOLD}${CYAN}"
    printf '%*s\n' "$width" '' | tr ' ' '─'
    printf "  ⚡ SPORTS LAUNCHER v3  —  ${now}\n"
    printf '%*s\n' "$width" '' | tr ' ' '─'
    printf "${RESET}\n"
}

draw_section() {
    local title="$1"
    printf "${BOLD}${YELLOW}  ${title}${RESET}\n"
    printf "${DIM}  ─────────────────────────────────────────${RESET}\n"
}

draw_score_block() {
    local label="$1"
    shift
    draw_section "$label"
    while IFS= read -r line; do
        printf "  ${line}\n"
    done <<< "$@"
    printf "\n"
}

draw_keybinds() {
    printf "${DIM}"
    printf "  Keybinds: [SUPER+SHIFT+B] MLB  [SUPER+SHIFT+I] ISL  [SUPER+S] Menu  [q] Quit\n"
    printf "${RESET}\n"
}

dashboard_loop() {
    while true; do
        clear
        draw_header

        # --- MLB live block ---
        local mlb_out
        mlb_out=$(mlb_score_line)
        draw_score_block "⚾  MLB" "$mlb_out"

        # --- ISL block ---
        local isl_out
        isl_out=$(isl_score_line)
        draw_score_block "⚽  ISL" "$isl_out"

        # --- IPL block ---
        local ipl_out
        ipl_out=$(ipl_score_line)
        draw_score_block "🏏  IPL" "$ipl_out"

        draw_keybinds

        printf "${DIM}  Refreshing in ${POLL_INTERVAL}s... (Ctrl+C or q to quit)${RESET}"

        # Wait with 'q' key interrupt
        local i=0
        while [ $i -lt $POLL_INTERVAL ]; do
            read -t 1 -n 1 key 2>/dev/null
            if [ "$key" = "q" ] || [ "$key" = "Q" ]; then
                printf "\n\n  Bye! ✌️\n\n"
                exit 0
            fi
            i=$((i + 1))
        done
    done
}

# Allow sourcing without running
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    dashboard_loop
fi
