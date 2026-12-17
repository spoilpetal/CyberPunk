#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEMP_ROOT"' EXIT
TEST_HOME="$TEMP_ROOT/home"
MOCK_BIN="$TEMP_ROOT/bin"
mkdir -p "$TEST_HOME/.config/neofetch" "$MOCK_BIN"
export HOME="$TEST_HOME" PATH="$MOCK_BIN:$PATH"
cat > "$MOCK_BIN/magick" <<'MOCK'
#!/usr/bin/env bash
set -Eeuo pipefail
if [[ "$1" == identify ]]; then [[ -s "$2" ]]; else input="$1"; output="${@: -1}"; cp -- "$input" "$output"; fi
MOCK
printf '#!/usr/bin/env bash\nexit 0\n' > "$MOCK_BIN/chafa"
chmod 755 "$MOCK_BIN/magick" "$MOCK_BIN/chafa"
cat > "$TEST_HOME/.config/neofetch/config.conf" <<'EOF'
image_backend="ascii"
image_source="auto"
print_info() { info title; }
EOF
printf 'test-image-data\n' > "$TEST_HOME/input.png"
install -m 755 "$PROJECT_DIR/payload/home/.local/bin/neochange" "$MOCK_BIN/neochange"
"$MOCK_BIN/neochange" "$TEST_HOME/input.png" >/dev/null
grep -Fxq 'image_backend="chafa"' "$TEST_HOME/.config/neofetch/config.conf" || { echo 'FAIL: backend not set'; exit 1; }
grep -Fxq 'image_source="$HOME/.config/neofetch/night-city.png"' "$TEST_HOME/.config/neofetch/config.conf" || { echo 'FAIL: active image source not set'; exit 1; }
cmp -s "$TEST_HOME/input.png" "$TEST_HOME/.config/neofetch/night-city.png" || { echo 'FAIL: artwork not installed'; exit 1; }
[[ "$(find "$TEST_HOME" -type f -name '*.bak*' | wc -l)" -eq 0 ]] || { echo 'FAIL: unexpected backup'; exit 1; }
echo 'PASS: NeoChange updates artwork and active Neofetch config'
