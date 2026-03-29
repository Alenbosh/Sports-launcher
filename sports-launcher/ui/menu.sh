#!/bin/bash
# =============================================================
# Sports Launcher v3 — Menu UI
# rofi-based launcher with icons + keyboard shortcut hints
# Falls back to fzf, then plain select if rofi unavailable
# =============================================================

SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"
source "$SCRIPT_DIR/../core/config.sh"

MENU_ITEMS=(
    "⚽  ISL          Indian Super League"
    "⚾  MLB          Major League Baseball"
    "🏏  IPL          Indian Premier League"
    "🏴  EPL          Premier League"
    "🏀  NBA          Basketball"
    "📊  Dashboard    Live terminal scores"
)

# Map display label → league key
declare -A LABEL_TO_KEY
LABEL_TO_KEY["⚽  ISL          Indian Super League"]="isl"
LABEL_TO_KEY["⚾  MLB          Major League Baseball"]="mlb"
LABEL_TO_KEY["🏏  IPL          Indian Premier League"]="ipl"
LABEL_TO_KEY["🏴  EPL          Premier League"]="epl"
LABEL_TO_KEY["🏀  NBA          Basketball"]="nba"
LABEL_TO_KEY["📊  Dashboard    Live terminal scores"]="dashboard"

launch_menu() {
    local choice=""

    if command -v rofi &>/dev/null; then
        choice=$(printf '%s\n' "${MENU_ITEMS[@]}" | \
            rofi -dmenu \
                 -p "  Select Sport" \
                 -theme-str 'window {width: 500px;}' \
                 -theme-str 'listview {lines: 6;}' \
                 -no-custom \
                 -format s)
    elif command -v fzf &>/dev/null; then
        choice=$(printf '%s\n' "${MENU_ITEMS[@]}" | \
            fzf --prompt="Sport > " \
                --height=40% \
                --border \
                --header="Sports Launcher v3 — select a league")
    else
        # Plain bash select fallback
        echo ""
        echo "=== Sports Launcher v3 ==="
        PS3="Select league: "
        select item in "${MENU_ITEMS[@]}" "Quit"; do
            if [ "$item" = "Quit" ]; then exit 0; fi
            choice="$item"
            break
        done
    fi

    [ -z "$choice" ] && exit 0

    local key="${LABEL_TO_KEY[$choice]}"
    echo "$key"
}
