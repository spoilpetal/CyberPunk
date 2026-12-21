#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$PROJECT_DIR/scripts/sddm-integration.sh"
fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }
pass() { printf 'PASS: %s\n' "$1"; }
if printf 'yes\n' | { cyber_sddm_prompt_boot_enable; [[ "$CYBER_SDDM_BOOT_ENABLE" == 1 ]]; }; then pass 'SDDM yes choice requests enable-and-start'; else fail 'SDDM yes choice'; fi
if printf 'n\n' | { cyber_sddm_prompt_boot_enable; [[ "$CYBER_SDDM_BOOT_ENABLE" == 0 ]]; }; then pass 'SDDM no choice leaves service unchanged'; else fail 'SDDM no choice'; fi
if printf '\n' | { cyber_sddm_prompt_boot_enable; [[ "$CYBER_SDDM_BOOT_ENABLE" == 1 ]]; }; then pass 'SDDM empty choice defaults to Yes'; else fail 'SDDM empty choice'; fi
if printf 'maybe\n' | cyber_sddm_prompt_boot_enable >/dev/null 2>&1; then fail 'Invalid SDDM choice was accepted'; else pass 'Invalid SDDM choice is rejected'; fi
grep -Fq 'sudo systemctl set-default graphical.target' "$PROJECT_DIR/scripts/sddm-integration.sh" || fail 'Graphical boot target is not configured'
grep -Fq 'sudo systemctl enable --now sddm.service' "$PROJECT_DIR/scripts/sddm-integration.sh" || fail 'SDDM enable-and-start action is missing'
grep -Fq 'systemctl set-default "$previous_target"' "$PROJECT_DIR/scripts/sddm-integration.sh" || fail 'Previous target rollback is missing'
pass 'SDDM opt-in configures graphical boot and enables/starts SDDM automatically'
grep -Fqx 'Current=night-city-blackwall' "$PROJECT_DIR/payload/usr/lib/sddm/sddm.conf.d/zz-cyberpunk.conf" || fail 'SDDM theme selection config is missing or incorrect'
pass 'SDDM theme is explicitly selected in the installed SDDM config'

grep -Fq 'cyber_sddm_apply_boot_choice' "$PROJECT_DIR/scripts/install.sh" || fail 'Installer does not apply the captured SDDM choice after deployment'
pass 'Installer is wired to apply the captured SDDM choice after deployment'

# The activation step must run after deployment/cleanup and before success is reported.
deploy_line="$(grep -nFx 'DEPLOY_STARTED=0' "$PROJECT_DIR/scripts/install.sh" | tail -1 | cut -d: -f1)"
sddm_line="$(grep -nFx 'cyber_sddm_apply_boot_choice ||' "$PROJECT_DIR/scripts/install.sh" | cut -d: -f1)"
success_line="$(grep -nFx "printf '\\nInstallation finished successfully.\\n'" "$PROJECT_DIR/scripts/install.sh" | cut -d: -f1)"
[[ -n "$deploy_line" && -n "$sddm_line" && -n "$success_line" ]] || fail 'Installer finalization sequence is incomplete'
(( deploy_line < sddm_line && sddm_line < success_line )) || fail 'SDDM is not applied after deployment and before installation success'
grep -Fq 'Final installation step: applying the SDDM choice now...' "$PROJECT_DIR/scripts/install.sh" || fail 'Immediate post-install SDDM activation message is missing'
pass 'Installer applies and verifies the SDDM choice after deployment, before reporting success'
