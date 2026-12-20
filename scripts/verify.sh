#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

failed=0
pass() { printf 'PASS: %s\n' "$1"; }
bad() { printf 'FAIL: %s\n' "$1" >&2; failed=1; }

while IFS= read -r -d '' script; do
    if /usr/bin/bash -n "$script"; then
        pass "Bash syntax: ${script#./}"
    else
        bad "Bash syntax: ${script#./}"
    fi
done < <(find scripts payload/home/.local/bin payload/home/.local/share/cyberpunk-theme -type f \
    \( -perm /111 -o -name '*.sh' \) -print0)

for script in scripts/install.sh scripts/restore.sh scripts/build-dependencies.sh; do
    if [[ -x "$script" ]]; then
        pass "Executable: $script"
    else
        bad "Executable: $script"
    fi
done
for script in scripts/install.sh scripts/restore.sh scripts/build-dependencies.sh scripts/verify.sh scripts/recovery-state.sh scripts/bashrc-integration.sh scripts/sddm-integration.sh; do
    if [[ "$(head -n 1 "$script")" == '#!/usr/bin/env bash' ]]; then
        pass "Shebang: $script"
    else
        bad "Shebang missing or misplaced: $script"
    fi
done

for file in packages/required.txt packages/official.txt packages/bundled.txt; do
    if [[ -s "$file" ]]; then
        pass "Manifest exists: $file"
    else
        bad "Manifest missing or empty: $file"
    fi
done

if [[ -s packages/required.txt && -s packages/official.txt && -s packages/bundled.txt ]] &&
   diff -q <(sort packages/required.txt) <(sort -u packages/required.txt) >/dev/null &&
   diff -q <(sort packages/official.txt) <(sort -u packages/official.txt) >/dev/null &&
   diff -q <(sort packages/bundled.txt) <(sort -u packages/bundled.txt) >/dev/null &&
   diff -q <(comm -23 <(sort packages/required.txt) <(sort packages/official.txt)) <(sort packages/bundled.txt) >/dev/null &&
   [[ -z "$(comm -12 <(sort packages/official.txt) <(sort packages/bundled.txt))" ]]; then
    pass 'Package manifests are unique, disjoint, and cover required.txt'
else
    bad 'Package manifest consistency'
fi

if [[ -f dist/dependencies/SHA256SUMS && ! -L dist/dependencies/SHA256SUMS ]] &&
   (cd dist/dependencies && sha256sum --check --strict SHA256SUMS); then
    pass 'Bundled dependency checksums'
else
    bad 'Bundled dependency checksums'
fi

for file in \
    payload/home/.config/waybar/wallust-colors.css \
    payload/home/.config/wofi/wallust-colors.css \
    payload/home/.local/share/cyberpunk-theme/kitty/wallust-colors.conf; do
    if [[ -f "$file" ]]; then
        pass "Wallust target staged: $file"
    else
        bad "Wallust target missing: $file"
    fi
done

if command -v jq >/dev/null 2>&1; then
    if jq empty payload/home/.config/waybar/config.jsonc; then
        pass 'Waybar configuration JSON syntax'
    else
        bad 'Waybar configuration JSON syntax'
    fi
else
    pass 'Waybar JSON syntax check skipped (jq is optional)'
fi

if grep -q 'target = .*\.config/waybar/wallust-colors.css' payload/home/.local/share/cyberpunk-theme/wallust/wallust.toml &&
   grep -Fq '@define-color cyber_waybar_bg {background};' payload/home/.local/share/cyberpunk-theme/wallust/templates/waybar.css &&
   grep -q 'target = .*\.config/wofi/wallust-colors.css' payload/home/.local/share/cyberpunk-theme/wallust/wallust.toml &&
   grep -q 'WALLUST_DIR="\$THEME_DIR/wallust"' payload/home/.local/bin/cyberarch-wallpaper; then
    pass 'Wallpaper and Wallust paths are connected'
else
    bad 'Wallpaper and Wallust path integration'
