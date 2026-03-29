#!/bin/bash
# =============================================================
# Sports Launcher v3 — Browser
# Window launch layer: fullscreen, floating, or terminal
# =============================================================

source "$(dirname "${BASH_SOURCE[0]}")/config.sh"

# open_fullscreen "url"
open_fullscreen() {
    local url="$1"
    $BROWSER $BROWSER_FLAGS "$url" &
}

# open_float "url" "window-title"
# Opens as a floating window. Works with Hyprland windowrulev2.
# In your Hyprland config, add:
#   windowrulev2 = float, title:^(SportsLauncher:.*)$
#   windowrulev2 = center, title:^(SportsLauncher:.*)$
#   windowrulev2 = size 1200 800, title:^(SportsLauncher:.*)$
open_float() {
    local url="$1"
    local title="${2:-SportsLauncher: Stream}"
    $BROWSER \
        --window-size=1200,800 \
        --window-position=100,100 \
        --app="$url" \
        --title="$title" \
        &
}

# open_terminal_dashboard — launches tmux dashboard
open_terminal_dashboard() {
    if command -v tmux &>/dev/null; then
        # Kill existing session if running
        tmux kill-session -t "$TMUX_SESSION" 2>/dev/null

        # New session: main pane = dashboard, right pane = scoreboard
        tmux new-session -d -s "$TMUX_SESSION" -x 220 -y 50
        tmux send-keys -t "$TMUX_SESSION" \
            "\"$(dirname "${BASH_SOURCE[0]}")/../ui/dashboard.sh\"" Enter

        # Open in terminal emulator
        if command -v kitty &>/dev/null; then
            kitty --title "SportsLauncher: Dashboard" \
                  tmux attach -t "$TMUX_SESSION" &
        elif command -v alacritty &>/dev/null; then
            alacritty --title "SportsLauncher: Dashboard" \
                      -e tmux attach -t "$TMUX_SESSION" &
        elif command -v foot &>/dev/null; then
            foot --title "SportsLauncher: Dashboard" \
                 tmux attach -t "$TMUX_SESSION" &
        else
            $TERM_EMULATOR -e tmux attach -t "$TMUX_SESSION" &
        fi
    else
        # Fallback: just run the dashboard in current terminal
        "$(dirname "${BASH_SOURCE[0]}")/../ui/dashboard.sh"
    fi
}
