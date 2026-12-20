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
    decoration.blur.size) echo 'int: 3' ;;
    decoration.active_opacity) echo 'float: 0.900000' ;;
    decoration.inactive_opacity) echo 'float: 0.860000' ;;
    *) exit 2 ;;
  esac
  exit 0
fi
[[ "${1:-}" != eval ]] || echo ok
MOCK
for name in pkill sleep waybar; do printf '#!/usr/bin/env bash\nexit 0\n' > "$T/bin/$name"; done
chmod 755 "$T/bin/"*
for name in cyberarch-blur-common cyberpunk-effects wayblur uniblur; do install -m 755 "$PROJECT_DIR/payload/home/.local/bin/$name" "$HOME/.local/bin/$name"; done
for name in config.jsonc style.css wallust-colors.css; do install -m 644 "$PROJECT_DIR/payload/home/.config/waybar/$name" "$HOME/.config/waybar/$name"; done
source "$HOME/.local/bin/cyberarch-blur-common"
"$HOME/.local/bin/cyberpunk-effects" blur-up >/dev/null
grep -Fq 'size = 4' "$MOCK_LOG"
grep -Fxq 'blur=20' "$HOME/.local/state/cyberpunk/effects.state"
grep -Fq 'size = 4' "$HOME/.config/hypr/effects.lua"
echo 'PASS: blur shortcut increments 5%, applies immediately, and persists'
"$HOME/.local/bin/cyberpunk-effects" transparency-up >/dev/null
grep -Fxq 'active=85' "$HOME/.local/state/cyberpunk/effects.state"
grep -Fxq 'inactive=81' "$HOME/.local/state/cyberpunk/effects.state"
grep -Fq 'active_opacity = 0.8500' "$HOME/.config/hypr/effects.lua"
echo 'PASS: opacity shortcut adjusts focused and unfocused windows independently'
"$HOME/.local/bin/cyberpunk-effects" opacity-set 70% >/dev/null
grep -Fxq 'active=70' "$HOME/.local/state/cyberpunk/effects.state"
grep -Fxq 'inactive=70' "$HOME/.local/state/cyberpunk/effects.state"
"$HOME/.local/bin/wayblur" 70% >/dev/null
grep -Fq 'opacity: 0.7000' "$HOME/.config/waybar/blur-opacity.css"
"$HOME/.local/bin/uniblur" 65% >/dev/null
grep -Fxq 'active=65' "$HOME/.local/state/cyberpunk/effects.state"
grep -Fq 'opacity: 0.6500' "$HOME/.config/waybar/blur-opacity.css"
echo 'PASS: WayBlur and UniBlur remain functional without BackBlur'
if MOCK_HYPRCTL_FAIL=1 "$HOME/.local/bin/cyberpunk-effects" blur-down >/dev/null 2>&1; then echo 'FAIL: false success'; exit 1; fi
grep -Fxq 'blur=20' "$HOME/.local/state/cyberpunk/effects.state"
echo 'PASS: runtime errors do not mutate persistent state'
grep -Fq 'SUPER + CTRL + up' "$PROJECT_DIR/payload/home/.config/hypr/hyprland.lua"
grep -Fq 'SUPER + CTRL + down' "$PROJECT_DIR/payload/home/.config/hypr/hyprland.lua"
grep -Fq 'SUPER + ALT + up' "$PROJECT_DIR/payload/home/.config/hypr/hyprland.lua"
grep -Fq 'SUPER + ALT + down' "$PROJECT_DIR/payload/home/.config/hypr/hyprland.lua"
[[ ! -e "$PROJECT_DIR/payload/home/.local/bin/backblur" ]]
echo 'PASS: shortcuts are wired and standalone BackBlur command is removed'