fi

if grep -Fq 'image_source="$HOME/.config/neofetch/night-city.png"' payload/home/.config/neofetch/config.conf &&
   [[ -s payload/home/.config/neofetch/night-city.png ]] &&
   grep -Fq 'destination="$HOME/.config/neofetch/night-city.png"' payload/home/.local/bin/neochange; then
    pass 'Neofetch default artwork exists and neochange replaces the configured image'
else
    bad 'Neofetch default artwork and neochange target are inconsistent'
fi

if [[ -d payload ]] && ! find payload -mindepth 1 ! -type d ! -type f -print -quit | grep -q .; then
    pass 'Payload contains only regular files and directories'
else
    bad 'Payload contains unsupported file types'
fi

for script in \
    payload/home/.local/bin/cyberarch-wallpaper \
    payload/home/.local/bin/cyberarch-random-wallpaper \
    payload/home/.local/bin/cyberarch-waybar-identity \
    payload/home/.local/bin/neochange \
    payload/home/.local/bin/changewall \
    payload/home/.local/bin/wayblur \
    payload/home/.local/bin/uniblur \
    payload/home/.local/bin/cyberarch-blur-common \
    payload/home/.local/bin/cyberarch-screenshot \
    payload/home/.local/bin/cyberarch-start-dunst \
    payload/home/.local/bin/cyberarch-toggle-waybar \
    payload/home/.local/bin/cyberarch-exit-session \
    payload/home/.local/bin/cyberpunk-glow \
    payload/home/.local/share/cyberpunk-theme/hypr/wallpaper-borders.sh; do
    if [[ -x "$script" ]]; then
        pass "Payload executable: $script"
    else
        bad "Payload script is not executable: $script"
    fi
done

if [[ -s scripts/recovery-state.sh ]] && grep -q 'INSTALL-STATE:' scripts/recovery-state.sh &&
   grep -q 'write_marker preparing' scripts/install.sh &&
   grep -q 'write_marker packages' scripts/install.sh &&
   grep -q 'write_marker deploying' scripts/install.sh &&
   grep -q 'required.txt' scripts/install.sh &&
   grep -q 'INSTALL-STATE' scripts/install.sh &&
   grep -q 'cyber_state_preflight' scripts/install.sh &&
   grep -q 'cyber_state_preflight' scripts/restore.sh &&
   grep -q 'DEPLOY-PROGRESS' scripts/recovery-state.sh &&
   grep -q 'RESTORE-PROGRESS' scripts/recovery-state.sh &&
   grep -q 'cyber_state_append_progress' scripts/install.sh &&
   grep -q 'cyber_bashrc_stage' scripts/install.sh &&
   grep -q 'pacman -Syu' scripts/install.sh &&
   grep -q 'LocalFileSigLevel' scripts/install.sh &&
   grep -q 'cyber_sddm_prompt_boot_enable' scripts/install.sh &&
   grep -q 'cyber_sddm_enable_at_boot' scripts/install.sh &&
   grep -q 'Enable SDDM at boot' scripts/sddm-integration.sh &&
   grep -Fq 'Current=night-city-blackwall' payload/usr/lib/sddm/sddm.conf.d/zz-cyberpunk.conf &&
   grep -Fq 'export PATH="$HOME/.local/bin:$PATH"' scripts/bashrc-integration.sh &&
   grep -q '\$THEME_DIR/hypr/wallpaper-borders.sh' payload/home/.local/bin/cyberarch-wallpaper &&
   ! grep -q 'cybershot hotkey' payload/home/.config/hypr/hyprland.lua &&
   grep -q 'cyberarch-start-dunst' payload/home/.config/hypr/hyprland.lua &&
   grep -q 'cyberarch-toggle-waybar' payload/home/.config/hypr/hyprland.lua &&
   grep -q 'cyberarch-exit-session' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'hl.env("XDG_CURRENT_DESKTOP", "Hyprland")' payload/home/.config/hypr/hyprland.lua &&
   grep -q 'org.freedesktop.impl.portal.ScreenCast=hyprland' payload/home/.config/xdg-desktop-portal/portals.conf &&
   grep -q 'RECOVERY CONFLICT' scripts/recovery-state.sh; then
    pass 'Installer markers, manifest validation, and recovery checksum safeguards'
