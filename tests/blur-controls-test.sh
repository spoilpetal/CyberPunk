#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export HOME="$T/home" MOCK_LOG="$T/log" HYPRLAND_INSTANCE_SIGNATURE=test PATH="$T/bin:$PATH"
mkdir -p "$HOME/.local/bin" "$HOME/.config/waybar" "$T/bin"
cat > "$T/bin/hyprctl" <<'MOCK'
#!/usr/bin/env bash
printf 'hyprctl %s\n' "$*" >> "$MOCK_LOG"
[[ "${MOCK_HYPRCTL_FAIL:-0}" != 1 ]] || { echo 'mock failure' >&2; exit 1; }
if [[ "${1:-}" == getoption ]]; then
  case "${2:-}" in
    decoration.active_opacity) echo 'float: 0.700000' ;;
    decoration.inactive_opacity) echo 'float: 0.860000' ;;
    *) exit 2 ;;
  esac
  exit 0
fi
[[ "${1:-}" != eval ]] || echo ok
MOCK
for name in pkill sleep waybar; do printf '#!/usr/bin/env bash\nexit 0\n' > "$T/bin/$name"; done
chmod 755 "$T/bin/"*
for name in cyberarch-blur-common backblur wayblur uniblur; do install -m 755 "$PROJECT_DIR/payload/home/.local/bin/$name" "$HOME/.local/bin/$name"; done
for name in config.jsonc style.css wallust-colors.css; do install -m 644 "$PROJECT_DIR/payload/home/.config/waybar/$name" "$HOME/.config/waybar/$name"; done
source "$HOME/.local/bin/cyberarch-blur-common"
HYPR_CONFIG="$PROJECT_DIR/payload/home/.config/hypr/hyprland.lua"
grep -A5 -F 'blur = {' "$HYPR_CONFIG" | grep -Fq 'size      = 3,'
grep -A5 -F 'blur = {' "$HYPR_CONFIG" | grep -Fq 'passes    = 1,'
grep -A5 -F 'blur = {' "$HYPR_CONFIG" | grep -Fq 'vibrancy  = 0.0,'
echo 'PASS: shipped Hyprland background blur matches verified profile'
[[ "$(parse_percent 80.9%)" == 0.8090 ]] || exit 1
if parse_percent 100.1% >/dev/null 2>&1; then echo 'FAIL: range'; exit 1; fi
"$HOME/.local/bin/backblur" 80.9% >/dev/null
grep -Fq 'getoption decoration.active_opacity' "$MOCK_LOG"
grep -Fq 'getoption decoration.inactive_opacity' "$MOCK_LOG"
grep -Fq 'active_opacity = 0.8090, inactive_opacity = 0.8600' "$MOCK_LOG"
grep -Fxq active=0.8090 "$HOME/.local/state/cyberpunk/backblur.state"
grep -Fxq inactive=0.8600 "$HOME/.local/state/cyberpunk/backblur.state"
grep -Fq 'active_opacity = 0.8090' "$HOME/.config/hypr/backblur.lua"
echo 'PASS: active opacity runtime and persistence'
"$HOME/.local/bin/backblur" -inactive 50% >/dev/null
grep -Fq 'active_opacity = 0.8090, inactive_opacity = 0.5000' "$MOCK_LOG"
grep -Fxq active=0.8090 "$HOME/.local/state/cyberpunk/backblur.state"
grep -Fxq inactive=0.5000 "$HOME/.local/state/cyberpunk/backblur.state"
"$HOME/.local/bin/backblur" status | grep -Fq 'inactive=0.5000'
"$HOME/.local/bin/backblur" off >/dev/null
grep -Fxq active=1.0000 "$HOME/.local/state/cyberpunk/backblur.state"
grep -Fxq inactive=1.0000 "$HOME/.local/state/cyberpunk/backblur.state"
echo 'PASS: independent inactive value, status, and off'
if MOCK_HYPRCTL_FAIL=1 "$HOME/.local/bin/backblur" 40% >/dev/null 2>&1; then echo 'FAIL: false success'; exit 1; fi
grep -Fxq active=1.0000 "$HOME/.local/state/cyberpunk/backblur.state"
echo 'PASS: runtime errors do not mutate persistent settings'
"$HOME/.local/bin/wayblur" 80.9% >/dev/null
grep -Fq 'window#waybar' "$HOME/.config/waybar/blur-opacity.css"
grep -Fq 'opacity: 0.8090' "$HOME/.config/waybar/blur-opacity.css"
grep -Fq 'layerrule blur on, match:namespace waybar' "$MOCK_LOG"
echo 'PASS: WayBlur remains unchanged'
"$HOME/.local/bin/uniblur" 80.9% >/dev/null
grep -Fq 'active_opacity = 0.8090' "$HOME/.config/hypr/backblur.lua"
grep -Fq 'inactive_opacity = 0.8090' "$HOME/.config/hypr/backblur.lua"
grep -Fq 'opacity: 0.8090' "$HOME/.config/waybar/blur-opacity.css"
echo 'PASS: UniBlur keeps both opacity values synchronized'
