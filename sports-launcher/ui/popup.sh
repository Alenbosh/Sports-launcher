#!/bin/bash
# =============================================================
# Sports Launcher v3 — MLB Score Popup
# Fetches live game data, writes to temp JSON, opens floating
# chromium --app window that Hyprland floats + centers.
#
# Hyprland rules needed (add to hyprland.conf):
#   windowrulev2 = float,       title:^(SportsLauncher: Popup)$
#   windowrulev2 = center,      title:^(SportsLauncher: Popup)$
#   windowrulev2 = size 480 320, title:^(SportsLauncher: Popup)$
#   windowrulev2 = pin,         title:^(SportsLauncher: Popup)$
#   windowrulev2 = noborder,    title:^(SportsLauncher: Popup)$
# =============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../core/config.sh"
source "$SCRIPT_DIR/../core/notify.sh"

MLB_API="https://statsapi.mlb.com/api/v1"
POPUP_HTML="$SCRIPT_DIR/popup.html"
DATA_FILE="/tmp/sports-launcher-mlb.json"
LOCK_FILE="/tmp/sports-launcher-popup.lock"

# --- Prevent duplicate popup windows ---
if [ -f "$LOCK_FILE" ]; then
    OLD_PID=$(cat "$LOCK_FILE")
    if kill -0 "$OLD_PID" 2>/dev/null; then
        notify_info "Popup already open — bringing to front"
        # Try to focus via hyprctl
        hyprctl dispatch focuswindow "title:SportsLauncher: Popup" 2>/dev/null || true
        exit 0
    fi
fi
echo $$ > "$LOCK_FILE"
trap 'rm -f "$LOCK_FILE"' EXIT