else
    bad 'Installer marker, manifest, or recovery checksum safeguards'
fi

if [[ -x tests/recovery-state-test.sh ]] && bash -n tests/recovery-state-test.sh && tests/recovery-state-test.sh; then
    pass 'Recovery-state conflict behavior tests'
else
    bad 'Recovery-state conflict behavior tests'
fi

if grep -Fxq 'qt5-base' packages/official.txt && grep -Fxq 'qt5-declarative' packages/official.txt &&
   grep -Fxq 'qt5-base' packages/required.txt && grep -Fxq 'qt5-declarative' packages/required.txt &&
   grep -Fxq 'qt6-base' packages/official.txt && grep -Fxq 'qt6-declarative' packages/official.txt &&
   grep -Fxq 'qt6-base' packages/required.txt && grep -Fxq 'qt6-declarative' packages/required.txt &&
   grep -Fq 'import QtQuick 2.0' payload/usr/share/sddm/themes/night-city-blackwall/Main.qml &&
   grep -Fq 'import SddmComponents 2.0' payload/usr/share/sddm/themes/night-city-blackwall/Main.qml; then
    pass 'SDDM Qt5 and Qt6 runtime packages are explicit installation requirements'
else
    bad 'SDDM Qt5/Qt6 package requirements or theme imports'
fi

if [[ -x tests/bashrc-integration-test.sh ]] && bash -n tests/bashrc-integration-test.sh && tests/bashrc-integration-test.sh; then
    pass 'Managed Bash integration tests'
else
    bad 'Managed Bash integration tests'
fi

# Regression checks for keyboard effects, Waybar, Wofi, neochange, and SDDM paths.
if [[ -f payload/home/.local/bin/cyberpunk-effects ]] &&
   bash -n payload/home/.local/bin/cyberpunk-effects &&
   ! [[ -e payload/home/.local/bin/backblur ]] &&
   grep -Fq 'hl.config' payload/home/.local/bin/cyberpunk-effects &&
   grep -Fq 'SUPER + CTRL + up' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'SUPER + CTRL + down' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'SUPER + ALT + up' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'SUPER + ALT + down' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'effects.lua' payload/home/.config/hypr/hyprland.lua &&
   ! grep -Fq 'backblur.lua' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'size      = 3,' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'passes    = 1,' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'vibrancy  = 0.0,' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'include "/usr/share/nano/*.nanorc"' payload/home/.config/nano/nanorc &&
   grep -Fxq nano packages/official.txt && grep -Fxq nano packages/required.txt &&
   grep -Fq 'window#waybar' payload/home/.local/bin/cyberarch-blur-common &&
   grep -Fq 'opacity: ${opacity}' payload/home/.local/bin/cyberarch-blur-common &&
   grep -Fq 'match:namespace waybar' payload/home/.local/bin/cyberarch-blur-common &&
   grep -Fq 'border-top: 5px solid #FCEE0A' payload/home/.config/wofi/style.css &&
   grep -Fq 'without creating a backup' payload/home/.local/bin/neochange &&
   grep -Fq 'changwall()' scripts/bashrc-integration.sh &&
   [[ -f payload/usr/lib/sddm/sddm.conf.d/zz-cyberpunk.conf ]] &&
   grep -Fq 'Current=night-city-blackwall' payload/usr/lib/sddm/sddm.conf.d/zz-cyberpunk.conf &&
   grep -Fq 'sudo find "$SDDM_THEME" -type d -exec chmod 755' scripts/install.sh; then
    pass 'Keyboard effects, BackBlur removal, Nano highlighting, Waybar, Wofi, neochange, and SDDM safeguards'
