#!/bin/bash
# =============================================================
# Sports Launcher v3 — ISL Module
# Scrapes FanCode for live ISL match links
# =============================================================

SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"
source "$SCRIPT_DIR/../core/config.sh"
source "$SCRIPT_DIR/../core/notify.sh"
source "$SCRIPT_DIR/../core/browser.sh"

ISL_BASE="https://www.fancode.com/football/tour/indian-super-league-2026-19377161/matches"
ISL_FALLBACK="https://www.indiansuperleague.com/matches"

isl_launch() {
    notify_info "⚽ Checking ISL live matches..."

    local page
    page=$(curl -sL \
        --max-time 10 \
        --user-agent "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36" \
        "$ISL_BASE" 2>/dev/null)

    if [ -z "$page" ]; then
        notify_warn "⚽ ISL: Can't reach FanCode — opening official site"
        open_fullscreen "$ISL_FALLBACK"
        return
    fi

    # Try to extract a live match link
    local live_link
    live_link=$(echo "$page" | grep -oP 'href="\K/football/[^"]*live-match[^"]*' | head -n1)

    # Broader fallback: any match-info link
    if [ -z "$live_link" ]; then
        live_link=$(echo "$page" | grep -oP 'href="\K/football/[^"]*match-info[^"]*' | head -n1)
    fi

    if [ -n "$live_link" ]; then
        notify_live "⚽ ISL Live Match Found!"
        open_fullscreen "https://www.fancode.com${live_link}"
    else
        notify_info "⚽ No ISL live match — opening schedule"
        open_fullscreen "$ISL_BASE"
    fi
}

isl_score_line() {
    echo "⚽ ISL — visit fancode.com for live scores"
}
