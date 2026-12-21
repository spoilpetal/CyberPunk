
<h1 align="center">CyberPunk <sub>Beta</sub></h1>

A curated Arch Linux desktop configuration installer that deploys the CyberPunk desktop environment and its associated tools.

**Status:** Beta Release

CyberPunk automates the setup of a customized desktop environment built around Hyprland, Waybar, Wofi, Dunst, Kitty, GTK themes, icons, cursors, wallpapers, XDG portals, and an SDDM login theme.

---

## ⚠️ Important Installation Notice

> **This installer is intended ONLY for a fresh Arch Linux installation.**

The recommended starting point is:

- A fresh Arch Linux installation using a pure TTY environment, or
- A fresh Arch Linux installation with a minimal Hyprland setup.

**Do not run this installer on an existing, customized desktop installation.**

The installer installs Hyprland and its associated desktop components, then deploys CyberPunk configuration files to their designated system and user locations. Existing files at those managed destinations may be replaced.

Although the installer creates backups of managed files, those backups do not make it suitable for preserving an existing customized desktop environment.

### Supported system

- Arch Linux x86_64.
- Fresh installation recommended.
- Other Arch-based distributions and derivatives have not been tested and are not officially supported.

This project is a desktop configuration installer, **not an operating system installer**. It does not partition disks, format drives, install a bootloader, or reinstall Arch Linux.

---

## Screenshots

The following screenshots show CyberPunk running on the developer's own Arch Linux system.

### SDDM Login Screen

