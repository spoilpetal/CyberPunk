#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEMP_ROOT"' EXIT
TEST_HOME="$TEMP_ROOT/home"
MOCK_BIN="$TEMP_ROOT/bin"
MOCK_LOG="$TEMP_ROOT/mock.log"
mkdir -p "$TEST_HOME/.local/bin" "$TEST_HOME/.config/waybar" "$TEST_HOME/.config/kitty" "$MOCK_BIN"
export HOME="$TEST_HOME" MOCK_LOG
export HYPRLAND_INSTANCE_SIGNATURE="cyberarch-test"
export PATH="$MOCK_BIN:$PATH"

for name in hyprctl pkill sleep waybar; do
    case "$name" in
        hyprctl) body='printf "hyprctl %s\\n" "$*" >> "$MOCK_LOG"' ;;
        waybar) body='printf "waybar %s\\n" "$*" >> "$MOCK_LOG"' ;;
        *) body='exit 0' ;;
    esac
    printf '#!/usr/bin/env bash\\n%s\\n' "$body" > "$MOCK_BIN/$name"
    chmod 755 "$MOCK_BIN/$name"
done

for name in cyberarch-blur-common backblur wayblur uniblur; do
    install -m 755 "$PROJECT_DIR/payload/home/.local/bin/$name" "$TEST_HOME/.local/bin/$name"
done
for name in config.jsonc style.css wallust-colors.css; do
    install -m 644 "$PROJECT_DIR/payload/home/.config/waybar/$name" "$TEST_HOME/.config/waybar/$name"
done
install -m 600 "$PROJECT_DIR/payload/home/.config/kitty/cyberarch-transparency.conf" "$TEST_HOME/.config/kitty/cyberarch-transparency.conf"

source "$TEST_HOME/.local/bin/cyberarch-blur-common"
[[ "$(parse_percent '80.9%')" == "0.8090" ]] || { echo 'FAIL: decimal percent parse'; exit 1; }
[[ "$(blur_size "$(parse_percent '80.9%')")" == "16" ]] || { echo 'FAIL: blur-size mapping'; exit 1; }
if parse_percent '100.1%' >/dev/null 2>&1; then
    echo 'FAIL: out-of-range percentage accepted'
    exit 1
fi
echo 'PASS: decimal percentage parsing and range validation'

"$TEST_HOME/.local/bin/backblur" '80.9%' >/dev/null
grep -Fq 'background_opacity 0.8090' "$TEST_HOME/.config/kitty/cyberarch-transparency.conf" || { echo 'FAIL: Kitty background opacity'; exit 1; }
grep -Fq 'foreground content stays opaque' "$TEST_HOME/.config/kitty/cyberarch-transparency.conf" || { echo 'FAIL: foreground-preserving config comment'; exit 1; }
if grep -Eq 'active_opacity|inactive_opacity|fullscreen_opacity' "$MOCK_LOG"; then
    echo 'FAIL: backblur must not change whole-window opacity'
    exit 1
fi
echo 'PASS: backblur changes Kitty background opacity only'

"$TEST_HOME/.local/bin/backblur" off >/dev/null
grep -Fq 'background_opacity 1.0000' "$TEST_HOME/.config/kitty/cyberarch-transparency.conf" || { echo 'FAIL: backblur off reset'; exit 1; }
echo 'PASS: backblur off restores opaque Kitty background'

"$TEST_HOME/.local/bin/wayblur" '80.9%' >/dev/null
grep -Fq 'window#waybar' "$TEST_HOME/.config/waybar/blur-opacity.css" || { echo 'FAIL: Waybar window opacity CSS'; exit 1; }
grep -Fq 'opacity: 0.8090' "$TEST_HOME/.config/waybar/blur-opacity.css" || { echo 'FAIL: whole-Waybar opacity value'; exit 1; }
grep -Fq 'layerrule blur on, match:namespace waybar' "$MOCK_LOG" || { echo 'FAIL: Waybar layer blur rule'; exit 1; }
echo 'PASS: whole-Waybar opacity and Hyprland layer blur'

"$TEST_HOME/.local/bin/uniblur" '80.9%' >/dev/null
grep -Fq 'background_opacity 0.8090' "$TEST_HOME/.config/kitty/cyberarch-transparency.conf" || { echo 'FAIL: unified Kitty background opacity'; exit 1; }
grep -Fq 'opacity: 0.8090' "$TEST_HOME/.config/waybar/blur-opacity.css" || { echo 'FAIL: unified Waybar opacity'; exit 1; }
if grep -Eq 'active_opacity|inactive_opacity|fullscreen_opacity' "$MOCK_LOG"; then
    echo 'FAIL: uniblur must not change whole-window opacity'
    exit 1
fi
echo 'PASS: uniblur applies Kitty background and Waybar opacity without fading app foregrounds'
