#!/usr/bin/env bash
set -euo pipefail

SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$HOME/.config/neofetch"
CONFIG="$TARGET_DIR/cyberpunk-image.conf"
IMAGE="$TARGET_DIR/cyber_neo.jpg"
LOCAL_BIN="$HOME/.local/bin"
BASHRC="$HOME/.bashrc"
BACKUP_DIR="$TARGET_DIR/backups/$(date +%Y%m%d-%H%M%S)"

echo "CYBERPUNK // NEOFETCH INSTALLER"
echo

for command in neofetch chafa magick; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "ERROR: $command is not installed."
        exit 1
    fi
done

for file in cyberpunk-image.conf cyber_neo.jpg neochange; do
    if [[ ! -f "$SOURCE_DIR/$file" ]]; then
        echo "ERROR: Required project file missing: $file"
        exit 1
    fi
done

mkdir -p "$TARGET_DIR" "$LOCAL_BIN"

# Back up and update the Cyberpunk configuration.
if [[ -e "$CONFIG" ]]; then
    mkdir -p "$BACKUP_DIR"
    cp -a "$CONFIG" "$BACKUP_DIR/"
    echo "Existing configuration backed up."
fi

install -m 644 "$SOURCE_DIR/cyberpunk-image.conf" "$CONFIG"

# Preserve the user's selected image.
if [[ ! -e "$IMAGE" ]]; then
    install -m 644 "$SOURCE_DIR/cyber_neo.jpg" "$IMAGE"
    echo "Bundled default image installed."
else
    echo "Existing image preserved: $IMAGE"
fi

# Install the image switcher.
install -m 755 "$SOURCE_DIR/neochange" "$LOCAL_BIN/neochange"
echo "neochange installed: $LOCAL_BIN/neochange"

# Add shell integration without overwriting existing user functions.
if [[ -f "$BASHRC" ]]; then
    needs_bashrc_update=0

    if ! grep -Eq '^[[:space:]]*alias[[:space:]]+neofetch=|^[[:space:]]*neofetch[[:space:]]*\(\)' "$BASHRC"; then
        needs_bashrc_update=1
    fi

    if ! grep -Fq '# CYBERPUNK NEOFETCH IMAGE SWITCHER' "$BASHRC" &&
       ! grep -Eq '^[[:space:]]*neochange[[:space:]]*\(\)' "$BASHRC"; then
        needs_bashrc_update=1
    fi

    if (( needs_bashrc_update )); then
        mkdir -p "$BACKUP_DIR"
        cp -a "$BASHRC" "$BACKUP_DIR/"
        echo "Existing .bashrc backed up."

        if ! grep -Eq '^[[:space:]]*alias[[:space:]]+neofetch=|^[[:space:]]*neofetch[[:space:]]*\(\)' "$BASHRC"; then
            cat >> "$BASHRC" <<'ALIAS'

# CYBERPUNK NEOFETCH
alias neofetch='command neofetch --config "$HOME/.config/neofetch/cyberpunk-image.conf"'
ALIAS
            echo "Neofetch alias added."
        fi

        if ! grep -Fq '# CYBERPUNK NEOFETCH IMAGE SWITCHER' "$BASHRC" &&
           ! grep -Eq '^[[:space:]]*neochange[[:space:]]*\(\)' "$BASHRC"; then
            cat >> "$BASHRC" <<'SWITCHER'

# CYBERPUNK NEOFETCH IMAGE SWITCHER
neochange() {
    "$HOME/.local/bin/neochange" "$@"
}
SWITCHER
            echo "neochange function added."
        fi
    else
        echo "Existing .bashrc integration preserved."
    fi
else
    echo "WARNING: .bashrc not found; shell integration was not added."
fi

echo
echo "SUCCESS: Cyberpunk Neofetch installed."
echo "Configuration: $CONFIG"
echo "Image:         $IMAGE"
echo "Image switcher: $LOCAL_BIN/neochange"

if [[ -d "$BACKUP_DIR" ]]; then
    echo "Backups:       $BACKUP_DIR"
fi

echo
echo "Open a new terminal, then run: neofetch"
echo "Change artwork with: neochange /path/to/image"