![CyberPunk SDDM Login Screen](https://raw.githubusercontent.com/spoilpetal/Picture_Vault/main/CyberPunk/sddm_login.png)

### Main Desktop

![CyberPunk Main Desktop](https://raw.githubusercontent.com/spoilpetal/Picture_Vault/main/CyberPunk/main_desktop.png)

### Application Launcher

![Wofi Application Launcher](https://raw.githubusercontent.com/spoilpetal/Picture_Vault/main/CyberPunk/woffi-application_launcher.png)

### Terminal, neochange and Neofetch

![Terminal with neochange and Neofetch](https://raw.githubusercontent.com/spoilpetal/Picture_Vault/main/CyberPunk/terminal+neochange+neofetch.png)

### Dynamic Wallpaper and Waybar Theme

![Changewall dynamic wallpaper and Waybar theme](https://raw.githubusercontent.com/spoilpetal/Picture_Vault/main/CyberPunk/theme+waybar+colors_change_with_changewall.png)

Screenshots were captured using [CyberShot](https://github.com/zaynkhan100110/CyberShot).

---

## Features

- Automated Hyprland desktop environment setup.
- Waybar configuration and styling.
- Wofi application launcher.
- Dunst notification daemon configuration.
- Kitty terminal configuration.
- GTK themes, icons, and cursor themes.
- Wallpaper configuration.
- Dynamic wallpaper and Waybar color customization through `changewall`.
- Neofetch artwork customization through `neochange`.
- XDG desktop portal configuration.
- SDDM login screen theme deployment and explicit active-theme selection.
- Percentage-based Hyprland blur and opacity keyboard controls.
- Nano syntax highlighting.
- Package installation through Pacman.
- Managed file backups before deployment.
- Installation planning mode.
- Installation recovery support.
- Deployment and restoration tracking.

---

## Requirements

Before running the installer, make sure you have:

- A fresh Arch Linux x86_64 installation.
- A normal user account with `sudo` privileges.
- An active internet connection.
- Standard Arch Linux command-line utilities.
- Sufficient disk space for the desktop components and dependencies.

The included configuration targets Hyprland 0.55 or newer.

### Lightweight VM profile

The configuration is suitable for a small test VM when the guest has at least
2 CPU cores, 3 GB RAM, and 20 GB of virtual disk space. Keep the VM display
resolution modest, avoid running multiple browsers/heavy applications during
the first login, and choose No at the SDDM prompt if the Hyprland session has not yet been
verified. The installer does not create partitions or resize the virtual disk.

The package list is maintained in:

```text
packages/official.txt
```

Bundled dependencies are stored in:

```text
dist/dependencies/
```

The included XDG portal configuration covers GTK file chooser integration and Hyprland screenshot/screencast functionality.

---

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/spoilpetal/CyberPunk.git
cd CyberPunk
```

### 2. Verify the installation files

```bash
./scripts/verify.sh
```

### 3. Review the installation plan

The installer uses planning mode by default. This does not apply system changes.

```bash
./scripts/install.sh --plan
```

Review the planned operations and deployment destinations before proceeding.

Pay particular attention to files under:

```text
payload/home/
payload/usr/
```

### 4. Apply the installation

```bash
./scripts/install.sh --apply
```

The installer requires the exact confirmation:

```text
YES
```

It will request the necessary privileges through `sudo`.

During installation:

- Required packages are installed through Pacman.
- Existing managed files are backed up.
- CyberPunk configuration files are deployed.
- The installer asks whether to enable and start SDDM. **The default is Yes**; press Enter to enable it automatically, or enter `n` to leave the current display-manager state unchanged.

With the default choice, the installer sets the systemd default target to `graphical.target`, enables `sddm.service` for future boots, and starts it immediately. The package also installs an SDDM configuration fragment selecting `night-city-blackwall` as the active theme. If another conventional systemd display manager is selected, the installer stops and disables it, then uses systemd's `--force` option to assign `display-manager.service` to SDDM. This switch occurs only after you explicitly accept the default Yes choice; choose `n` to leave the existing display-manager state unchanged. Unexpected alias targets are rejected rather than overwritten. If enabling SDDM fails, the installer reports the service status and recent journal diagnostics.

After reboot, if the themed greeter does not appear, inspect the active display manager:

```bash
systemctl status display-manager.service
readlink -f /etc/systemd/system/display-manager.service
systemctl get-default
```

If another greeter is already enabled, resolve that conflict deliberately before switching to SDDM. Do not enable two display managers at once.

#### SDDM emergency recovery

If the screen goes black while SDDM starts, switch to a text console with
`Ctrl+Alt+F3` (GNOME Boxes may expose this through its Send Key menu), log in,
and run:

```bash
sudo systemctl disable --now sddm.service
```

This stops SDDM and prevents it from starting at the next boot. If a text-only
boot is needed while diagnosing the greeter, use:

```bash
sudo systemctl set-default multi-user.target
```

After repairing the theme/display configuration, restore the graphical boot
target with `sudo systemctl set-default graphical.target`. Only re-enable SDDM
after confirming that it is the intended display manager. If the TTY is also
unavailable, use the Arch ISO/live environment to repair the installed system;
do not repeatedly restart the failing greeter.

### Important package note

The installation may perform a full system upgrade through:

```bash
sudo pacman -Syu
```

Review Pacman prompts carefully before accepting package changes.

---

## Safety and Validation

CyberPunk includes several safeguards to reduce the risk of unintended changes.

### Planning mode

The default installation mode is non-destructive. It displays the planned operations without applying them.

```bash
./scripts/install.sh --plan
```

### Explicit confirmation

Applying changes requires:

```bash
./scripts/install.sh --apply
```

The installer also requires the exact confirmation `YES`.

### Managed file backups

Before replacing managed files, the installer creates backups.

The backup process covers the exact deployment destinations rather than indiscriminately copying entire system directories.

### Bash configuration handling

The installer manages its own designated prompt block in `.bashrc`.

It preserves the remaining contents of the file and backs up the original `.bashrc` before modifying it.

### Configuration deployment

The included Hyprland configuration is deployed to its managed destination. It is not automatically merged with an existing customized Hyprland configuration.

SDDM theme assets are copied to their designated locations.

### Recovery support

The recovery mechanism uses installation state and deployment records to track:

- Managed file destinations.
- Backup locations.
- File checksums.
- Deployment progress.
- Restoration progress.
- Recovery conflicts.

It performs conflict checks before restoration.

**Keep the generated backups until you are certain that the installation is working correctly.**

### Package changes

File recovery does not automatically reverse Pacman package installations or system upgrades.

---

## Testing Status

CyberPunk has been successfully tested on the developer's own Arch Linux system, and the installation was confirmed to work in that environment.

Additional source checks and isolated recovery and Bash integration tests have also been performed.

However, the following have not been comprehensively tested:

- Multiple clean Arch Linux installations.
- Arch Linux derivatives.
- Different hardware configurations.
- Every graphics and input-device combination.
- Every possible SDDM and Hyprland configuration.

The previous archive passed its static verification suite and isolated mocked runtime tests. The new keyboard effects and SDDM boot-target changes still require a fresh verification run. The updated installer has **not** yet been boot-tested on the 3 GB RAM / 20 GB disk / 2-core GNOME Boxes guest. SDDM rendering and a complete login cycle must be verified on that VM before treating the greeter as proven.

Successful testing on one system does not guarantee compatibility with every Arch Linux installation.

---

## Repairing or updating an existing CyberPunk installation

If CyberPunk was installed from an earlier archive, extract this updated package and
run the installer again. It backs up the managed files before replacing them:

```bash
./scripts/verify.sh
./scripts/install.sh --plan
./scripts/install.sh --apply
```

Choose `YES` at the confirmation prompt. When asked whether to enable SDDM, choose
`y` only if SDDM should be your display manager. Open a new terminal after the update
so the `~/.local/bin` PATH addition is loaded. If upgrading from a release that shipped BackBlur, remove the obsolete command with `rm -f ~/.local/bin/backblur`. Existing display-manager conflicts must be checked before rebooting.

## Customization Tools

CyberPunk includes two small customization utilities.

### neochange

`neochange` changes the artwork displayed by Neofetch and explicitly selects the Chafa image backend in its active config.

Usage:

```bash
neochange path/to/image
```

Example:

```bash
neochange ~/Pictures/my-logo.png
```

### changewall

`changewall` changes the desktop wallpaper and updates the dynamic desktop and Waybar theme based on the selected wallpaper.

Usage:

```bash
changewall path/to/image
```

Example:

```bash
changewall ~/Pictures/wallpaper.jpg
```

The wallpaper and theme colors are updated together to maintain a consistent desktop appearance. `changewall --random` selects one of the bundled wallpapers.

---

### Keyboard blur and opacity controls

Four shortcuts adjust Hyprland's compositor blur and whole-window opacity independently in 5% steps:

| Shortcut | Action |
|---|---|
| `SUPER + CTRL + ↑` | Increase background blur |
| `SUPER + CTRL + ↓` | Decrease background blur |
| `SUPER + ALT + ↑` | Increase transparency (more transparent) |
| `SUPER + ALT + ↓` | Decrease transparency (less transparent) |

Both controls are clamped to 0–100%. Blur percentage maps to a Hyprland blur size from 0–20; the blur pass count remains at one to keep the effect modest on lower-powered hardware. The shipped starting blur is size 3 (15%). Transparency shortcuts adjust focused and unfocused window opacity together while retaining their relative difference.

The settings apply immediately through Hyprland's Lua API and persist in `~/.local/state/cyberpunk/effects.state` with a managed Lua override at `~/.config/hypr/effects.lua`. There is no standalone `backblur` command.

**Opacity affects the complete window surface**, including foreground text, icons, and controls. Compositor blur samples content behind eligible translucent surfaces; it does not identify foreground pixels inside an arbitrary application.

`wayblur <0-100%>` remains available for whole-Waybar opacity and layer blur. `uniblur <0-100%>` applies a common opacity to Hyprland windows and Waybar.

### Animated RGB window glow

Hyprland's native gradient shadow and glow renderers extend the existing
red/yellow/cyan active-border palette into a soft outer halo and a matching
inner window glow. The shadow and glow gradients use the native
`shadowangle` and `glowangle` animations, synchronized with the existing
`borderangle` animation. No external compositor plugin or background polling
loop is required.

The glow controls are available after installing the updated payload:

```bash
cyberpunk-glow status
cyberpunk-glow low
cyberpunk-glow medium
cyberpunk-glow high
cyberpunk-glow off
cyberpunk-glow on
cyberpunk-glow toggle
```

- `low`, `medium`, and `high` adjust the halo range and colour opacity.
- `off` disables the RGB glow and restores the normal dark window shadow.
- `on` restores the medium preset.
- `CTRL+SHIFT+G` toggles the effect.
- The selected preset is saved under `~/.local/state/cyberpunk/` and restored
  when Hyprland starts.

The animated gradient uses Hyprland's angle-loop animations. As with the
existing animated border angle, looped angle animations continuously request
frames and can increase GPU/CPU use and battery consumption. Use
`cyberpunk-glow off` on low-power hardware when the extra rendering cost is
not worthwhile. The native Hyprland glow is an inner-window effect; the
matching gradient shadow provides the visible halo outside the window.

## Cyber Project Collection (Don't get idea about `CS`)

CyberPunk is part of a collection of independent Cyber projects.

### 1. CyberPunk

**Repository:** https://github.com/spoilpetal/CyberPunk

The Arch Linux desktop configuration and installation project. It provides an automated way to deploy the CyberPunk Hyprland desktop environment.

### 2. CyberClip Lite

**Repository:** https://github.com/spoilpetal/CyberClip_lite

A lightweight project in the CyberClip clipboard utility collection.

### 3. CyberClip

**Repository:** https://github.com/spoilpetal/CyberClip

A clipboard utility project in the Cyber software collection.

### 4. CyberShot

**Repository:** https://github.com/zaynkhan100110/CyberShot

A screenshot utility for Linux desktop environments.

### 5. CyberSettings

**Repository:** https://github.com/zaynkhan100110/CyberSettings

A Linux system settings utility project.

### 6. CyberNotes

**Repository:** https://github.com/spoilpetal/CyberNotes

A note-taking project in the Cyber software collection.

---

## Project Structure

The repository is organized into separate directories for installation scripts, configuration payloads, packages, dependencies, tests, and documentation.

```text
CyberPunk/
├── scripts/
│   ├── install.sh
│   └── verify.sh
├── payload/
│   ├── home/
│   └── usr/
├── packages/
│   └── official.txt
├── dist/
│   └── dependencies/
├── tests/
├── docs/
│   ├── RESTORE.md
│   ├── SECURITY-REVIEW.md
│   └── BUILD-DEPENDENCIES.md
└── README.md
```

The exact repository contents may evolve as the project develops.

---

## Recovery and Documentation

Additional technical documentation is available in the repository:

| Document | Description |
|---|---|
| `docs/RESTORE.md` | Recovery and restoration instructions |
| `docs/SECURITY-REVIEW.md` | Security review notes |
| `docs/BUILD-DEPENDENCIES.md` | Dependency build information |

Refer to these documents before performing manual recovery or modifying managed installation files.

---

## Package Provenance

The installer uses the package definitions maintained in `packages/official.txt` and the bundled dependencies under `dist/dependencies/`.

Review the package list and bundled dependency files before installation.

Some bundled package build inputs may not be included in the repository. For example, the Rajdhani package recipe and its original license inputs are not currently provided as a complete reproducible build source.

---

## Disclaimer

CyberPunk is currently a beta project.

It has been tested successfully on the developer's own Arch Linux system. However, compatibility with other installations, hardware, and Arch-based distributions is not guaranteed.

The installer modifies system and user configuration files. Read the installation plan, understand the destinations, and retain backups before applying changes.

**Use it only on a fresh Arch Linux installation.**

!!! This isn't the full recipe !!!
---

## License

See the repository's license file for licensing information.
