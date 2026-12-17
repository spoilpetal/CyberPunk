# BackBlur

BackBlur controls Hyprland's active and inactive window opacity independently.

- `backblur 60%`: active-window opacity becomes 0.60.
- `backblur -active 80%`: explicit active-window setting.
- `backblur -inactive 50%`: inactive-window opacity becomes 0.50.
- `backblur status`: show saved settings.
- `backblur off`: restore both values to 1.00.

Percentages map directly to opacity (0.00 transparent, 1.00 opaque), with up to two decimal places.

## Persistence

Updates are applied with the Hyprland Lua configuration API through `hyprctl eval`. The command checks for an `ok` response and will not claim success if Hyprland rejects the update.

Settings are stored in `~/.local/state/cyberpunk/backblur.state` and generated as `~/.config/hypr/backblur.lua`. The main Hyprland Lua config loads that managed file when present. BackBlur does not rewrite the user's main config.

## Rendering limitations

Hyprland's active/inactive opacity controls apply to the complete window surface, including foreground text, icons, and controls. They do not provide semantic background-only opacity for arbitrary applications. Kitty can preserve opaque terminal text because Kitty itself exposes a separate transparent terminal background.

A compositor plugin can intercept render stages, but it cannot infer foreground/background semantics from one opaque client surface. A plugin that merely changes the same surface alpha would reproduce whole-window opacity, not solve background-only transparency. This build therefore uses the native system-level controls for broad compatibility and documents the actual effect rather than shipping a misleading universal plugin.
