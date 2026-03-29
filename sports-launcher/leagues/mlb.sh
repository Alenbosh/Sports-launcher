#!/bin/bash
# =============================================================
# Sports Launcher v3 — MLB Module
# Uses the official MLB Stats API (public, no key needed)
# Detects live games, shows score + inning in notification
# =============================================================

SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"
source "$SCRIPT_DIR/../core/config.sh"
source "$SCRIPT_DIR/../core/notify.sh"
source "$SCRIPT_DIR/../core/browser.sh"

MLB_API="https://statsapi.mlb.com/api/v1"

# ------------------------------------------------------------------
# mlb_get_live_games
# Returns JSON of today's games from the Schedule endpoint
# ------------------------------------------------------------------
mlb_get_live_games() {
    local today
    today=$(date +%Y-%m-%d)
    curl -sf \
        "${MLB_API}/schedule?sportId=1&date=${today}&hydrate=linescore,team,game(content(media(epg)))" \
        --max-time 8
}

# ------------------------------------------------------------------
# mlb_parse_game "json" "gamePk"
# Extracts score + inning info for a given game
# ------------------------------------------------------------------
mlb_parse_game() {
    local json="$1"
    local pk="$2"

    # Requires jq
    if ! command -v jq &>/dev/null; then
        echo "Score unavailable (jq not installed)"
        return
    fi

    local away_team away_score home_team home_score inning inning_state
    away_team=$(echo "$json"  | jq -r ".dates[0].games[] | select(.gamePk==$pk) | .teams.away.team.teamName")
    home_team=$(echo "$json"  | jq -r ".dates[0].games[] | select(.gamePk==$pk) | .teams.home.team.teamName")
    away_score=$(echo "$json" | jq -r ".dates[0].games[] | select(.gamePk==$pk) | .teams.away.score // 0")
    home_score=$(echo "$json" | jq -r ".dates[0].games[] | select(.gamePk==$pk) | .teams.home.score // 0")
    inning=$(echo "$json"     | jq -r ".dates[0].games[] | select(.gamePk==$pk) | .linescore.currentInning // \"?\"")
    inning_state=$(echo "$json" | jq -r ".dates[0].games[] | select(.gamePk==$pk) | .linescore.inningHalf // \"\"")

    echo "${inning_state} ${inning} | ${away_team} ${away_score} — ${home_team} ${home_score}"
}

# ------------------------------------------------------------------
# mlb_launch_mode: "live" | "schedule" | "team"
# ------------------------------------------------------------------
mlb_launch() {
    local mode="${1:-auto}"

    local json
    json=$(mlb_get_live_games)

    if [ -z "$json" ]; then
        notify_warn "MLB: Can't reach API — opening scores page"
        open_fullscreen "https://www.mlb.com/scores"
        return
    fi

    # Find the Athletics game (gamePk)
    local fav_pk=""
    if command -v jq &>/dev/null; then
        fav_pk=$(echo "$json" | jq -r \
            ".dates[0].games[] | select(
                (.teams.away.team.id == $MLB_FAVORITE_TEAM) or
                (.teams.home.team.id == $MLB_FAVORITE_TEAM)
            ) | select(.status.abstractGameState == \"Live\") | .gamePk" 2>/dev/null | head -n1)
    fi

    # Any live game
    local any_live_pk=""
    if command -v jq &>/dev/null; then
        any_live_pk=$(echo "$json" | jq -r \
            ".dates[0].games[] | select(.status.abstractGameState == \"Live\") | .gamePk" 2>/dev/null | head -n1)
    fi

    case "$mode" in
        team|athletics)
            if [ -n "$fav_pk" ]; then
                local score_str
                score_str=$(mlb_parse_game "$json" "$fav_pk")
                notify_live "⚾ Athletics LIVE — ${score_str}"
                open_fullscreen "https://www.mlb.com/gameday/${fav_pk}/live"
            else
                notify_info "No Athletics live game — opening schedule"
                open_fullscreen "https://www.mlb.com/athletics/schedule"
            fi
            ;;

        live)
            if [ -n "$any_live_pk" ]; then
                local score_str
                score_str=$(mlb_parse_game "$json" "$any_live_pk")
                notify_live "⚾ MLB Live — ${score_str}"
                open_fullscreen "https://www.mlb.com/gameday/${any_live_pk}/live"
            else
                notify_info "No MLB live games right now — opening scores"
                open_fullscreen "https://www.mlb.com/scores"
            fi
            ;;

        auto|*)
            # Prefer Athletics live, fall back to any live, then schedule
            if [ -n "$fav_pk" ]; then
                local score_str
                score_str=$(mlb_parse_game "$json" "$fav_pk")
                notify_live "⚾ Athletics LIVE — ${score_str}"
                open_fullscreen "https://www.mlb.com/gameday/${fav_pk}/live"
            elif [ -n "$any_live_pk" ]; then
                local score_str
                score_str=$(mlb_parse_game "$json" "$any_live_pk")
                notify_live "⚾ MLB Live — ${score_str}"
                open_fullscreen "https://www.mlb.com/gameday/${any_live_pk}/live"
            else
                notify_info "No live MLB games — opening scores"
                open_fullscreen "https://www.mlb.com/scores"
            fi
            ;;
    esac
}

# ------------------------------------------------------------------
# mlb_score_line — used by the dashboard, outputs a plain status line
# ------------------------------------------------------------------
mlb_score_line() {
    local json
    json=$(mlb_get_live_games) || { echo "⚾ MLB — API unavailable"; return; }

    if ! command -v jq &>/dev/null; then
        echo "⚾ MLB — install jq for live scores"
        return
    fi

    local live_count
    live_count=$(echo "$json" | jq '[.dates[0].games[] | select(.status.abstractGameState == "Live")] | length' 2>/dev/null)

    if [ "${live_count:-0}" -gt 0 ]; then
        echo "⚾ MLB — ${live_count} game(s) LIVE"
        echo "$json" | jq -r \
            '.dates[0].games[] | select(.status.abstractGameState == "Live") |
            "  " + .teams.away.team.abbreviation + " " + (.teams.away.score|tostring) +
            " — " + .teams.home.team.abbreviation + " " + (.teams.home.score|tostring) +
            "  (" + (.linescore.inningHalf//"") + " " + (.linescore.currentInning|tostring) + ")"' \
            2>/dev/null
    else
        local today_count
        today_count=$(echo "$json" | jq '[.dates[0].games[]] | length' 2>/dev/null)
        echo "⚾ MLB — ${today_count:-0} game(s) today, none live"
    fi
}
