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
    local current_dm previous_dm_unit='' previous_target final_target enabled_state active_state final_dm
    local sddm_unit="/usr/lib/systemd/system/sddm.service"
    local display_manager_alias="${CYBER_SDDM_DISPLAY_MANAGER_ALIAS:-/etc/systemd/system/display-manager.service}"

    # Inspect the alias itself before resolving it. A regular file, dangling
    # symlink, or custom target must never be mistaken for a packaged DM unit.
    if [[ -e "$display_manager_alias" || -L "$display_manager_alias" ]]; then
        if [[ ! -L "$display_manager_alias" ]]; then
            printf 'The display-manager entry exists but is not a symlink: %s; refusing an unsafe switch.\n' "$display_manager_alias" >&2
            return 1
        fi

        local previous_dm_id fragment_path
        previous_dm_id="$(systemctl show --property=Id --value display-manager.service 2>/dev/null || true)"
        fragment_path="$(systemctl show --property=FragmentPath --value display-manager.service 2>/dev/null || true)"

        if [[ ! "$previous_dm_id" =~ ^[A-Za-z0-9_.@-]+\.service$ || -z "$fragment_path" ]]; then
            printf 'Could not identify a valid systemd service behind %s (unit=%s, fragment=%s); refusing an unsafe switch.\n' \
                "$display_manager_alias" "\${previous_dm_id:-unknown}" "\${fragment_path:-unknown}" >&2
            return 1
        fi

        case "$fragment_path" in
            /usr/lib/systemd/system/*.service|/lib/systemd/system/*.service)
                previous_dm_unit="$previous_dm_id"
                current_dm="$fragment_path"
                ;;
            *)
                printf 'The selected display manager is not a packaged system service (unit=%s, fragment=%s); refusing an unsafe switch.\n' \
                    "$previous_dm_id" "$fragment_path" >&2
                return 1
                ;;
        esac

        if [[ "$previous_dm_unit" == sddm.service ]]; then
            previous_dm_unit=''
        else
            printf 'Switching display manager from %s to SDDM.\n' "$previous_dm_unit"
        fi
    fi

    previous_target="$(systemctl get-default 2>/dev/null || true)"
    [[ "$previous_target" =~ ^[A-Za-z0-9_.@-]+\.target$ ]] || {
        printf 'Could not determine the current systemd default target. No changes made.\n' >&2
        return 1
    }

    # Package installation can outlast sudo's credential timestamp.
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
            printf 'Could not set graphical.target. No display manager was switched.\n' >&2
            return 1
        }
    fi

    # The display-manager.service alias belongs to the currently enabled DM.
    # Disable and stop that unit first so systemd can assign the alias to SDDM.
    if [[ -n "$previous_dm_unit" ]]; then
        if ! sudo systemctl disable --now "$previous_dm_unit"; then
            printf 'Could not stop and disable %s; attempting to restore its previous state.\n' "$previous_dm_unit" >&2
            sudo systemctl enable --now "$previous_dm_unit" || true
            if [[ "$previous_target" != graphical.target ]]; then
                sudo systemctl set-default "$previous_target" || true
            fi
            return 1
        fi
    fi

    if [[ -n "$previous_dm_unit" ]]; then
        # Some display-manager packages leave the alias behind after disable.
        # Remove it only if it still resolves to the manager we just disabled.
        local alias_target
        alias_target="$(readlink -f "$display_manager_alias" 2>/dev/null || true)"
        if [[ "$alias_target" == "$current_dm" ]]; then
            if ! sudo rm -f -- "$display_manager_alias"; then
                printf 'Could not remove the stale display-manager alias (%s).\\n' "$display_manager_alias" >&2
                sudo systemctl enable --now "$previous_dm_unit" || true
                if [[ "$previous_target" != graphical.target ]]; then
                    sudo systemctl set-default "$previous_target" || true
                fi
                return 1
            fi
            sudo systemctl daemon-reload || {
                printf 'systemd could not reload after removing the old display-manager alias.\\n' >&2
                sudo systemctl enable --now "$previous_dm_unit" || true
                if [[ "$previous_target" != graphical.target ]]; then
                    sudo systemctl set-default "$previous_target" || true
                fi
                return 1
            }
        elif [[ -n "$alias_target" ]]; then
            printf 'The display-manager alias changed unexpectedly to %s; refusing to replace it.\\n' "$alias_target" >&2
            sudo systemctl enable --now "$previous_dm_unit" || true
            if [[ "$previous_target" != graphical.target ]]; then
                sudo systemctl set-default "$previous_target" || true
            fi
            return 1
        fi
    fi

    # Enable boot startup and start the greeter in one explicit systemd action.
    if ! sudo systemctl enable --force --now sddm.service; then
        printf 'systemctl could not enable and start sddm.service. Recent diagnostics follow.\n' >&2
        sudo systemctl --no-pager --full status sddm.service >&2 || true
        sudo journalctl -b -u sddm.service --no-pager -n 30 >&2 || true
        if [[ -n "$previous_dm_unit" ]]; then
            printf 'Restoring previous display manager: %s\n' "$previous_dm_unit" >&2
            sudo systemctl enable --now "$previous_dm_unit" || printf 'WARNING: could not restore %s.\n' "$previous_dm_unit" >&2
        fi
        if [[ "$previous_target" != graphical.target ]]; then
            sudo systemctl set-default "$previous_target" || printf 'WARNING: could not restore previous default target %s.\n' "$previous_target" >&2
        fi
        return 1
    fi

    final_target="$(systemctl get-default 2>/dev/null || true)"
    enabled_state="$(systemctl is-enabled sddm.service 2>/dev/null || true)"
    active_state="$(systemctl is-active sddm.service 2>/dev/null || true)"
    final_dm="$(readlink -f "$display_manager_alias" 2>/dev/null || true)"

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
        if [[ -n "$previous_dm_unit" ]]; then
            sudo systemctl disable --now sddm.service || true
            sudo systemctl enable --now "$previous_dm_unit" || printf 'WARNING: could not restore %s.\n' "$previous_dm_unit" >&2
        fi
        if [[ "$previous_target" != graphical.target ]]; then
            sudo systemctl set-default "$previous_target" || printf 'WARNING: could not restore previous default target %s.\n' "$previous_target" >&2
        fi
        return 1
    fi

    printf 'Verified: graphical.target is default; SDDM is enabled, active, and selected.\n'
}

# Apply the choice captured before package installation. Keeping this decision
# in one function makes the prompt-to-systemd path directly testable.
cyber_sddm_apply_boot_choice() {
    case "${CYBER_SDDM_BOOT_ENABLE:-}" in
        1)
            printf 'SDDM choice: enabling at boot and starting the greeter now.\n'
            cyber_sddm_enable_at_boot
            ;;
        0)
            printf 'SDDM boot enablement was declined; its current service state was left unchanged.\n'
            ;;
        *)
            printf 'SDDM choice is missing or invalid; refusing to guess.\n' >&2
            return 1
            ;;
    esac
}
