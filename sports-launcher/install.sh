#!/bin/bash
# =============================================================
# Sports Launcher v3 — install.sh
# One-shot setup: permissions, symlink, dep check, Hyprland hint
# =============================================================

set -euo pipefail

LAUNCHER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_PATH="$HOME/.local/bin/sports"

echo ""
echo "  ⚡ Sports Launcher v3 — Setup"
echo "  ─────────────────────────────"

# --- Permissions ---
echo ""
echo "  [1/4] Setting permissions..."
chmod +x "$LAUNCHER_DIR/sports.sh"
chmod +x "$LAUNCHER_DIR/core/"*.sh
chmod +x "$LAUNCHER_DIR/leagues/"*.sh
chmod +x "$LAUNCHER_DIR/ui/"*.sh
echo "        ✓ Done"

# --- Symlink ---
echo ""
echo "  [2/4] Creating symlink → $INSTALL_PATH"
mkdir -p "$(dirname "$INSTALL_PATH")"
ln -sf "$LAUNCHER_DIR/sports.sh" "$INSTALL_PATH"
echo "        ✓ Done  (make sure ~/.local/bin is in your PATH)"

# --- Dependency check ---
echo ""
echo "  [3/4] Checking dependencies..."

check_dep() {
    local cmd="$1"
    local pkg="${2:-$1}"
    local required="${3:-optional}"
    if command -v "$cmd" &>/dev/null; then
        echo "        ✓ ${cmd}"
    else
        if [ "$required" = "required" ]; then
            echo "        ✗ ${cmd} — REQUIRED, install with: sudo pacman -S $pkg  OR  sudo apt install $pkg"
        else
            echo "        ~ ${cmd} — optional ($pkg) — some features will be limited"
        fi
    fi
}

check_dep "curl"         "curl"             required
check_dep "jq"           "jq"               "recommended (MLB live scores)"
check_dep "rofi"         "rofi"             "optional (menu UI)"
check_dep "fzf"          "fzf"              "optional (fallback menu)"
check_dep "tmux"         "tmux"             "optional (dashboard)"
check_dep "notify-send"  "libnotify"        "optional (notifications)"
check_dep "chromium"     "chromium"         "optional (or set BROWSER env var)"

# --- Hyprland config hint ---
echo ""
echo "  [4/4] Hyprland keybind snippet:"
echo ""
cat <<'EOF'
  ─── Add to ~/.config/hypr/hyprland.conf ────────────────────

  # Sports Launcher v3
  bind = SUPER SHIFT, I, exec, sports isl
  bind = SUPER SHIFT, B, exec, sports mlb
  bind = SUPER SHIFT, N, exec, sports nba
  bind = SUPER SHIFT, P, exec, sports ipl
  bind = SUPER, S, exec, sports
  bind = SUPER SHIFT, D, exec, sports dashboard
  bind = SUPER SHIFT, M, exec, sports popup       # ← MLB floating popup

  # Float rules for launcher windows
  windowrulev2 = float,  title:^(SportsLauncher:.*)$
  windowrulev2 = center, title:^(SportsLauncher:.*)$
  windowrulev2 = size 1200 800, title:^(SportsLauncher:.*)$

  # Tighter rules for the score popup specifically
  windowrulev2 = float,       title:^(SportsLauncher: Popup)$
  windowrulev2 = center,      title:^(SportsLauncher: Popup)$
  windowrulev2 = size 480 320, title:^(SportsLauncher: Popup)$
  windowrulev2 = pin,         title:^(SportsLauncher: Popup)$
  windowrulev2 = noborder,    title:^(SportsLauncher: Popup)$
  windowrulev2 = center, title:^(SportsLauncher:.*)$
  windowrulev2 = size 1200 800, title:^(SportsLauncher:.*)$

  ─────────────────────────────────────────────────────────────

  Then run: hyprctl reload

EOF

echo "  ✅ Sports Launcher v3 installed!"
echo "  Run:  sports         → interactive menu"
echo "        sports mlb     → MLB (live auto-detect)"
echo "        sports isl     → ISL (live auto-detect)"
echo "        sports help    → full usage"
echo ""
