#!/bin/bash
# =============================================================
# Sports Launcher v3 — Notify
# Unified notification layer (notify-send + optional sound)
# =============================================================

source "$(dirname "${BASH_SOURCE[0]}")/config.sh"

# notify_info "message"
notify_info() {
    notify-send "$NOTIFY_ICON $NOTIFY_TITLE" "$1" \
        --icon=trophy \
        --urgency=normal \
        --expire-time=4000 2>/dev/null || \
        echo "[$NOTIFY_TITLE] $1"  # fallback to stdout
}

# notify_live "match description"  — high urgency for live games
notify_live() {
    notify-send "$NOTIFY_ICON LIVE" "$1" \
        --icon=trophy \
        --urgency=critical \
        --expire-time=6000 2>/dev/null || \
        echo "[LIVE] $1"

    # Optional: play sound if mpv/paplay available
    if command -v paplay &>/dev/null && [ -f "/usr/share/sounds/freedesktop/stereo/complete.oga" ]; then
        paplay /usr/share/sounds/freedesktop/stereo/complete.oga 2>/dev/null &
    elif command -v mpv &>/dev/null && [ -f "$HOME/.config/sports-launcher/notify.mp3" ]; then
        mpv --no-terminal --volume=60 "$HOME/.config/sports-launcher/notify.mp3" 2>/dev/null &
    fi
}

# notify_warn "message"
notify_warn() {
    notify-send "$NOTIFY_ICON $NOTIFY_TITLE" "$1" \
        --urgency=low \
        --expire-time=3000 2>/dev/null || \
        echo "[WARN] $1"
}
