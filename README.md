<h1 align="center">CyberPunk <sub>Beta</sub></h1>

<p align="center">
  A curated Arch Linux desktop installer for a red / yellow / black Night City-inspired Hyprland environment.
</p>

**Status:** Beta · **Platform:** Arch Linux x86_64 · **Session:** Hyprland (Lua configuration)

CyberPunk deploys an opinionated desktop setup built around Hyprland, Waybar, Wofi, Dunst, Kitty, Dolphin, GTK integration, wallpaper and color tools, custom fonts and icons, XDG portals, and the Night City SDDM greeter. It also includes keyboard-driven compositor effects, desktop customization commands, installation backups, and file-level recovery.

---

## Contents

- [Screenshots](#screenshots)
- [What CyberPunk installs](#what-cyberpunk-installs)
- [Requirements and compatibility](#requirements-and-compatibility)
- [Installation](#installation)
- [Desktop controls](#desktop-controls)
- [Included commands](#included-commands)
- [Backups and recovery](#backups-and-recovery)
- [Validation and testing](#validation-and-testing)
- [Package sources and rebuild notes](#package-sources-and-rebuild-notes)
- [Project layout](#project-layout)
- [Related Cyber projects](#related-cyber-projects)
- [Limitations and disclaimer](#limitations-and-disclaimer)
- [License](#license)

---

## Screenshots

The following screenshots show CyberPunk running on the developer's Arch Linux system.

### SDDM login screen

![CyberPunk SDDM Login Screen](https://raw.githubusercontent.com/spoilpetal/Picture_Vault/main/CyberPunk/sddm_login.png)

### Main desktop

![CyberPunk Main Desktop](https://raw.githubusercontent.com/spoilpetal/Picture_Vault/main/CyberPunk/main_desktop.png)

### Application launcher

![Wofi Application Launcher](https://raw.githubusercontent.com/spoilpetal/Picture_Vault/main/CyberPunk/woffi-application_launcher.png)

### Terminal, neochange and Neofetch

![Terminal with neochange and Neofetch](https://raw.githubusercontent.com/spoilpetal/Picture_Vault/main/CyberPunk/terminal+neochange+neofetch.png)

### Dynamic wallpaper and Waybar theme

![Changewall dynamic wallpaper and Waybar theme](https://raw.githubusercontent.com/spoilpetal/Picture_Vault/main/CyberPunk/theme+waybar+colors_change_with_changewall.png)

Screenshots were captured using [CyberShot](https://github.com/zaynkhan100110/CyberShot). Images are hosted separately in [Picture_Vault](https://github.com/spoilpetal/Picture_Vault), keeping this repository lightweight.

---

## What CyberPunk installs

CyberPunk is a desktop configuration and deployment project, not an operating-system installer.

| Component | Purpose |
|---|---|
| Hyprland | Wayland compositor and window management |
| Waybar | Status bar, workspaces and system information |
| Wofi | Application launcher |
| Dunst | Desktop notifications |
| Kitty | Terminal emulator |
| Dolphin | File manager |
| SDDM | Login manager with the night-city-blackwall theme |
| Wallust | Wallpaper-derived color generation |
| awww | Wallpaper display |
| GTK integration | GTK theme, icons, cursor and file chooser support |
| XDG portals | GTK file chooser plus Hyprland screenshot and screencast integration |
| PipeWire / WirePlumber | Audio services |
| Neofetch + Chafa | Terminal system information and image display |
| Nano | Syntax-highlighted terminal text editing |

The supplied desktop configuration uses Hyprland's Lua configuration interface (Hyprland 0.55 or newer). The visual design uses a dark base with CyberPunk red, yellow and cyan accents, animated gradient borders and optional RGB window glow.

### Included desktop features

- Curated Hyprland Lua configuration and keybindings.
- Waybar and Wofi styling, with wallpaper-aware background and foreground colors while retaining the fixed CyberPunk accent palette.
- Dunst notification configuration and Kitty terminal styling.
- GTK theme, icon and cursor deployment.
- Wallpaper selection and randomized wallpaper support.
- Wallpaper-driven Wallust color updates.
- Neofetch artwork replacement using Chafa.
- Animated RGB window shadow and inner-glow presets.
- Independent keyboard controls for compositor blur and window opacity.
- Waybar opacity and layer-blur controls.
- SDDM theme deployment, metadata checks and active-theme selection.
- Qt 5 and Qt 6 runtime packages required by the supplied SDDM theme.
- Nano syntax highlighting.
- Managed .bashrc prompt and PATH integration.
- Checksummed bundled package installation.
- Timestamped backups, deployment records and guarded file restoration.

---

## Requirements and compatibility

### Supported system

- Arch Linux, x86_64.
- A normal user account with working sudo privileges.
- An active internet connection.
- A working Pacman configuration and access to configured Arch repositories.
- Hyprland 0.55 or newer for the supplied Lua configuration.
- Enough free disk space for desktop packages, bundled packages and backups.

A fresh Arch Linux installation is strongly recommended. A minimal TTY installation is the cleanest starting point. A minimal Hyprland installation may also be used, but the installer deploys its own managed desktop configuration.

**Do not run this installer over an existing customized desktop installation that you need to preserve.** Files at managed destinations may be replaced. The installer backs up those managed files, but it does not merge arbitrary existing desktop configurations.

Arch-based derivatives are not officially supported or comprehensively tested.

### Lightweight virtual machine

A practical starting point for a small test VM is:

- 2 CPU cores
- 3 GB RAM
- 20 GB virtual disk

Keep the guest resolution modest and avoid running several heavy applications during the first login. A VM is useful for checking installation and basic startup, but it does not represent every hardware, graphics-driver or laptop-power configuration.

### What the installer does not do

CyberPunk does not:

- Partition or format disks.
- Install Arch Linux or create an operating-system image.
- Install or configure a bootloader.
- Migrate an existing desktop configuration.
- Back up the user's entire home directory.
- Reverse Pacman package transactions during file recovery.

---

## Installation

### 1. Start from Arch Linux

Boot into the installed Arch Linux system and log in as the normal user who will use the desktop. Make sure that account can use sudo.

### 2. Clone the repository

~~~bash
git clone https://github.com/spoilpetal/CyberPunk.git
cd CyberPunk
~~~

### 3. Verify the repository payload

~~~bash
./scripts/verify.sh
~~~

This checks the installer and payload structure, shell-script syntax, package-manifest consistency, bundled dependency checksums, selected configuration integrations and available regression tests. Review any failure before continuing.

### 4. Review the installation plan

The installer defaults to planning mode. Planning does not install packages or deploy files.

~~~bash
./scripts/install.sh --plan
~~~

Read the output and review the deployment destinations, especially:

~~~text
payload/home/
payload/usr/
packages/
dist/dependencies/
~~~

The installer reports the official and bundled package sets, backup location and SDDM action.

### 5. Apply the installation

~~~bash
./scripts/install.sh --apply
~~~

Applying changes requires the exact confirmation:

~~~text
YES
~~~

The installer requests the necessary privileges through sudo. It then performs the package and deployment phases, recording installation state and progress.

**Important:** the official package phase runs a full system upgrade using **pacman -Syu**. This can upgrade packages beyond the CyberPunk desktop dependencies. Read Pacman's proposed transaction and prompts carefully.

### 6. Choose the SDDM action

During --apply, the installer asks:

~~~text
Enable and start SDDM? [Y/n]:
~~~

- Press **Enter**, type **y**, or type **yes** to enable SDDM at boot and start the greeter immediately. This is the default.
- Type **n** or **no** to leave the current display-manager service state unchanged.

When Yes is selected, the installer:

1. Sets the systemd default target to graphical.target.
2. Identifies an existing conventional display-manager service through systemd.
3. Stops and disables that previous display manager when a switch is required.
4. Replaces the display-manager alias using **systemctl enable --force --now sddm.service**.
5. Verifies that SDDM is enabled, active, selected by display-manager.service, and configured for graphical boot.
6. Reports service status and recent journal diagnostics if activation or verification fails.

The switch fails closed if the existing display-manager alias is a regular file, cannot be identified safely, or points to an unverified custom service. The installer does not silently overwrite an unexpected target.

The SDDM theme is installed at:

~~~text
/usr/share/sddm/themes/night-city-blackwall
~~~

The managed SDDM configuration selects night-city-blackwall as the active theme.

### 7. Reboot

After installation completes, reboot the system:

~~~bash
sudo reboot
~~~

If SDDM was enabled, the graphical login screen should appear on boot. Log in to the Hyprland session.

---

## Desktop controls

The main modifier is **SUPER** (the Windows key).

| Shortcut | Action |
|---|---|
| SUPER + Q | Open Kitty |
| SUPER + E | Open Dolphin |
| SUPER + R | Open Wofi application launcher |
| SUPER + B | Show or hide Waybar |
| SUPER + M | Exit the Hyprland session |
| SUPER + SHIFT + C | Start the configured screenshot area-selection helper |
| CTRL + SHIFT + G | Toggle animated RGB window glow |
| SUPER + CTRL + ↑ | Increase compositor blur by 5% |
| SUPER + CTRL + ↓ | Decrease compositor blur by 5% |
| SUPER + ALT + ↑ | Increase transparency by reducing window opacity 5% |
| SUPER + ALT + ↓ | Decrease transparency by increasing window opacity 5% |

Standard Hyprland window, workspace, movement, fullscreen, audio and brightness bindings are also included in the Lua configuration.

### Blur and opacity behavior

Blur and opacity are independent controls. The keyboard shortcuts adjust them in 5% steps and clamp values to the 0–100% range.

- Blur percentage maps to Hyprland blur size 0–20.
- The shipped blur starts at size 3 (15%), with one pass and zero vibrancy.
- At 0%, compositor blur is disabled.
- Opacity updates focused and unfocused windows independently while preserving their relative difference.
- Changes apply immediately and are saved across Hyprland restarts.

The saved state is stored in:

~~~text
~/.local/state/cyberpunk/effects.state
~/.config/hypr/effects.lua
~~~

**Important rendering limitation:** opacity affects the complete window surface, including foreground text, icons and controls. Compositor blur samples content behind eligible translucent surfaces; it cannot distinguish foreground and background pixels inside an arbitrary application.

See [docs/EFFECTS.md](docs/EFFECTS.md) for implementation details.

---

## Included commands

The following are the user-facing commands installed under ~/.local/bin.

### changewall

Change the desktop wallpaper and refresh wallpaper-driven desktop colors.

~~~bash
changewall /path/to/wallpaper
changewall --random
~~~

The selected wallpaper is applied to the desktop, and the Wallust templates update supported desktop color surfaces. --random selects from the bundled wallpaper collection.

### neochange

Replace the image used by Neofetch.

~~~bash
neochange /path/to/image
~~~

The command updates the configured Neofetch artwork and selects the Chafa image backend. It does not create a separate backup for every image change.

### cyberpunk-glow

Control the animated RGB window shadow and inner glow.

~~~bash
cyberpunk-glow status
cyberpunk-glow low
cyberpunk-glow medium
cyberpunk-glow high
cyberpunk-glow off
cyberpunk-glow on
cyberpunk-glow toggle
~~~

| Command | Effect |
|---|---|
| status | Show the saved glow preset |
| low | Apply a subtle RGB halo |
| medium | Apply the balanced default preset |
| high | Apply a stronger RGB halo |
| off | Disable RGB glow and restore the normal dark shadow |
| on | Enable the medium preset |
| toggle | Toggle between off and the last enabled intensity |

The selected preset is saved under ~/.local/state/cyberpunk/ and restored when Hyprland starts or its configuration reloads. The glow uses Hyprland's native gradient shadow/glow and angle-loop animations. Continuous animation can increase GPU/CPU use and battery consumption; use **cyberpunk-glow off** when the effect is not worth the extra rendering cost.

### wayblur

Set opacity for the whole Waybar surface and enable its Hyprland layer-blur integration.

~~~bash
wayblur 70
wayblur 70%
~~~

The accepted range is 0–100%.

### uniblur

Set a common opacity for Hyprland windows and Waybar in one command.

~~~bash
uniblur 70
uniblur 70%
~~~

This command sets active and inactive window opacity to the same requested value, then applies that value to Waybar.

### Removed command: backblur

The old standalone **backblur** command is no longer part of the installed command set. Its role was replaced by the four dedicated Hyprland keyboard shortcuts and the internal **cyberpunk-effects** helper. Do not use old backblur instructions from earlier releases.

cyberpunk-effects is an internal helper used by the shortcuts; it is not intended as a general-purpose interactive command.

---

## Backups and recovery

### Backup location

Before replacing managed files, the installer creates a timestamped backup under:

~~~text
~/.local/state/cyberpunk-desktop-installer/backups/
~~~

The backup records managed destinations, original files, SHA-256 checksums, deployment progress and restoration progress. The installer also records its current phase so an interrupted installation can be identified.

The .bashrc integration is added through a clearly delimited managed block. Existing content outside that block is preserved, and the original .bashrc is backed up before it is changed.

### Inspect a recovery plan

From the repository directory:

~~~bash
./scripts/restore.sh --plan
~~~

To inspect a particular backup:

~~~bash
./scripts/restore.sh --plan /path/to/backup
~~~

Plan mode is read-only. It reports the selected backup and the managed files considered for restoration.

### Restore managed files

After reviewing the plan:

~~~bash
./scripts/restore.sh --apply
~~~

Or select a specific backup:

~~~bash
./scripts/restore.sh --apply /path/to/backup
~~~

Restoration requires the exact confirmation **YES** and working sudo authorization for system files.

The recovery utility validates backup state, checksums, deployment records and every managed destination before changing files. If a destination has been edited or no longer matches the recorded installed/original state, recovery refuses the operation rather than overwriting the conflict. There is no force or conflict-bypass option.

### Clear an interrupted pre-deployment marker

If an installation stopped during its preparing or packages phase, file deployment had not begun. After confirming that no installer process is still running, the marker and generated staging files can be cleared with:

~~~bash
./scripts/restore.sh --clear-marker
~~~

This operation requires confirmation and retains the journal and original backups. It cannot clear a deploying marker.

### Recovery limitations

File recovery does not uninstall packages, downgrade packages, reverse pacman -Syu, restore service state, undo arbitrary system changes or restore unrelated personal files. Keep the backups until the desktop has been inspected and is working as expected.

For the full recovery procedure and conflict policy, see [docs/RESTORE.md](docs/RESTORE.md).

---

## Validation and testing

Run the repository verification script before installation:

~~~bash
./scripts/verify.sh
~~~

The repository includes focused tests for areas such as:

- Recovery-state validation and conflict handling.
- Managed .bashrc integration.
- SDDM choice handling, service activation and display-manager alias switching.
- Blur/opacity controls and Waybar integration.
- RGB glow behavior.
- Neofetch artwork replacement.

These checks are useful for detecting source, packaging and integration regressions. They do not replace a real installation and boot test on the target hardware.

### SDDM status

The latest SDDM integration fix has been merged. The developer has confirmed that SDDM now loads immediately at boot on the tested system, without manually running **systemctl enable --now sddm.service** after installation.

This confirms the reported boot issue is resolved in that environment. It does not guarantee that every display manager, graphics driver, GPU, monitor or hardware combination will behave identically.

### Compatibility still varies

The project is not comprehensively tested across every:

- Arch Linux installation and mirror state.
- GPU, graphics driver and display configuration.
- Laptop battery, suspend/resume and power-management setup.
- Multi-monitor arrangement.
- Audio, network and peripheral combination.
- SDDM theme/rendering environment.

Please report reproducible issues with relevant command output, system details and steps to reproduce.

---

## Package sources and rebuild notes

The installer separates package requirements into three manifests:

| File | Purpose |
|---|---|
| packages/required.txt | Complete set of packages required by the installation |
| packages/official.txt | Packages installed from configured official Pacman repositories |
| packages/bundled.txt | Packages supplied as local archives in dist/dependencies/ |

The current bundled set contains:

- Wallust
- Neofetch
- ttf-rajdhani
- ttf-oxanium

The bundled package archives are checked against dist/dependencies/SHA256SUMS before installation. The installer validates that the official and bundled manifests cover the required package set without duplicates or overlap.

### Rebuilding bundled packages

The optional builder is:

~~~bash
./scripts/build-dependencies.sh
~~~

It rebuilds Neofetch, Wallust, Rajdhani and Oxanium after checking pinned recipe fingerprints. It requires Arch Linux, makepkg, curl and the other listed build tools. Package recipes execute build code as the normal user; inspect them before use.

**Rajdhani rebuild inputs are not included in the repository checkout.** The builder requires the reviewed PKGBUILD and OFL.txt files described in [docs/BUILD-DEPENDENCIES.md](docs/BUILD-DEPENDENCIES.md), and it stops before building if they are missing. The prebuilt Rajdhani archive is already included in the installer bundle and checksum-verified, so these optional rebuild inputs are not needed for a normal installation.

A matching recipe fingerprint verifies byte-for-byte correspondence with the pinned input; it does not independently prove the identity of the publisher.

---

## Project layout

~~~text
CyberPunk/
├── scripts/
│   ├── install.sh
│   ├── restore.sh
│   ├── verify.sh
│   ├── build-dependencies.sh
│   ├── recovery-state.sh
│   ├── bashrc-integration.sh
│   └── sddm-integration.sh
├── packages/
│   ├── required.txt
│   ├── official.txt
│   └── bundled.txt
├── dist/
│   └── dependencies/
│       └── SHA256SUMS
├── payload/
│   ├── home/
│   │   ├── .config/
│   │   └── .local/
│   └── usr/
│       ├── lib/
│       └── share/
├── tests/
└── docs/
    ├── BUILD-DEPENDENCIES.md
    ├── EFFECTS.md
    ├── RESTORE.md
    ├── REVIEW-REPORT.md
    └── SECURITY-REVIEW.md
~~~

The payload contains the user and system files deployed by the installer. The scripts handle planning, package installation, deployment, SDDM integration, verification and recovery. The tests and documentation cover the corresponding workflows.

---

## Related Cyber projects

CyberPunk is part of a collection of independent Cyber projects:

| Project | Repository | Description |
|---|---|---|
| CyberPunk | [spoilpetal/CyberPunk](https://github.com/spoilpetal/CyberPunk) | Arch Linux desktop configuration and installer |
| CyberClip Lite | [spoilpetal/CyberClip_lite](https://github.com/spoilpetal/CyberClip_lite) | Lightweight clipboard utility |
| CyberClip | [spoilpetal/CyberClip](https://github.com/spoilpetal/CyberClip) | Clipboard utility |
| CyberShot | [zaynkhan100110/CyberShot](https://github.com/zaynkhan100110/CyberShot) | Linux screenshot utility |
| CyberSettings | [zaynkhan100110/CyberSettings](https://github.com/zaynkhan100110/CyberSettings) | Linux system settings utility |
| CyberNotes | [spoilpetal/CyberNotes](https://github.com/spoilpetal/CyberNotes) | Note-taking project |

---

## Limitations and disclaimer

CyberPunk is a beta project intended for Arch Linux x86_64. It has been tested on the developer's system, including confirmation that the current SDDM integration starts the login manager at boot. Compatibility with other installations, hardware and Arch-based distributions is not guaranteed.

The installer performs a full Pacman system upgrade, installs packages, changes managed user and system configuration files, and may change the active display manager if SDDM is accepted. Read the installation plan, understand the destinations, review Pacman transactions and retain the generated backups.

Use the installer on a fresh Arch Linux installation. Do not treat its managed-file backups as a substitute for a full system backup.

---

## License

See the repository's LICENSE file for licensing information.
