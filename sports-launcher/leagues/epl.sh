#!/bin/bash
# Sports Launcher v3 — EPL Module (stub)
SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"
source "$SCRIPT_DIR/../core/config.sh"
source "$SCRIPT_DIR/../core/notify.sh"
source "$SCRIPT_DIR/../core/browser.sh"

epl_launch() {
    notify_info "🏴󠁧󠁢󠁥󠁮󠁧󠁿 Opening Premier League"
    open_fullscreen "https://www.premierleague.com/matches"
}
epl_score_line() { echo "🏴󠁧󠁢󠁥󠁮󠁧󠁿 EPL — stub module"; }
