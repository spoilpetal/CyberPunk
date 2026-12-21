#!/usr/bin/env bash

# Interactive SDDM setup. The default Yes choice enables SDDM at boot and starts it now.
cyber_sddm_prompt_boot_enable() {
    local answer
    if ! read -r -p 'Enable and start SDDM? [Y/n]: ' answer; then
        printf 'No answer received for the SDDM choice.\n' >&2
        return 1
    fi
    case "${answer,,}" in
        y|yes|'') CYBER_SDDM_BOOT_ENABLE=1 ;;
        n|no) CYBER_SDDM_BOOT_ENABLE=0 ;;
        *) printf 'Invalid SDDM choice. Enter y/yes or n/no. No changes made.\n' >&2; return 1 ;;
    esac
}

cyber_sddm_enable_at_boot() {
    local current_dm previous_target final_target enabled_state active_state final_dm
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

    # Package installation can outlast sudo's credential timestamp.
    # Refresh authorization and systemd's unit cache immediately before setup.
    sudo -v || {
        printf 'Could not refresh sudo authorization for SDDM setup.\n' >&2
        return 1
    }
    sudo systemctl daemon-reload || {
        printf 'systemd could not reload its unit definitions.\n' >&2
        return 1
    }

    if [[ "$previous_target" != graphical.target ]]; then
        sudo systemctl set-default graphical.target || {
            printf 'Could not set graphical.target. SDDM was not enabled.\n' >&2
            return 1
        }
    fi

    # Enable boot startup and start the greeter in one explicit systemd action.
    if ! sudo systemctl enable --now sddm.service; then
        printf 'systemctl could not enable and start sddm.service. Recent diagnostics follow.\n' >&2
        sudo systemctl --no-pager --full status sddm.service >&2 || true
        sudo journalctl -b -u sddm.service --no-pager -n 30 >&2 || true
        if [[ "$previous_target" != graphical.target ]]; then
            sudo systemctl set-default "$previous_target" ||
                printf 'WARNING: could not restore previous default target %s.\n' "$previous_target" >&2
        fi
        return 1
    fi

    final_target="$(systemctl get-default 2>/dev/null || true)"
    enabled_state="$(systemctl is-enabled sddm.service 2>/dev/null || true)"
    active_state="$(systemctl is-active sddm.service 2>/dev/null || true)"
    final_dm="$(readlink -f /etc/systemd/system/display-manager.service 2>/dev/null || true)"

    if [[ "$final_target" != graphical.target ||
          "$enabled_state" != enabled ||
          "$active_state" != active ||
          "$final_dm" != "$sddm_unit" ]]; then
        printf 'SDDM setup did not pass verification. Observed state and diagnostics follow.\n' >&2
        printf '  Default target: %s (expected graphical.target)\n' "${final_target:-unknown}" >&2
        printf '  sddm.service enabled state: %s (expected enabled)\n' "${enabled_state:-unknown}" >&2
        printf '  sddm.service active state: %s (expected active)\n' "${active_state:-unknown}" >&2
        printf '  display-manager.service: %s (expected %s)\n' "${final_dm:-missing}" "$sddm_unit" >&2
        sudo systemctl --no-pager --full status sddm.service >&2 || true
        sudo journalctl -b -u sddm.service --no-pager -n 30 >&2 || true
        if [[ "$previous_target" != graphical.target ]]; then
            sudo systemctl set-default "$previous_target" ||
                printf 'WARNING: could not restore previous default target %s.\n' "$previous_target" >&2
        fi
        return 1
    fi

    printf 'Verified: graphical.target is default; SDDM is enabled and active.\n'
}

# Apply the choice captured before package installation. Keeping this decision
# in one function makes the prompt-to-systemd path directly testable.
cyber_sddm_apply_boot_choice() {
    case "${CYBER_SDDM_BOOT_ENABLE:-}" in
        1)
            printf 'SDDM choice: enabling at boot and starting the greeter now.\\n'
            cyber_sddm_enable_at_boot
            ;;
        0)
            printf 'SDDM boot enablement was declined; its current service state was left unchanged.\\n'
            ;;
        *)
            printf 'SDDM choice is missing or invalid; refusing to guess.\\n' >&2
            return 1
            ;;
    esac
}
