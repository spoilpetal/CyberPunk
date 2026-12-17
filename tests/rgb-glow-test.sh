#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEMP_ROOT"' EXIT

export HOME="$TEMP_ROOT/home"
export XDG_STATE_HOME="$HOME/state"
export MOCK_LOG="$TEMP_ROOT/hyprctl.log"
mkdir -p "$HOME/bin" "$XDG_STATE_HOME"
cat > "$HOME/bin/hyprctl" <<'MOCK'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$MOCK_LOG"
[[ "$1" == eval ]]
MOCK
chmod 755 "$HOME/bin/hyprctl"
export PATH="$HOME/bin:$PATH"

GLOW="$PROJECT_DIR/payload/home/.local/bin/cyberpunk-glow"
bash -n "$GLOW"

"$GLOW" low >/dev/null
grep -Fq 'range = 14' "$MOCK_LOG" || { echo 'FAIL: low shadow range'; exit 1; }
grep -Fq 'range = 8' "$MOCK_LOG" || { echo 'FAIL: low inner glow range'; exit 1; }
grep -Fq 'rgba(FF003C66)' "$MOCK_LOG" || { echo 'FAIL: low RGB gradient'; exit 1; }
grep -Fq 'leaf = "shadowangle"' "$MOCK_LOG" || { echo 'FAIL: shadow angle animation'; exit 1; }
grep -Fq 'leaf = "glowangle"' "$MOCK_LOG" || { echo 'FAIL: glow angle animation'; exit 1; }
[[ "$("$GLOW" status)" == 'CyberPunk RGB glow: low' ]] || { echo 'FAIL: low status'; exit 1; }
echo 'PASS: low RGB glow preset and synchronized gradient animations'

"$GLOW" high >/dev/null
grep -Fq 'range = 42' "$MOCK_LOG" || { echo 'FAIL: high shadow range'; exit 1; }
grep -Fq 'rgba(FF003CAA)' "$MOCK_LOG" || { echo 'FAIL: high RGB alpha'; exit 1; }
echo 'PASS: high RGB glow preset'

"$GLOW" off >/dev/null
grep -Fq 'glow={enabled=false}' "$MOCK_LOG" || { echo 'FAIL: glow off'; exit 1; }
grep -Fq 'leaf="shadowangle",enabled=false' "$MOCK_LOG" || { echo 'FAIL: shadow animation off'; exit 1; }
grep -Fq 'leaf="glowangle",enabled=false' "$MOCK_LOG" || { echo 'FAIL: glow animation off'; exit 1; }
[[ "$("$GLOW" status)" == 'CyberPunk RGB glow: off' ]] || { echo 'FAIL: off status'; exit 1; }
echo 'PASS: off restores neutral shadow and stops RGB angle animations'

"$GLOW" toggle >/dev/null
[[ "$("$GLOW" status)" == 'CyberPunk RGB glow: medium' ]] || { echo 'FAIL: toggle on'; exit 1; }
"$GLOW" toggle >/dev/null
[[ "$("$GLOW" status)" == 'CyberPunk RGB glow: off' ]] || { echo 'FAIL: toggle off'; exit 1; }
echo 'PASS: persistent toggle behavior'

if "$GLOW" invalid >/dev/null 2>&1; then
    echo 'FAIL: invalid preset accepted'
    exit 1
fi
echo 'PASS: invalid preset rejected'
