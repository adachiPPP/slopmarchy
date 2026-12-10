#!/usr/bin/env sh
# Usable wallpaper setter for slopmarchy.
# Starts hyprpaper if needed, falls back to swaybg. Never reloads Hyprland.
set -eu
wall="${1:-}"
[ -f "$wall" ] || { printf 'no such wallpaper: %s\n' "$wall"; exit 1; }

root="${XDG_CONFIG_HOME:-$HOME/.config}/slopmarchy"
mkdir -p "$root"
conf="$root/hyprpaper.conf"
printf 'preload = %s\nwallpaper = ,%s\n' "$wall" "$wall" > "$conf"

if pgrep -x hyprpaper >/dev/null 2>&1; then
  hyprctl hyprpaper preload "$wall" >/dev/null 2>&1 || true
  hyprctl hyprpaper wallpaper ",$wall" >/dev/null 2>&1 || true
  printf '✨ applied via hyprpaper: %s\n' "$(basename "$wall")"
elif command -v hyprpaper >/dev/null 2>&1; then
  nohup hyprpaper -c "$conf" >/dev/null 2>&1 &
  sleep 1
  if pgrep -x hyprpaper >/dev/null 2>&1; then
    printf '✨ started hyprpaper: %s\n' "$(basename "$wall")"
  else
    printf 'hyprpaper failed to start\n'
  fi
elif command -v swaybg >/dev/null 2>&1; then
  pkill -x swaybg 2>/dev/null || true
  nohup swaybg -i "$wall" -o '*' >/dev/null 2>&1 &
  sleep 0.5
  printf '✨ applied via swaybg: %s\n' "$(basename "$wall")"
else
  printf 'no wallpaper daemon; selected: %s\n' "$(basename "$wall")"
fi
