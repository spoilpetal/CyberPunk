#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$PROJECT_DIR/scripts/sddm-integration.sh"

tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/state"
export MOCK_STATE="$tmp/state"
export CYBER_SDDM_DISPLAY_MANAGER_ALIAS="$tmp/display-manager.service"
export PATH="$tmp/bin:$PATH"

cat > "$tmp/bin/sudo" <<'MOCK'
#!/usr/bin/env bash
if [[ "${1:-}" == -v ]]; then
    : > "$MOCK_STATE/sudo-refreshed"
    exit 0
fi
if [[ "${1:-}" == rm && "${2:-}" == -f && "${4:-}" == /etc/systemd/system/display-manager.service ]]; then
    : > "$MOCK_STATE/alias-removed"
    exit 0
fi
exec "$@"
MOCK

cat > "$tmp/bin/systemctl" <<'MOCK'
#!/usr/bin/env bash
set -eu
case "$1" in
    daemon-reload) : > "$MOCK_STATE/daemon-reloaded" ;;
    get-default) cat "$MOCK_STATE/default" ;;
    show)
        [[ "${MOCK_OTHER_DM:-0}" == 1 ]] || exit 1
        case "$2" in
            --property=Id) printf 'gdm.service\\n' ;;
            --property=FragmentPath) printf '/usr/lib/systemd/system/gdm.service\\n' ;;
            *) exit 2 ;;
        esac
        ;;
    set-default) printf '%s\n' "$2" > "$MOCK_STATE/default" ;;
    disable)
        [[ "$2" == --now && "$3" == gdm.service ]] || exit 2
        : > "$MOCK_STATE/old-disabled"
        ;;
    enable)
        if [[ "$2" == --now && "$3" == gdm.service ]]; then
            : > "$MOCK_STATE/old-restored"
            rm -f "$MOCK_STATE/old-disabled" "$MOCK_STATE/alias-removed"
            exit 0
        fi
        [[ "$2" == --force && "$3" == --now && "$4" == sddm.service ]] || exit 2
        [[ "${FAIL_ENABLE:-0}" != 1 ]] || exit 1
        printf 'enabled\n' > "$MOCK_STATE/enabled"
        printf 'active\n' > "$MOCK_STATE/active"
        [[ "${MOCK_NO_ALIAS:-0}" == 1 ]] || printf 'sddm\n' > "$MOCK_STATE/alias"
        ;;
    is-enabled)
        [[ -f "$MOCK_STATE/enabled" ]] || exit 1
        cat "$MOCK_STATE/enabled"
        ;;
    is-active)
        [[ -f "$MOCK_STATE/active" ]] || exit 1
        cat "$MOCK_STATE/active"
        ;;
    *) exit 2 ;;
esac
MOCK

cat > "$tmp/bin/journalctl" <<'MOCK'
#!/usr/bin/env bash
exit 0
MOCK

cat > "$tmp/bin/readlink" <<'MOCK'
#!/usr/bin/env bash
if [[ "${MOCK_OTHER_DM:-0}" == 1 && ! -f "$MOCK_STATE/alias-removed" ]]; then
    printf '%s\n' /usr/lib/systemd/system/gdm.service
elif [[ -f "$MOCK_STATE/alias" ]]; then
    printf '%s\n' /usr/lib/systemd/system/sddm.service
fi
MOCK

chmod +x "$tmp/bin/sudo" "$tmp/bin/systemctl" "$tmp/bin/readlink" "$tmp/bin/journalctl"
fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }
pass() { printf 'PASS: %s\n' "$1"; }
reset_state() {
    rm -f "$MOCK_STATE/enabled" "$MOCK_STATE/active" "$MOCK_STATE/alias" "$MOCK_STATE/sudo-refreshed" "$MOCK_STATE/daemon-reloaded" "$MOCK_STATE/old-disabled" "$MOCK_STATE/old-restored" "$MOCK_STATE/alias-removed" "$CYBER_SDDM_DISPLAY_MANAGER_ALIAS"
    if [[ "${MOCK_OTHER_DM:-0}" == 1 ]]; then ln -s /usr/lib/systemd/system/gdm.service "$CYBER_SDDM_DISPLAY_MANAGER_ALIAS"; fi
    printf '%s\n' multi-user.target > "$MOCK_STATE/default"
    unset FAIL_ENABLE MOCK_NO_ALIAS MOCK_OTHER_DM
}

