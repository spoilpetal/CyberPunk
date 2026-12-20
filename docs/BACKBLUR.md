# BackBlur

BackBlur's base Hyprland decoration blur uses the user's verified settings:

```lua
blur = {
    enabled  = true,
    size     = 3,
    passes   = 1,
    vibrancy = 0.0,
},
```

This keeps the compositor blur focused on the background behind translucent surfaces, with no added vibrancy. The setting is applied in the shipped `hyprland.lua` configuration and remains independent of the opacity controls below.

## Window opacity controls

- `backblur 60%`: active-window opacity becomes 0.60.
- `backblur -active 80%`: explicit active-window setting.
- `backblur -inactive 50%`: explicit inactive-window setting.
- `backblur status`: show saved settings.
- `backblur off`: restore both values to 1.00.

Percentages map directly to opacity (0.00 transparent, 1.00 opaque), with up to two decimal places. **These opacity commands still affect the complete window surface**, including foreground text, icons, and controls. They are separate from the background blur settings above.

## Persistence

Opacity updates are applied with the Hyprland Lua configuration API through `hyprctl eval`. The command checks for an `ok` response and will not claim success if Hyprland rejects the update.

Settings are stored in `~/.local/state/cyberpunk/backblur.state` and generated as `~/.config/hypr/backblur.lua`. The main Hyprland Lua config loads that managed file when present. BackBlur does not rewrite the user's main config.

## Rendering notes

Hyprland's blur effect samples and blurs content behind eligible translucent window surfaces; it does not semantically identify foreground and background pixels inside an arbitrary opaque application. The user's tested blur values are therefore the default compositor treatment, while application-specific background transparency remains dependent on each app's own surface/alpha support.
