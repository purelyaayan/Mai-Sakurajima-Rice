# SDDM Astronaut — Purple Leaves, left-side layout

This installer uses the **official Keyitdev `sddm-astronaut-theme` repository** and selects its existing `Themes/purple_leaves.conf` preset. It does not recreate the interface or replace any QML components.

The supplied reference screenshot matches the Purple Leaves preset, not the Jake the Dog preset. Purple Leaves keeps the original Open Sans typography, blue/indigo palette, dark translucent login fields, partial blur, and compact controls.

## What is changed

Only these settings are modified in the upstream preset:

- `BackgroundPlaceholder` — points to the wallpaper you provide
- `Background` — points to the wallpaper you provide
- `FormPosition` — changed to `left`
- `VirtualKeyboardPosition` — changed to `left`

The installer also changes `metadata.desktop` to select `Themes/purple_leaves.conf`.

All other preset settings and all upstream QML, components, and fonts are copied unchanged. In particular, the original values remain:

- `Font="Open Sans"`
- `PartialBlur="true"`
- `BlurMax="170"`
- `Blur="0.8"`
- `HaveFormBackground="false"`
- `CropBackground="true"`
- The original palette, sizing, rounding, date/time format, labels, and login behavior

## Install on Arch Linux

Install the upstream dependencies first:

```bash
sudo pacman -S --needed sddm qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg git
```

Download your own wallpaper (for example, from your Wallhaven link) and save it locally. Supported formats: PNG, JPG, JPEG, WEBP.

Extract this ZIP, open a terminal in the extracted `sddm-purple-leaves-left-fix` directory, then run:

```bash
chmod +x install.sh
./install.sh "$HOME/Pictures/your-wallpaper.jpg"
```

Replace the example path with the real file path. You can also run `./install.sh` without an argument and type the path when prompted.

The script downloads the complete official upstream repository, checks that `Main.qml`, `Components`, `Fonts`, and `Themes/purple_leaves.conf` are present, then installs it to:

```text
/usr/share/sddm/themes/sddm-astronaut-theme/
```

If a theme directory already exists, it is renamed to a timestamped backup before the new complete repository is copied in. The installer does not enable, disable, restart, or stop any display-manager service.

## Preview

Run this while still in your desktop session:

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/sddm-astronaut-theme/
```

Check that the Purple Leaves interface matches the reference, with the clock/date, translucent blurred login area, power/session controls, and virtual-keyboard toggle on the left. Only after previewing should you reboot or switch display managers.

## Restore the previous theme

The installer prints the backup path if it backed up an existing installation. To restore it, replace the installed theme directory with that backup, for example:

```bash
sudo mv /usr/share/sddm/themes/sddm-astronaut-theme /usr/share/sddm/themes/sddm-astronaut-theme.failed
sudo mv /usr/share/sddm/themes/sddm-astronaut-theme.backup.YYYYMMDD-HHMMSS /usr/share/sddm/themes/sddm-astronaut-theme
```

Replace the timestamp placeholder with the actual backup folder name.

## Upstream project

https://github.com/Keyitdev/sddm-astronaut-theme

The project is licensed under GPL-3.0-or-later. This ZIP contains only this customization script and documentation; the full upstream repository is downloaded at install time.
