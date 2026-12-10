#!/usr/bin/env sh
# slopmarchy dotfiles installer — backs up, then overwrites.
# It does NOT reload Hyprland or restart any running process.
set -eu

SRC=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP="$HOME/.config-backup/$(date +%Y%m%d-%H%M%S)"
PACK="$CONFIG/slopmarchy"
DO_RELOAD=no
for arg in "$@"; do
  case "$arg" in --reload) DO_RELOAD=yes ;; esac
done

printf 'slopmarchy installer\n'
printf '  live configs: %s/hypr, %s/waybar, %s/quickshell\n' "$CONFIG" "$CONFIG" "$CONFIG"
printf '  backup:       %s\n' "$BACKUP"
printf '  reload:       %s (never kills your session)\n' "$DO_RELOAD"
printf '\nthis will OVERWRITE those config folders. continue? [y/N] '
read -r answer || answer=''
case "$answer" in
  y|Y|yes|YES|Yes) ;;
  *) printf 'aborted. nothing was changed.\n'; exit 0 ;;
esac

printf '\nbacking up existing dotfiles to:\n  %s\n' "$BACKUP"
mkdir -p "$BACKUP"

for d in hypr waybar quickshell; do
  if [ -d "$CONFIG/$d" ]; then
    cp -R "$CONFIG/$d" "$BACKUP/"
    printf '  backed up  ~/.config/%s\n' "$d"
  fi
done

# full isolated pack (assets referenced by the configs)
mkdir -p "$PACK"
for d in hypr waybar quickshell scripts themes wallpapers; do
  cp -R "$SRC/$d" "$PACK/"
done
chmod +x "$PACK/scripts/"*.sh 2>/dev/null || true

# overwrite the live config locations the user asked for
mkdir -p "$CONFIG"
for d in hypr waybar quickshell; do
  cp -R "$SRC/$d" "$CONFIG/"
done

cat <<EOF

✅ slopmarchy dotfiles installed.

   live configs:  $CONFIG/hypr, $CONFIG/waybar, $CONFIG/quickshell
   isolated pack: $PACK
   backup:        $BACKUP

   No process was killed. No hyprctl reload was run.
   Reload your session yourself, or use: sh $SRC/run.sh --reload

To pick a theme manually:

   sh $PACK/scripts/theme-roulette.sh

Cookies are fake. Vibes are not.
EOF

if [ "$DO_RELOAD" = yes ]; then
  if command -v hyprctl >/dev/null 2>&1; then
    printf '\n⟳ reloading Hyprland via hyprctl reload (opt-in)\n'
    hyprctl reload
  else
    printf '\nhyprctl not found — reload your session manually.\n'
  fi
fi