# ------------------------------------------------------------------
# fetch_game_data — writes full payload to DATA_FILE
# Tries favorite team first, then any live game, then today's schedule
# ------------------------------------------------------------------
fetch_game_data() {
    local today
    today=$(date +%Y-%m-%d)

    local schedule_json
    schedule_json=$(curl -sf \
        "${MLB_API}/schedule?sportId=1&date=${today}&hydrate=linescore,team,game(content(media(epg)))" \
        --max-time 8) || {
        echo '{"status":"error","message":"MLB API unreachable"}' > "$DATA_FILE"
        return 1
    }

    if ! command -v jq &>/dev/null; then
        echo '{"status":"error","message":"jq not installed — run: sudo pacman -S jq"}' > "$DATA_FILE"
        return 1
    fi

    # Count total games today
    local total_games
    total_games=$(echo "$schedule_json" | jq '[.dates[0].games // []] | length // 0')

    # Find favorite team live game
    local fav_pk
    fav_pk=$(echo "$schedule_json" | jq -r \
        ".dates[0].games[]? |
         select((.teams.away.team.id == $MLB_FAVORITE_TEAM or .teams.home.team.id == $MLB_FAVORITE_TEAM)
                and .status.abstractGameState == \"Live\") |
         .gamePk" 2>/dev/null | head -n1)

    # Any live game
    local any_pk
    any_pk=$(echo "$schedule_json" | jq -r \
        '.dates[0].games[]? | select(.status.abstractGameState == "Live") | .gamePk' \
        2>/dev/null | head -n1)

    local target_pk="${fav_pk:-$any_pk}"

    # --- LIVE GAME found ---
    if [ -n "$target_pk" ]; then
        # Fetch detailed linescore + play-by-play for this game
        local live_json
        live_json=$(curl -sf \
            "${MLB_API}/game/${target_pk}/linescore" \
            --max-time 8) || live_json="{}"

        local boxscore_json
        boxscore_json=$(curl -sf \
            "${MLB_API}/game/${target_pk}/boxscore" \
            --max-time 8) || boxscore_json="{}"

        # Extract all fields with jq
        jq -n \
            --argjson sched "$schedule_json" \
            --argjson line "$live_json" \
            --argjson box "$boxscore_json" \
            --arg pk "$target_pk" \
            --arg fav "$MLB_FAVORITE_TEAM" \
            --arg date "$today" \
            '{
                status: "live",
                date: $date,
                gamePk: ($pk | tonumber),
                isFavorite: (($sched.dates[0].games[]? | select(.gamePk == ($pk|tonumber)) |
                    (.teams.away.team.id == ($fav|tonumber)) or
                    (.teams.home.team.id == ($fav|tonumber))) // false),

                away: {
                    name: ($sched.dates[0].games[]? | select(.gamePk == ($pk|tonumber)) | .teams.away.team.teamName // "Away"),
                    abbr: ($sched.dates[0].games[]? | select(.gamePk == ($pk|tonumber)) | .teams.away.team.abbreviation // "AWY"),
                    score: ($sched.dates[0].games[]? | select(.gamePk == ($pk|tonumber)) | .teams.away.score // 0),
                    wins:  ($sched.dates[0].games[]? | select(.gamePk == ($pk|tonumber)) | .teams.away.leagueRecord.wins // 0),
                    losses:($sched.dates[0].games[]? | select(.gamePk == ($pk|tonumber)) | .teams.away.leagueRecord.losses // 0)
                },
                home: {
                    name: ($sched.dates[0].games[]? | select(.gamePk == ($pk|tonumber)) | .teams.home.team.teamName // "Home"),
                    abbr: ($sched.dates[0].games[]? | select(.gamePk == ($pk|tonumber)) | .teams.home.team.abbreviation // "HME"),
                    score: ($sched.dates[0].games[]? | select(.gamePk == ($pk|tonumber)) | .teams.home.score // 0),
                    wins:  ($sched.dates[0].games[]? | select(.gamePk == ($pk|tonumber)) | .teams.home.leagueRecord.wins // 0),
                    losses:($sched.dates[0].games[]? | select(.gamePk == ($pk|tonumber)) | .teams.home.leagueRecord.losses // 0)
                },

                inning: ($line.currentInning // 1),
                inningHalf: ($line.inningHalf // "Top"),
                inningOrdinal: ($line.currentInningOrdinal // "1st"),

                balls:   ($line.balls // 0),
                strikes: ($line.strikes // 0),
                outs:    ($line.outs // 0),

                onFirst:  (($line.offense.first  | type) == "object"),
                onSecond: (($line.offense.second | type) == "object"),
                onThird:  (($line.offense.third  | type) == "object"),

                batter:  ($box.teams.home.battingOrder[0:1][]? | $box.teams.home.players["ID\(.)"]?.person.fullName // ""),
                pitcher: ($box.teams.away.pitchers[0:1][]? | $box.teams.away.players["ID\(.)"]?.person.fullName // ""),

                totalGamesToday: '"$total_games"'
            }' > "$DATA_FILE"

    else
        # --- NO LIVE GAME — write today's schedule ---
        jq -n \
            --argjson sched "$schedule_json" \
            --arg date "$today" \
            '{
                status: "scheduled",
                date: $date,
                totalGamesToday: ([$sched.dates[0].games // []] | length),
                games: [
                    $sched.dates[0].games[]? |
                    {
                        gamePk: .gamePk,
                        away: .teams.away.team.abbreviation,
                        home: .teams.home.team.abbreviation,
                        awayRecord: (.teams.away.leagueRecord.wins|tostring) + "-" + (.teams.away.leagueRecord.losses|tostring),
                        homeRecord: (.teams.home.leagueRecord.wins|tostring) + "-" + (.teams.home.leagueRecord.losses|tostring),
                        time: (.gameDate | split("T")[1] | split(":")[0:2] | join(":")),
                        state: .status.abstractGameState
                    }
                ] | .[0:8]
            }' > "$DATA_FILE"
    fi
}

# ------------------------------------------------------------------
# Launch the popup window
# ------------------------------------------------------------------
launch_popup() {
    local data_uri="file://${POPUP_HTML}?data=${DATA_FILE}"

    ${BROWSER} \
        --app="$data_uri" \
        --window-size=480,320 \
        --window-position=100,100 \
        --class="sports-launcher-popup" \
        --title="SportsLauncher: Popup" \
        --disable-infobars \
        --no-default-browser-check \
        &
}

# ------------------------------------------------------------------
# Main
# ------------------------------------------------------------------
notify_info "⚾ Fetching MLB data..."
fetch_game_data && launch_popup || {
    notify_warn "⚾ MLB popup failed — check your connection"
    exit 1
}
