#!/bin/bash
# =============================================================
# Sports Launcher v3 — Config
# Central registry for leagues, APIs, and browser behavior
# =============================================================

# --- Browser ---
BROWSER="${BROWSER:-chromium}"
BROWSER_FLAGS="--start-fullscreen"
BROWSER_FLAGS_FLOAT="--window-size=1200,800 --window-position=0,0"

# --- Notification ---
NOTIFY_ICON="⚡"
NOTIFY_TITLE="Sports Launcher"

# --- Terminal ---
TMUX_SESSION="sports-live"
TERM_EMULATOR="${TERM_EMULATOR:-kitty}"

# =============================================================
# LEAGUE REGISTRY
# Each league entry: NAME|SHORT|URL_SCHEDULE|API_TYPE|ICON
# API_TYPE: scrape | mlb_api | cricinfo | none
# =============================================================
declare -A LEAGUES

LEAGUES[isl]="Indian Super League|ISL|https://www.fancode.com/football/tour/indian-super-league-2026-19377161/matches|scrape|⚽"
LEAGUES[mlb]="Major League Baseball|MLB|https://statsapi.mlb.com/api/v1|mlb_api|⚾"
LEAGUES[ipl]="Indian Premier League|IPL|https://www.cricbuzz.com/cricket-series/ipl|scrape|🏏"
LEAGUES[epl]="Premier League|EPL|https://www.premierleague.com/matches|scrape|🏴󠁧󠁢󠁥󠁮󠁧󠁿"
LEAGUES[nba]="National Basketball Association|NBA|https://www.nba.com/scores|scrape|🏀"

# --- Favorite team overrides (customize these) ---
MLB_FAVORITE_TEAM="133"        # Oakland Athletics team ID in MLB Stats API
MLB_FAVORITE_NAME="Athletics"

# --- Hyprland float rule (match by window title prefix) ---
FLOAT_TITLE_PREFIX="SportsLauncher:"

# --- Polling interval for live dashboard (seconds) ---
POLL_INTERVAL=30
