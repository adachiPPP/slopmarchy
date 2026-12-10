#!/usr/bin/env sh
# pick one of 10,000 themes, print the line you can paste into hypr/themes.conf
root="${XDG_CONFIG_HOME:-$HOME/.config}/slopmarchy"
if [ -d "$root/themes" ]; then
  f=$(find "$root/themes" -name 'theme-*.conf' -type f 2>/dev/null | shuf -n 1 2>/dev/null)
else
  f=""
fi
[ -z "$f" ] && f="$root/themes/theme-00001.conf"
printf 'source = %s\n' "$f"
