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
    local current_dm previous_target
    current_dm="$(readlink -f /etc/systemd/system/display-manager.service 2>/dev/null || true)"
    if [[ -n "$current_dm" && "$current_dm" != "/usr/lib/systemd/system/sddm.service" ]]; then
        printf 'Another display manager is selected (%s). Refusing to enable SDDM over it.\n' "$current_dm" >&2
        return 1
    fi

    previous_target="$(systemctl get-default 2>/dev/null || true)"
    [[ "$previous_target" =~ ^[A-Za-z0-9_.@-]+\.target$ ]] || {
        printf 'Could not determine the current systemd default target. No changes made.\n' >&2
        return 1
    }

    if [[ "$previous_target" != graphical.target ]]; then
        sudo systemctl set-default graphical.target || return 1
    fi
    if ! sudo systemctl enable sddm.service; then
        if [[ "$previous_target" != graphical.target ]]; then
            sudo systemctl set-default "$previous_target" || printf 'WARNING: could not restore previous default target %s.\n' "$previous_target" >&2
        fi
        return 1
    fi
}
