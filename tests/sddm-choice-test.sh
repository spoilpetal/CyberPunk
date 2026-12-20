#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$PROJECT_DIR/scripts/sddm-integration.sh"
fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }
pass() { printf 'PASS: %s\n' "$1"; }
if printf 'yes\n' | { cyber_sddm_prompt_boot_enable; [[ "$CYBER_SDDM_BOOT_ENABLE" == 1 ]]; }; then pass 'SDDM yes choice requests boot enablement'; else fail 'SDDM yes choice'; fi
if printf 'n\n' | { cyber_sddm_prompt_boot_enable; [[ "$CYBER_SDDM_BOOT_ENABLE" == 0 ]]; }; then pass 'SDDM no choice leaves service unchanged'; else fail 'SDDM no choice'; fi
if printf '\n' | { cyber_sddm_prompt_boot_enable; [[ "$CYBER_SDDM_BOOT_ENABLE" == 0 ]]; }; then pass 'SDDM empty choice defaults to No'; else fail 'SDDM empty choice'; fi
if printf 'maybe\n' | cyber_sddm_prompt_boot_enable >/dev/null 2>&1; then fail 'Invalid SDDM choice was accepted'; else pass 'Invalid SDDM choice is rejected'; fi
grep -Fq 'sudo systemctl set-default graphical.target' "$PROJECT_DIR/scripts/sddm-integration.sh" || fail 'Graphical boot target is not configured'
grep -Fq 'sudo systemctl enable sddm.service' "$PROJECT_DIR/scripts/sddm-integration.sh" || fail 'SDDM enable action is missing'
grep -Fq 'systemctl set-default "$previous_target"' "$PROJECT_DIR/scripts/sddm-integration.sh" || fail 'Previous target rollback is missing'
if grep -Eq 'systemctl (start|restart|disable) sddm' "$PROJECT_DIR/scripts/sddm-integration.sh"; then fail 'SDDM helper unexpectedly starts, restarts, or disables the service'; fi
pass 'SDDM opt-in sets graphical boot target and enables future startup only'
grep -Fqx 'Current=night-city-blackwall' "$PROJECT_DIR/payload/usr/lib/sddm/sddm.conf.d/zz-cyberpunk.conf" || fail 'SDDM theme selection config is missing or incorrect'
pass 'SDDM theme is explicitly selected in the installed SDDM config'