reset_state
cyber_sddm_enable_at_boot >/dev/null || fail 'SDDM enable/start should succeed'
[[ "$(cat "$MOCK_STATE/default")" == graphical.target ]] || fail 'Default target was not changed to graphical.target'
[[ "$(cat "$MOCK_STATE/enabled")" == enabled ]] || fail 'SDDM unit was not enabled'
[[ "$(cat "$MOCK_STATE/active")" == active ]] || fail 'SDDM was not started'
[[ -f "$MOCK_STATE/sudo-refreshed" ]] || fail 'Sudo authorization was not refreshed before SDDM setup'
[[ -f "$MOCK_STATE/daemon-reloaded" ]] || fail 'systemd unit definitions were not reloaded before SDDM setup'
pass 'Enable --now verifies graphical target, enabled and active unit, and display-manager alias; sudo and unit cache are refreshed'

reset_state
if FAIL_ENABLE=1 cyber_sddm_enable_at_boot >/dev/null 2>&1; then
    fail 'Failed systemctl enable --now was reported as success'
fi
[[ "$(cat "$MOCK_STATE/default")" == multi-user.target ]] || fail 'Default target was not rolled back after enable/start failure'
pass 'Failed enable/start restores the previous default target'

reset_state
if MOCK_NO_ALIAS=1 cyber_sddm_enable_at_boot >/dev/null 2>&1; then
    fail 'Missing display-manager alias was reported as success'
fi
[[ "$(cat "$MOCK_STATE/default")" == multi-user.target ]] || fail 'Default target was not rolled back after verification failure'
pass 'Missing display-manager alias fails verification and restores the previous target'

reset_state
MOCK_OTHER_DM=1
ln -s /usr/lib/systemd/system/gdm.service "$CYBER_SDDM_DISPLAY_MANAGER_ALIAS"
cyber_sddm_enable_at_boot >/dev/null || fail 'Existing display manager should be switched to SDDM'
[[ -f "$MOCK_STATE/old-disabled" ]] || fail 'Previous display manager was not stopped and disabled'
[[ -f "$MOCK_STATE/alias-removed" ]] || fail 'Stale display-manager alias was not explicitly removed'
[[ "$(cat "$MOCK_STATE/enabled")" == enabled ]] || fail 'SDDM was not enabled after switching display managers'
[[ "$(cat "$MOCK_STATE/active")" == active ]] || fail 'SDDM was not started after switching display managers'
pass 'Existing GDM is stopped/disabled before SDDM is enabled and started'

reset_state
MOCK_OTHER_DM=1
ln -s /usr/lib/systemd/system/gdm.service "$CYBER_SDDM_DISPLAY_MANAGER_ALIAS"
if FAIL_ENABLE=1 cyber_sddm_enable_at_boot >/dev/null 2>&1; then
    fail 'Failed SDDM activation should report failure when replacing GDM'
fi
[[ -f "$MOCK_STATE/old-restored" ]] || fail 'Previous display manager was not restored after SDDM activation failed'
[[ "$(cat "$MOCK_STATE/default")" == multi-user.target ]] || fail 'Default target was not restored after failed display-manager switch'
pass 'Previous display manager and default target are restored if SDDM activation fails'


printf '\n' | cyber_sddm_prompt_boot_enable >/dev/null 2>&1 || fail 'Default SDDM prompt should be accepted'
[[ "$CYBER_SDDM_BOOT_ENABLE" == 1 ]] || fail 'Pressing Enter should enable SDDM by default'
printf 'n\n' | cyber_sddm_prompt_boot_enable >/dev/null 2>&1 || fail 'Declining SDDM should be accepted'
[[ "$CYBER_SDDM_BOOT_ENABLE" == 0 ]] || fail 'Answering n should leave SDDM disabled'
pass 'SDDM prompt enables by default and still supports an explicit opt-out'

reset_state
printf 'y\n' | cyber_sddm_prompt_boot_enable >/dev/null 2>&1 || fail 'Explicit yes choice should be accepted'
cyber_sddm_apply_boot_choice >/dev/null || fail 'Explicit yes choice was not applied'
[[ "$(cat "$MOCK_STATE/enabled")" == enabled ]] || fail 'Applying yes did not enable SDDM'
[[ "$(cat "$MOCK_STATE/active")" == active ]] || fail 'Applying yes did not start SDDM'
pass 'Explicit y choice flows through to systemctl enable --now'

reset_state
printf 'n\n' | cyber_sddm_prompt_boot_enable >/dev/null 2>&1 || fail 'Explicit no choice should be accepted'
cyber_sddm_apply_boot_choice >/dev/null || fail 'Explicit no choice was not accepted'
[[ ! -e "$MOCK_STATE/enabled" && ! -e "$MOCK_STATE/active" ]] || fail 'Declining SDDM changed service state'
pass 'Explicit n choice leaves SDDM service state unchanged'

reset_state
unset CYBER_SDDM_BOOT_ENABLE
if cyber_sddm_apply_boot_choice >/dev/null 2>&1; then
    fail 'Missing SDDM choice was silently treated as a valid choice'
fi
pass 'Missing SDDM choice fails closed'
