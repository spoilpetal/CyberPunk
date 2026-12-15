#!/usr/bin/env bash
set -Eeuo pipefail

SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR="$HOME/.local/share/cyberpunk-theme"
BIN_DIR="$HOME/.local/bin"
STATE_DIR="$HOME/.local/state/cyberpunk-theme"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$STATE_DIR/install-backups/$STAMP"
STAGING="${THEME_DIR}.staging.$$"
OLD_THEME="$BACKUP_DIR/previous-theme"

COMMANDS=(
    cyberarch-waybar-identity
    cyberarch-wallpaper
    cyberarch-random-wallpaper
)

cleanup() {
    rm -rf -- "$STAGING"
}
trap cleanup EXIT

echo "===== CYBERPUNK THEME INSTALLER ====="

for cmd in bash cp install mkdir mv realpath; do
    command -v "$cmd" >/dev/null 2>&1 || {
        echo "Missing required command: $cmd" >&2
        exit 1
    }
done

# Validate source before touching an existing installation.
for name in "${COMMANDS[@]}"; do
    [[ -f "$SOURCE_DIR/scripts/$name" ]] || {
        echo "Missing project script: scripts/$name" >&2
        exit 1
    }
done

[[ -d "$SOURCE_DIR/wallust" && -d "$SOURCE_DIR/waybar" &&
   -d "$SOURCE_DIR/kitty" && -d "$SOURCE_DIR/hypr" ]] || {
    echo "Project is incomplete; required component directories are missing." >&2
    exit 1
}

mkdir -p "$(dirname "$THEME_DIR")" "$BIN_DIR" "$STATE_DIR"
mkdir -p "$STAGING"

cp -a "$SOURCE_DIR/." "$STAGING/"

# Exclude development-only backup copies.
find "$STAGING" -type f \
    \( -name '*.pre-portability' -o -name '*.bak' \
    -o -name '*.backup' -o -name '*.backup-*' -o -name '*~' \) \
    -delete

# Keep the previous installed theme recoverable.
if [[ -e "$THEME_DIR" ]]; then
    mkdir -p "$BACKUP_DIR"
    mv -- "$THEME_DIR" "$OLD_THEME"
fi

if ! mv -- "$STAGING" "$THEME_DIR"; then
    if [[ -d "$OLD_THEME" && ! -e "$THEME_DIR" ]]; then
        mv -- "$OLD_THEME" "$THEME_DIR"
    fi
    echo "Could not activate new theme; previous installation restored." >&2
    exit 1
fi

# Back up and install helper commands.
for name in "${COMMANDS[@]}"; do
    target="$BIN_DIR/$name"
    if [[ -e "$target" || -L "$target" ]]; then
        mkdir -p "$BACKUP_DIR/commands"
        cp -a -- "$target" "$BACKUP_DIR/commands/"
    fi
    install -m 755 "$THEME_DIR/scripts/$name" "$target"
done

echo
echo "Theme installed: $THEME_DIR"
echo "Commands installed: $BIN_DIR"
[[ -d "$OLD_THEME" ]] && echo "Previous theme backup: $OLD_THEME"
[[ -d "$BACKUP_DIR/commands" ]] && echo "Command backups: $BACKUP_DIR/commands"
echo
echo "Existing desktop configuration files were not changed."
