#!/bin/bash
# Sports Launcher v3 — NBA Module (stub)
SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"
source "$SCRIPT_DIR/../core/config.sh"
source "$SCRIPT_DIR/../core/notify.sh"
source "$SCRIPT_DIR/../core/browser.sh"

nba_launch() {
    notify_info "🏀 Opening NBA Scores"
    open_fullscreen "https://www.nba.com/scores"
}
nba_score_line() { echo "🏀 NBA — stub module"; }
