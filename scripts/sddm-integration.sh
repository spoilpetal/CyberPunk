#!/usr/bin/env bash

# Interactive, opt-in SDDM boot enablement. Never starts SDDM in the current session.
cyber_sddm_prompt_boot_enable() {
    local answer
    if ! read -r -p 'Enable SDDM at boot? [y/N]: ' answer; then
        printf 'No answer received for the SDDM choice.\n' >&2
        return 1
    fi
    case "${answer,,}" in
        y|yes) CYBER_SDDM_BOOT_ENABLE=1 ;;
        n|no|'') CYBER_SDDM_BOOT_ENABLE=0 ;;
        *) printf 'Invalid SDDM choice. Enter y/yes or n/no. No changes made.\n' >&2; return 1 ;;
    esac
}

cyber_sddm_enable_at_boot() {
    local current_dm previous_target final_target enabled_state final_dm
    local sddm_unit="/usr/lib/systemd/system/sddm.service"

    current_dm="$(readlink -f /etc/systemd/system/display-manager.service 2>/dev/null || true)"
    if [[ -n "$current_dm" && "$current_dm" != "$sddm_unit" ]]; then
        printf 'Another display manager is selected (%s). Refusing to enable SDDM over it.\n' "$current_dm" >&2
        return 1
    fi

    previous_target="$(systemctl get-default 2>/dev/null || true)"
    [[ "$previous_target" =~ ^[A-Za-z0-9_.@-]+\.target$ ]] || {
        printf 'Could not determine the current systemd default target. No changes made.\n' >&2
        return 1
    }

    if [[ "$previous_target" != graphical.target ]]; then
        sudo systemctl set-default graphical.target || {
            printf 'Could not set graphical.target. SDDM was not enabled.\n' >&2
            return 1
        }
    fi

    if ! sudo systemctl enable sddm.service; then
        printf 'systemctl could not enable sddm.service.\n' >&2
        if [[ "$previous_target" != graphical.target ]]; then
            sudo systemctl set-default "$previous_target" ||
                printf 'WARNING: could not restore previous default target %s.\n' "$previous_target" >&2
        fi
        return 1
    fi

    # Do not trust the enable command's exit status alone. Confirm the actual
    # boot target, unit enablement, and display-manager alias before reporting success.
    final_target="$(systemctl get-default 2>/dev/null || true)"
    enabled_state="$(systemctl is-enabled sddm.service 2>/dev/null || true)"
    final_dm="$(readlink -f /etc/systemd/system/display-manager.service 2>/dev/null || true)"

    if [[ "$final_target" != graphical.target ||
          "$enabled_state" != enabled ||
          "$final_dm" != "$sddm_unit" ]]; then
        printf 'SDDM boot setup did not pass verification.\n' >&2
        printf '  Default target: %s (expected graphical.target)\n' "${final_target:-unknown}" >&2
        printf '  sddm.service: %s (expected enabled)\n' "${enabled_state:-unknown}" >&2
        printf '  display-manager.service: %s (expected %s)\n' "${final_dm:-missing}" "$sddm_unit" >&2
        if [[ "$previous_target" != graphical.target ]]; then
            sudo systemctl set-default "$previous_target" ||
                printf 'WARNING: could not restore previous default target %s.\n' "$previous_target" >&2
        fi
        return 1
    fi

    printf 'Verified: graphical.target is default and sddm.service is enabled.\n'
}
