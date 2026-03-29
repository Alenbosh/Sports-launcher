#!/bin/bash
# =============================================================
# Sports Launcher v3 — Main Entry Point
# =============================================================
# Usage:
#   sports.sh             → rofi/fzf menu
#   sports.sh isl         → ISL live auto-detect
#   sports.sh mlb         → MLB (auto: Athletics first, any live, fallback)
#   sports.sh mlb live    → Force: any live MLB game
#   sports.sh mlb team    → Force: Athletics only
#   sports.sh ipl         → IPL
#   sports.sh epl         → EPL
#   sports.sh nba         → NBA
#   sports.sh dashboard   → Terminal live scores
#   sports.sh popup       → Floating MLB score popup (Hyprland)
#   sports.sh help        → Print this help
# =============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source all modules
source "$SCRIPT_DIR/core/config.sh"
source "$SCRIPT_DIR/core/notify.sh"
source "$SCRIPT_DIR/core/browser.sh"
source "$SCRIPT_DIR/ui/menu.sh"
source "$SCRIPT_DIR/leagues/mlb.sh"
source "$SCRIPT_DIR/leagues/isl.sh"
source "$SCRIPT_DIR/leagues/ipl.sh"
source "$SCRIPT_DIR/leagues/epl.sh"
source "$SCRIPT_DIR/leagues/nba.sh"

SPORT="${1:-}"
MODE="${2:-auto}"

print_help() {
    cat <<EOF

  ⚡ Sports Launcher v3

  Usage: sports.sh [league] [mode]

  Leagues:
    isl              Indian Super League (live auto-detect)
    mlb              MLB — Athletics first, then any live (default mode: auto)
    mlb live         Any live MLB game
    mlb team         Athletics only
    ipl              IPL schedule
    epl              Premier League
    nba              NBA scores
    dashboard        Terminal live score dashboard
    popup            Floating MLB score popup (Hyprland float window)

  No argument → interactive menu (rofi / fzf / select)

  Examples:
    sports.sh                 # rofi menu
    sports.sh mlb             # smart MLB launch
    sports.sh mlb live        # any live MLB game
    sports.sh dashboard       # terminal scoreboard

EOF
}

route() {
    case "$SPORT" in
        isl)        isl_launch ;;
        mlb)        mlb_launch "$MODE" ;;
        ipl)        ipl_launch ;;
        epl)        epl_launch ;;
        nba)        nba_launch ;;
        dashboard)  open_terminal_dashboard ;;
        popup)      "$SCRIPT_DIR/ui/popup.sh" ;;
        help|--help|-h) print_help ;;
        "")
            local selected
            selected=$(launch_menu)
            SPORT="$selected"
            route
            ;;
        *)
            notify_warn "Unknown league: '$SPORT' — opening menu"
            local selected
            selected=$(launch_menu)
            SPORT="$selected"
            route
            ;;
    esac
}

route
