#!/usr/bin/env bash
set -Eeuo pipefail

THEME_NAME="sddm-astronaut-theme"
THEME_REPO="https://github.com/Keyitdev/sddm-astronaut-theme.git"
THEMES_DIR="/usr/share/sddm/themes"
DEST="${THEMES_DIR}/${THEME_NAME}"
CONFIG_DIR="/etc/sddm.conf.d"
SDDM_CONFIG="${CONFIG_DIR}/99-astronaut-purple-leaves.conf"

say()  { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
fail() { printf '\n\033[1;31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }

if [[ $# -ge 1 ]]; then
    WALLPAPER_INPUT="$1"
else
    printf 'Enter the full path to YOUR wallpaper image: '
    IFS= read -r WALLPAPER_INPUT
fi

[[ -n "${WALLPAPER_INPUT// /}" ]] || fail "No wallpaper path was supplied."
[[ -f "$WALLPAPER_INPUT" ]] || fail "Wallpaper file not found: $WALLPAPER_INPUT"

WALLPAPER="$(realpath -- "$WALLPAPER_INPUT")"
EXT="${WALLPAPER##*.}"
EXT="$(printf '%s' "$EXT" | tr '[:upper:]' '[:lower:]')"
case "$EXT" in
    png|jpg|jpeg|webp) ;;
    *) fail "Unsupported wallpaper extension .$EXT. Use PNG, JPG, JPEG, or WEBP." ;;
esac

command -v git >/dev/null 2>&1 || fail "Git is required. Install it with: sudo pacman -S git"
command -v sudo >/dev/null 2>&1 || fail "sudo is required for installation."

say "Checking sudo access"
sudo -v

TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT
REPO_DIR="$TMP_DIR/repo"

say "Downloading the complete official Keyitdev repository"
git clone --depth 1 --branch master "$THEME_REPO" "$REPO_DIR"

# Refuse to install an incomplete checkout. This prevents the previous
# 'Main.qml missing' failure caused by installing a patch folder as a theme.
[[ -s "$REPO_DIR/Main.qml" ]] || fail "The repository checkout is incomplete: Main.qml is missing. Nothing was installed."
[[ -s "$REPO_DIR/metadata.desktop" ]] || fail "metadata.desktop is missing. Nothing was installed."
[[ -s "$REPO_DIR/Themes/purple_leaves.conf" ]] || fail "The original purple_leaves.conf preset is missing. Nothing was installed."
[[ -d "$REPO_DIR/Components" ]] || fail "The upstream Components directory is missing. Nothing was installed."
[[ -d "$REPO_DIR/Fonts" ]] || fail "The upstream Fonts directory is missing. Nothing was installed."
[[ -d "$REPO_DIR/Backgrounds" ]] || fail "The upstream Backgrounds directory is missing. Nothing was installed."

say "Copying your wallpaper into the original theme"
WALLPAPER_NAME="custom-wallpaper.${EXT}"
WALLPAPER_RELATIVE="Backgrounds/${WALLPAPER_NAME}"
cp -- "$WALLPAPER" "$REPO_DIR/$WALLPAPER_RELATIVE"

say "Applying only the requested preset changes"
# Preserve every Purple Leaves style value (font, colors, blur, sizes,
# transparency, labels, and all QML). Only the wallpaper and two positions change.
sed -i \
    -e "s|^BackgroundPlaceholder=.*|BackgroundPlaceholder=\"${WALLPAPER_RELATIVE}\"|" \
    -e "s|^Background=.*|Background=\"${WALLPAPER_RELATIVE}\"|" \
    -e 's|^FormPosition=.*|FormPosition="left"|' \
    -e 's|^VirtualKeyboardPosition=.*|VirtualKeyboardPosition="left"|' \
    "$REPO_DIR/Themes/purple_leaves.conf"

# Make the Purple Leaves preset the selected preset. Main.qml and all
# Components remain byte-for-byte from the upstream repository.
sed -i 's|^ConfigFile=.*|ConfigFile=Themes/purple_leaves.conf|' "$REPO_DIR/metadata.desktop"

# Sanity-check the exact values before touching the system installation.
grep -qx 'Font="Open Sans"' "$REPO_DIR/Themes/purple_leaves.conf" || fail "Open Sans preset value changed unexpectedly."
grep -qx 'PartialBlur="true"' "$REPO_DIR/Themes/purple_leaves.conf" || fail "Partial blur preset value changed unexpectedly."
grep -qx 'BlurMax="170"' "$REPO_DIR/Themes/purple_leaves.conf" || fail "BlurMax preset value changed unexpectedly."
grep -qx 'Blur="0.8"' "$REPO_DIR/Themes/purple_leaves.conf" || fail "Blur preset value changed unexpectedly."
grep -qx 'FormPosition="left"' "$REPO_DIR/Themes/purple_leaves.conf" || fail "FormPosition did not update correctly."
grep -qx 'VirtualKeyboardPosition="left"' "$REPO_DIR/Themes/purple_leaves.conf" || fail "VirtualKeyboardPosition did not update correctly."
grep -qx 'ConfigFile=Themes/purple_leaves.conf' "$REPO_DIR/metadata.desktop" || fail "The Purple Leaves preset was not selected."

say "Preparing the system theme directory"
sudo install -d -m 0755 "$THEMES_DIR"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="${DEST}.backup.${STAMP}"
if sudo test -e "$DEST"; then
    say "Backing up the existing theme to $BACKUP"
    sudo mv -- "$DEST" "$BACKUP"
fi

say "Installing the complete upstream theme (including Main.qml and Components)"
sudo cp -a "$REPO_DIR" "$DEST"

# Install the repo's own fonts system-wide so the preset's Open Sans face is
# available to the greeter exactly as intended by the upstream instructions.
sudo install -d -m 0755 /usr/share/fonts/sddm-astronaut-theme
sudo cp -a "$DEST/Fonts/." /usr/share/fonts/sddm-astronaut-theme/
if command -v fc-cache >/dev/null 2>&1; then
    sudo fc-cache -f /usr/share/fonts/sddm-astronaut-theme >/dev/null 2>&1 || true
fi

say "Selecting the theme and enabling the virtual keyboard input method"
sudo install -d -m 0755 "$CONFIG_DIR"
if sudo test -e "$SDDM_CONFIG"; then
    sudo cp -a "$SDDM_CONFIG" "${SDDM_CONFIG}.backup.${STAMP}"
fi
sudo tee "$SDDM_CONFIG" >/dev/null <<'CONF'
[Theme]
Current=sddm-astronaut-theme

[General]
InputMethod=qtvirtualkeyboard
CONF

# Final validation on the installed path.
sudo test -s "$DEST/Main.qml" || fail "Installation check failed: Main.qml is missing from $DEST"
sudo test -s "$DEST/Themes/purple_leaves.conf" || fail "Installation check failed: Purple Leaves config is missing."
sudo test -s "$DEST/$WALLPAPER_RELATIVE" || fail "Installation check failed: copied wallpaper is missing."

say "Done"
printf 'Selected preset: Purple Leaves (original upstream style)\n'
printf 'Font: Open Sans\n'
printf 'Partial blur: true | BlurMax: 170 | Blur: 0.8\n'
printf 'Login UI: left | Virtual keyboard: left\n'
printf 'Your wallpaper: %s\n' "$DEST/$WALLPAPER_RELATIVE"
printf 'Theme files: %s\n' "$DEST"
printf '\nPreview it before logging out:\n'
printf 'sddm-greeter-qt6 --test-mode --theme %q\n' "$DEST"
printf '\nNo display-manager service was enabled, disabled, or restarted by this installer.\n'
if [[ -n "${BACKUP:-}" ]] && sudo test -d "$BACKUP"; then
    printf 'Previous theme backup: %s\n' "$BACKUP"
fi
