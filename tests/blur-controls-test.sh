#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEMP_ROOT"' EXIT
TEST_HOME="$TEMP_ROOT/home"
MOCK_BIN="$TEMP_ROOT/bin"
MOCK_LOG="$TEMP_ROOT/mock.log"
mkdir -p "$TEST_HOME/.local/bin" "$TEST_HOME/.config/waybar" "$TEST_HOME/.config/hypr" "$MOCK_BIN"
export HOME="$TEST_HOME" MOCK_LOG HYPRLAND_INSTANCE_SIGNATURE="cyberpunk-test" PATH="$MOCK_BIN:$PATH"
cat > "$MOCK_BIN/hyprctl" <<'MOCK'
#!/usr/bin/env bash
printf 'hyprctl %s\\n' "$*" >> "$MOCK_LOG"
MOCK
cat > "$MOCK_BIN/pkill" <<'MOCK'
#!/usr/bin/env bash
exit 0
MOCK
cat > "$MOCK_BIN/sleep" <<'MOCK'
#!/usr/bin/env bash
exit 0
MOCK
cat > "$MOCK_BIN/waybar" <<'MOCK'
#!/usr/bin/env bash
printf 'waybar %s\\n' "$*" >> "$MOCK_LOG"
MOCK
chmod 755 "$MOCK_BIN/"*

for name in cyberarch-blur-common backblur wayblur uniblur; do install -m 755 "$PROJECT_DIR/payload/home/.local/bin/$name" "$TEST_HOME/.local/bin/$name"; done
for name in config.jsonc style.css wallust-colors.css; do install -m 644 "$PROJECT_DIR/payload/home/.config/waybar/$name" "$TEST_HOME/.config/waybar/$name"; done
install -m 644 "$PROJECT_DIR/payload/home/.config/hypr/hyprland.lua" "$TEST_HOME/.config/hypr/hyprland.lua"
source "$TEST_HOME/.local/bin/cyberarch-blur-common"
[[ "$(parse_percent '80.9%')" == "0.8090" ]] || { echo 'FAIL: decimal percent parse'; exit 1; }
if parse_percent '100.1%' >/dev/null 2>&1; then echo 'FAIL: out-of-range percentage accepted'; exit 1; fi
echo 'PASS: decimal percentage parsing and range validation'
"$TEST_HOME/.local/bin/backblur" '80.9%' >/dev/null
grep -Fq 'active_opacity   = 0.8090,' "$TEST_HOME/.config/hypr/hyprland.lua" || { echo 'FAIL: persistent active opacity'; exit 1; }
grep -Fq 'inactive_opacity   = 0.8090,' "$TEST_HOME/.config/hypr/hyprland.lua" || { echo 'FAIL: persistent inactive opacity'; exit 1; }
grep -Fq 'fullscreen_opacity = 0.8090,' "$TEST_HOME/.config/hypr/hyprland.lua" || { echo 'FAIL: persistent fullscreen opacity'; exit 1; }
grep -Fq 'fullscreen_opacity = 0.8090,' "$TEST_HOME/.config/hypr/hyprland.lua" || { echo 'FAIL: persistent fullscreen opacity'; exit 1; }
grep -Fq 'hyprctl keyword decoration:active_opacity 0.8090' "$MOCK_LOG" || { echo 'FAIL: runtime active opacity'; exit 1; }
grep -Fq 'hyprctl keyword decoration:inactive_opacity 0.8090' "$MOCK_LOG" || { echo 'FAIL: runtime inactive opacity'; exit 1; }
grep -Fq 'hyprctl keyword decoration:fullscreen_opacity 0.8090' "$MOCK_LOG" || { echo 'FAIL: runtime fullscreen opacity'; exit 1; }
grep -Fq 'hyprctl keyword decoration:fullscreen_opacity 0.8090' "$MOCK_LOG" || { echo 'FAIL: runtime fullscreen opacity'; exit 1; }
grep -Fq 'hyprctl keyword decoration:blur:enabled true' "$MOCK_LOG" || { echo 'FAIL: runtime blur'; exit 1; }
grep -Fq 'hyprctl keyword decoration:blur:ignore_opacity true' "$MOCK_LOG" || { echo 'FAIL: ignore opacity'; exit 1; }
[[ ! -e "$TEST_HOME/.config/kitty/cyberarch-transparency.conf" ]] || { echo 'FAIL: backblur still writes Kitty config'; exit 1; }
echo 'PASS: BackBlur updates Hyprland opacity and blur persistently'
"$TEST_HOME/.local/bin/backblur" off >/dev/null
grep -Fq 'active_opacity   = 1.0000,' "$TEST_HOME/.config/hypr/hyprland.lua" || { echo 'FAIL: active reset'; exit 1; }
grep -Fq 'inactive_opacity   = 1.0000,' "$TEST_HOME/.config/hypr/hyprland.lua" || { echo 'FAIL: inactive reset'; exit 1; }
grep -Fq 'fullscreen_opacity = 1.0000,' "$TEST_HOME/.config/hypr/hyprland.lua" || { echo 'FAIL: fullscreen reset'; exit 1; }
grep -Fq 'fullscreen_opacity = 1.0000,' "$TEST_HOME/.config/hypr/hyprland.lua" || { echo 'FAIL: fullscreen reset'; exit 1; }
echo 'PASS: backblur off restores opaque windows'
"$TEST_HOME/.local/bin/wayblur" '80.9%' >/dev/null
grep -Fq 'window#waybar' "$TEST_HOME/.config/waybar/blur-opacity.css" || { echo 'FAIL: Waybar window opacity'; exit 1; }
grep -Fq 'opacity: 0.8090' "$TEST_HOME/.config/waybar/blur-opacity.css" || { echo 'FAIL: Waybar opacity value'; exit 1; }
grep -Fq 'layerrule blur on, match:namespace waybar' "$MOCK_LOG" || { echo 'FAIL: Waybar blur rule'; exit 1; }
echo 'PASS: whole-Waybar opacity and blur'
"$TEST_HOME/.local/bin/uniblur" '80.9%' >/dev/null
grep -Fq 'active_opacity   = 0.8090,' "$TEST_HOME/.config/hypr/hyprland.lua" || { echo 'FAIL: unified window opacity'; exit 1; }
grep -Fq 'opacity: 0.8090' "$TEST_HOME/.config/waybar/blur-opacity.css" || { echo 'FAIL: unified Waybar opacity'; exit 1; }
echo 'PASS: uniblur applies window and Waybar opacity'
