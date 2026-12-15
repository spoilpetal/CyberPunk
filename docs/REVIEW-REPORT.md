# Build and Validation Review

This rebuilt installer uses the supplied repaired desktop archive and the separately
supplied main-machine configuration archive as its source material. The main-machine
Hyprland Lua configuration matches the staged payload byte-for-byte; the staged
Waybar/Wofi styles intentionally pin red/yellow/black accents rather than inheriting
those accent colors from wallpaper extraction.

## Included desktop payload

- Hyprland Lua configuration with animated red/yellow/cyan border-angle animation.
- Waybar and Wofi configurations with fixed CyberPunk red/yellow/black accents.
- Wallust templates retaining wallpaper-derived background and foreground colors.
- Wallpaper scripts that do not rewrite Hyprland's animated border colors.
- `neochange` replaces the Neofetch image without creating per-change backups.
- `backblur`, `wayblur`, and `uniblur` accept decimal percentages.
- `backblur` writes opacity to Hyprland's `decoration` category.
- `wayblur` sets opacity on the whole GTK Waybar window and enables Hyprland layer blur.
- SDDM theme selection fragment, theme metadata validation, and managed theme
  directory/file permission normalization.
- SDDM boot enablement remains opt-in; the helper refuses to enable SDDM over a
  different selected display manager.
- README includes a TTY recovery route for a greeter that produces a black screen.

## Static and isolated validation

- Bash syntax checks: passed for all staged shell scripts.
- Package manifest and bundled dependency SHA-256 checks: passed.
- Waybar JSON syntax: passed.
- Payload path, executable-mode, and ZIP content checks: passed.
- Recovery-state conflict tests: passed.
- Managed Bash integration tests: passed.
- SDDM opt-in and theme-selection tests: passed.
- Decimal percentage, range validation, Hyprland opacity target, whole-Waybar
  opacity CSS, and layer-blur mocked runtime tests: passed.

These checks do not replace booting the archive on the target machine. SDDM theme
rendering, Hyprland startup, compositor blur, and actual VM resource use remain
unverified on the user's 3 GB RAM / 20 GB disk / 2-core GNOME Boxes guest.
