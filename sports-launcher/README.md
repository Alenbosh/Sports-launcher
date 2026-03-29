# ⚡ Sports Launcher v3

A modular, OS-level sports interface for Linux. Press a keybind → get a live game,
a floating score popup, or a terminal scoreboard. Built for Hyprland, works anywhere.

![MLB Popup Preview](https://i.imgur.com/placeholder.png)
<!-- Replace with your own screenshot -->

---

## Features

- **Live MLB detection** via the official MLB Stats API (no API key needed)
- **ISL live match detection** via FanCode scrape
- **Floating score popup** — a `chromium --app` window Hyprland floats and pins over everything, showing score, inning, ball/strike/out count, base runners, batter and pitcher
- **Terminal dashboard** — ANSI scoreboard that polls all leagues every 30s inside tmux
- **rofi / fzf menu** — pick a league interactively, falls back to plain `select` if neither is installed
- **Modular league system** — drop a file in `leagues/`, add one line in `sports.sh`, done
- **Stub leagues ready to wire** — IPL, EPL, NBA files exist and are pluggable

---

## File Structure

```
sports-launcher/
├── sports.sh              # Entry point — run this directly or via symlink
├── install.sh             # One-shot setup script
│
├── core/
│   ├── config.sh          # All URLs, API settings, team IDs, browser config
│   ├── notify.sh          # Unified notification layer (notify-send + optional sound)
│   └── browser.sh         # Window launch: fullscreen, floating, tmux
│
├── leagues/
│   ├── mlb.sh             # MLB — live detection via Stats API + jq
│   ├── isl.sh             # ISL — live match scrape via FanCode
│   ├── ipl.sh             # IPL stub (wire when season starts)
│   ├── epl.sh             # EPL stub
│   └── nba.sh             # NBA stub
│
└── ui/
    ├── menu.sh            # rofi / fzf / select launcher menu
    ├── dashboard.sh       # Terminal live score dashboard (tmux)
    ├── popup.sh           # Fetches MLB data, launches floating popup window
    └── popup.html         # Popup UI — score, count, bases, auto-refresh
```

---

## Manual File Placement

If you're placing files yourself rather than using `install.sh`:

```
~/ (home directory)
└── sports-launcher/           ← clone or extract the whole folder here
    ├── sports.sh
    ├── install.sh
    ├── core/
    ├── leagues/
    └── ui/
```

Then create a symlink so you can call it from anywhere:

```bash
mkdir -p ~/.local/bin
ln -sf ~/sports-launcher/sports.sh ~/.local/bin/sports
chmod +x ~/sports-launcher/sports.sh
chmod +x ~/sports-launcher/core/*.sh
chmod +x ~/sports-launcher/leagues/*.sh
chmod +x ~/sports-launcher/ui/*.sh
```

Make sure `~/.local/bin` is in your `PATH`. Add this to `~/.bashrc` or `~/.zshrc` if it isn't:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

---

## Installation (automatic)

```bash
git clone https://github.com/yourusername/sports-launcher.git ~/sports-launcher
cd ~/sports-launcher
bash install.sh
```

`install.sh` will:
1. Set executable permissions on all scripts
2. Symlink `sports.sh` → `~/.local/bin/sports`
3. Check all dependencies and tell you what's missing
4. Print the exact Hyprland config block to paste

---

## Dependencies

| Tool | Required | Purpose |
|------|----------|---------|
| `curl` | **Required** | Fetching API data and scraping |
| `jq` | Recommended | MLB live scores — without it you get basic status only |
| `chromium` | Recommended | Opening streams and the popup window |
| `rofi` | Optional | Menu UI — falls back to fzf, then plain select |
| `fzf` | Optional | Fallback menu if rofi isn't installed |
| `tmux` | Optional | Terminal dashboard in a proper split session |
| `notify-send` | Optional | Desktop notifications (`libnotify` package) |

Install on Arch:
```bash
sudo pacman -S curl jq chromium rofi fzf tmux libnotify
```

Install on Ubuntu/Debian:
```bash
sudo apt install curl jq chromium-browser rofi fzf tmux libnotify-bin
```

---

## Hyprland Config

Add this block to `~/.config/hypr/hyprland.conf`:

```ini
# Sports Launcher v3 — keybinds
bind = SUPER SHIFT, I, exec, sports isl
bind = SUPER SHIFT, B, exec, sports mlb
bind = SUPER SHIFT, N, exec, sports nba
bind = SUPER SHIFT, P, exec, sports ipl
bind = SUPER, S,       exec, sports
bind = SUPER SHIFT, D, exec, sports dashboard
bind = SUPER SHIFT, M, exec, sports popup

# Float rules for launcher windows
windowrulev2 = float,        title:^(SportsLauncher:.*)$
windowrulev2 = center,       title:^(SportsLauncher:.*)$
windowrulev2 = size 1200 800,title:^(SportsLauncher:.*)$

# Tighter rules for the score popup
windowrulev2 = float,        title:^(SportsLauncher: Popup)$
windowrulev2 = center,       title:^(SportsLauncher: Popup)$
windowrulev2 = size 480 320, title:^(SportsLauncher: Popup)$
windowrulev2 = pin,          title:^(SportsLauncher: Popup)$
windowrulev2 = noborder,     title:^(SportsLauncher: Popup)$
```

Then reload:
```bash
hyprctl reload
```

---

## Usage

```bash
sports                  # interactive menu (rofi / fzf / select)
sports isl              # ISL — live auto-detect, opens on FanCode
sports mlb              # MLB — Athletics first, any live, then schedule
sports mlb live         # any live MLB game regardless of team
sports mlb team         # Athletics only
sports ipl              # IPL schedule
sports epl              # Premier League
sports nba              # NBA scores
sports dashboard        # terminal live scoreboard (tmux)
sports popup            # floating MLB score popup
sports help             # print usage
```

---

## Keybind Reference

| Keybind | Action |
|---------|--------|
| `SUPER + SHIFT + I` | ISL live auto-detect |
| `SUPER + SHIFT + B` | MLB (smart launch) |
| `SUPER + SHIFT + N` | NBA scores |
| `SUPER + SHIFT + P` | IPL schedule |
| `SUPER + SHIFT + M` | MLB floating popup |
| `SUPER + SHIFT + D` | Terminal dashboard |
| `SUPER + S` | Interactive menu |

---

## The Floating Popup

`SUPER + SHIFT + M` opens a compact `480×320` floating window pinned above all other windows showing:

- Team names, abbreviations, win/loss records
- Live score with inning and ▲/▼ half-inning indicator
- Ball / strike / out count as colored dots
- Base runner diamond (lights up amber when occupied)
- Current batter and pitcher names
- 30-second auto-refresh with countdown timer
- Your favorite team name highlighted in gold

The popup reads from `/tmp/sports-launcher-mlb.json` which `popup.sh` writes fresh on each launch.

---

## Customization

### Change your favorite MLB team

Edit `core/config.sh`:

```bash
MLB_FAVORITE_TEAM="133"     # Team ID from MLB Stats API
MLB_FAVORITE_NAME="Athletics"
```

Find your team's ID at:
`https://statsapi.mlb.com/api/v1/teams?sportId=1`

### Change the browser

```bash
BROWSER="firefox"           # or brave, google-chrome, etc.
```

Or set it as an environment variable before calling:
```bash
BROWSER=firefox sports mlb
```

### Change the dashboard refresh rate

```bash
POLL_INTERVAL=60            # seconds between refreshes
```

### Add a new league

1. Create `leagues/yourleague.sh` with two functions:
```bash
yourleague_launch() {
    notify_info "Opening YourLeague"
    open_fullscreen "https://yourleague.com/scores"
}

yourleague_score_line() {
    echo "🏆 YourLeague — status here"
}
```

2. Source it in `sports.sh`:
```bash
source "$SCRIPT_DIR/leagues/yourleague.sh"
```

3. Add a case in `route()`:
```bash
yourleague) yourleague_launch ;;
```

4. Add an entry in `ui/menu.sh`:
```bash
"🏆  YOURS       Your League Description"
```

---

## How MLB Live Detection Works

```
sports popup / sports mlb
        │
        ▼
MLB Stats API — today's schedule with linescore hydration
        │
        ├─ Athletics game live? ──► open Athletics gameday + notify score
        │
        ├─ Any game live? ────────► open that gameday + notify score
        │
        └─ Nothing live ──────────► open scores / schedule page
```

The Stats API is `statsapi.mlb.com` — it's public, official, and requires no API key.
The popup additionally fetches the boxscore endpoint for batter/pitcher names.

---

## Notes

- The popup uses `chromium --app` which strips all browser chrome (tabs, address bar). Hyprland matches it by window title `SportsLauncher: Popup` and applies the float/pin rules.
- The `pin` windowrule keeps the popup visible over fullscreen applications — useful when watching a stream.
- ISL detection depends on FanCode's page structure. If it stops working, update the `grep` pattern in `leagues/isl.sh`.
- The lock file at `/tmp/sports-launcher-popup.lock` prevents duplicate popup windows. If a popup gets stuck, delete it: `rm /tmp/sports-launcher-popup.lock`

---

## License

MIT — do whatever you want with it.
