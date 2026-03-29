#!/bin/bash
# =============================================================
# Sports Launcher v3 — IPL Module (stub)
# Wire this up when IPL season starts
# =============================================================

SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"
source "$SCRIPT_DIR/../core/config.sh"
source "$SCRIPT_DIR/../core/notify.sh"
source "$SCRIPT_DIR/../core/browser.sh"

IPL_URL="https://www.iplt20.com/matches/schedule/men"

ipl_launch() {
    notify_info "🏏 Opening IPL schedule"
    open_fullscreen "$IPL_URL"
}

ipl_score_line() {
    echo "🏏 IPL — season not active / stub module"
}
