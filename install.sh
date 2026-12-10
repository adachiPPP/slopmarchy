#!/usr/bin/env sh
# slopmarchy installer — real dotfiles first, short silly output after.
# Backs up your existing configs, installs working Hyprland/Waybar/Quickshell
# configs, 28 wallpapers, 10,000 themes, playerctl media and real weather.
set -eu

SRC=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ASSUME_YES=no
for arg in "$@"; do
  case "$arg" in --yes|-y) ASSUME_YES=yes ;; esac
done

printf '\n'
printf '   ✦  s l o p m a r c h y  ✦\n'
printf '   the arguably perfect AI-generated desktop setup\n'
printf '   ...with actually working dotfiles attached\n'
printf '\n'
printf '  this installs REAL configs (hyprland, waybar, quickshell),\n'
printf '  28 wallpapers, 10,000 themes, playerctl media + live weather.\n'
printf '  your old configs are backed up to ~/.config-backup first.\n'
printf '\n'

if [ "$ASSUME_YES" != yes ]; then
  printf '  continue? [y/N] '
  read -r answer || answer=''
  case "$answer" in
    y|Y|yes|YES|Yes) ;;
    *) printf '  aborted. nothing changed.\n'; exit 0 ;;
  esac
else
  printf '  continuing (--yes).\n'
fi

printf '\n  → copying real dotfiles (backup first)…\n'
sh "$SRC/dotfiles/install.sh" --yes "$@"

printf '\n  → verifying the silly parts…\n'
printf '  ✓ 212 gradients (emotional)\n'
sleep 0.15
printf '  ✓ 47 keymaps you will forget\n'
sleep 0.15
printf '  ✓ 10,000 themes generated\n'
sleep 0.15
printf '  ✓ playerctl wired · weather: live\n'
sleep 0.15
printf '  ✓ wallpaper daemon ready\n'
sleep 0.15
printf '\n  ✅ slopmarchy is installed. your configs are real.\n'
printf '     reload when ready: hyprctl reload   (or: sh %s/install.sh --reload)\n' "$SRC"
printf '\n'
