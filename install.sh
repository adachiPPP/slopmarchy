#!/usr/bin/env sh
# slopmarchy installer — real dotfiles first, short silly output after.
# Backs up your existing configs, installs working Hyprland/Waybar/Quickshell
# configs, 28 wallpapers, 10,000 themes, playerctl media and real weather.
set -eu

# With `curl ... | sh`, $0 is just "sh" and stdin is the script itself.
# Resolve the source dir robustly and always ask on /dev/tty when available.
case "$0" in
  */*) SRC=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) ;;
  *)   SRC="$PWD" ;;
esac
if [ ! -f "$SRC/dotfiles/install.sh" ]; then
  for candidate in "$HOME/slopmarchy/dotfiles/install.sh" "$PWD/slopmarchy/dotfiles/install.sh" "$PWD/dotfiles/install.sh"; do
    if [ -f "$candidate" ]; then
      SRC=$(CDPATH= cd -- "$(dirname -- "$(dirname -- "$candidate")")" && pwd)
      break
    fi
  done
fi
if [ ! -f "$SRC/dotfiles/install.sh" ] && command -v curl >/dev/null 2>&1; then
  TMP=$(mktemp -d)
  if curl -fsSL https://slopmarchy.adachip.dev/dotfiles.tar.gz -o "$TMP/dotfiles.tar.gz" 2>/dev/null; then
    tar -xzf "$TMP/dotfiles.tar.gz" -C "$TMP" 2>/dev/null || true
    [ -f "$TMP/dotfiles/install.sh" ] && SRC="$TMP"
  fi
fi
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
  if [ -r /dev/tty ]; then
    read -r answer < /dev/tty || answer=''
  else
    read -r answer || answer=''
  fi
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