else
    bad 'Keyboard effects, BackBlur removal, Nano highlighting, Waybar, Wofi, neochange, or SDDM safeguards'
fi

if [[ -x tests/blur-controls-test.sh ]] && bash -n tests/blur-controls-test.sh && tests/blur-controls-test.sh; then
    pass 'Percentage keyboard effects and runtime behavior tests'
else
    bad 'Percentage keyboard effects and runtime behavior tests'
fi

if [[ -x tests/neochange-test.sh ]] && bash -n tests/neochange-test.sh && tests/neochange-test.sh; then
    pass 'NeoChange artwork and active Neofetch configuration tests'
else
    bad 'NeoChange artwork and active Neofetch configuration tests'
fi


if [[ -f tests/rgb-glow-test.sh ]] && bash -n tests/rgb-glow-test.sh && bash tests/rgb-glow-test.sh; then
    pass 'Animated RGB window glow control tests'
else
    bad 'Animated RGB window glow control tests'
fi

if grep -Fq 'hl.on("config.reloaded"' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'cyberpunk-glow apply-saved' payload/home/.config/hypr/hyprland.lua; then
    pass 'Saved RGB glow preset is restored after every Hyprland config reload'
else
    bad 'RGB glow is not restored after Hyprland config reload'
fi

if grep -Fq 'sudo systemctl enable --now sddm.service' scripts/sddm-integration.sh &&
   grep -Fq 'sudo -v' scripts/sddm-integration.sh &&
   grep -Fq 'sudo systemctl daemon-reload' scripts/sddm-integration.sh &&
   grep -Fq 'fail '\''Automatic SDDM setup failed.'\''' scripts/install.sh; then
    pass 'Installer refreshes sudo/systemd and fails visibly if automatic SDDM setup fails'
else
    bad 'Automatic SDDM setup is not enforced and diagnosed by the installer'
fi

if grep -Fq 'glow = {' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'leaf = "shadowangle"' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'leaf = "glowangle"' payload/home/.config/hypr/hyprland.lua &&
   grep -Fq 'cyberpunk-glow toggle' payload/home/.config/hypr/hyprland.lua; then
    pass 'Hyprland RGB shadow/glow gradients, angle animations, and toggle binding'
else
    bad 'Hyprland RGB shadow/glow configuration'
fi

if [[ -x tests/sddm-choice-test.sh ]] && bash -n tests/sddm-choice-test.sh && tests/sddm-choice-test.sh; then
    pass 'SDDM opt-in choice tests'
else
    bad 'SDDM opt-in choice tests'
fi

if [[ -f tests/sddm-enable-test.sh ]] && bash -n tests/sddm-enable-test.sh && bash tests/sddm-enable-test.sh; then
    pass 'SDDM boot enablement and rollback tests'
else
    bad 'SDDM boot enablement and rollback tests'
fi

for doc in README.md docs/EFFECTS.md docs/RESTORE.md docs/BUILD-DEPENDENCIES.md docs/SECURITY-REVIEW.md docs/REVIEW-REPORT.md docs/DESIGN-SYSTEM.md; do
    if [[ -s "$doc" ]]; then
        pass "Documentation: $doc"
    else
        bad "Documentation missing: $doc"
    fi
done

if find . -type f \( -name '*.new' -o -name '*.new.reviewed' \) -print -quit | grep -q .; then
    bad 'Obsolete candidate installer files remain'
else
    pass 'No obsolete candidate installer files'
fi

if grep -Il $'\r' scripts/*.sh tests/*.sh payload/home/.local/bin/* payload/home/.local/share/cyberpunk-theme/**/*.sh docs/*.md README.md | grep -q .; then
    bad 'Windows line endings detected'
else
    pass 'No Windows line endings in scripts and documentation'
fi

if ((failed == 0)); then
    printf '\nFINAL RESULT: ALL STATIC CHECKS PASSED\n'
else
    printf '\nFINAL RESULT: STATIC CHECKS FAILED\n' >&2
    exit 1
fi
