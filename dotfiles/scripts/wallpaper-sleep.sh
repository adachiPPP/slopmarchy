#!/usr/bin/env sh
# "wallpaper sleep" — picks a random 4K AI cat wallpaper from the theme set.
# It prints the path only. It does NOT call hyprctl / swaybg / kill anything.
root="${XDG_CONFIG_HOME:-$HOME/.config}/slopmarchy"
theme=$(find "$root/themes" -name 'theme-*.conf' -type f 2>/dev/null | shuf -n 1 2>/dev/null)
if [ -z "$theme" ]; then
  theme="$root/themes/theme-00001.conf"
fi
printf '🐈 wallpaper sleep: %s\n' "$(basename "$theme")"
printf '   (cat in cyberpunk Tokyo, regenerated at sunrise — theoretically)\n'
