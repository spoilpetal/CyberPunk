# Keyboard blur and opacity controls

CyberPunk uses four Hyprland shortcuts:

| Shortcut | Action |
|---|---|
| `SUPER + CTRL + ↑` | Increase compositor blur by 5% |
| `SUPER + CTRL + ↓` | Decrease compositor blur by 5% |
| `SUPER + ALT + ↑` | Increase active and inactive window opacity by 5% |
| `SUPER + ALT + ↓` | Decrease active and inactive window opacity by 5% |

Values are clamped to 0–100%. Blur percentage maps to a Hyprland blur size from 0–20, with one pass and zero vibrancy. The shipped size 3 corresponds to 15%. At 0%, blur is disabled. Opacity is expressed as opacity, not transparency: 0% is fully transparent and 100% is fully opaque.

The shortcuts call the internal `cyberpunk-effects` helper. Runtime updates use `hyprctl eval` and persist in `~/.local/state/cyberpunk/effects.state`; the generated Lua override is `~/.config/hypr/effects.lua`. The main Hyprland config loads that file when present.

Opacity affects the complete window surface, including foreground text, icons, and controls. Hyprland's compositor blur samples content behind eligible translucent surfaces; it cannot semantically distinguish foreground and background pixels inside an arbitrary opaque application.

The old standalone `backblur` command is removed. `wayblur` remains the Waybar-specific helper, and `uniblur` applies a common opacity to windows and Waybar.
