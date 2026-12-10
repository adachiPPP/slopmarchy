#!/usr/bin/env sh
# Real media control + metadata via playerctl.
set -eu
action="${1:-metadata}"

if ! command -v playerctl >/dev/null 2>&1; then
  printf 'playerctl not installed|no player|Stopped|\n'
  exit 0
fi

case "$action" in
  next)     playerctl next 2>/dev/null || true; printf 'next\n' ;;
  previous) playerctl previous 2>/dev/null || true; printf 'previous\n' ;;
  toggle)   playerctl play-pause 2>/dev/null || true; printf 'toggled\n' ;;
  stop)     playerctl stop 2>/dev/null || true; printf 'stopped\n' ;;
  volup)    playerctl volume 0.1+ 2>/dev/null || true; printf 'volume up\n' ;;
  voldown)  playerctl volume 0.1- 2>/dev/null || true; printf 'volume down\n' ;;
  mute)     playerctl volume 0 2>/dev/null || true; printf 'muted\n' ;;
  seekf)    playerctl position 5+ 2>/dev/null || true; printf 'seek +5s\n' ;;
  seekb)    playerctl position 5- 2>/dev/null || true; printf 'seek -5s\n' ;;
  metadata)
    title=$(playerctl metadata title 2>/dev/null || printf 'nothing playing')
    artist=$(playerctl metadata artist 2>/dev/null || printf 'unknown artist')
    status=$(playerctl status 2>/dev/null || printf 'Stopped')
    art=$(playerctl metadata mpris:artUrl 2>/dev/null || printf '')

    root="${XDG_CONFIG_HOME:-$HOME/.config}/slopmarchy"
    artdir="$root/art"
    artfile="$artdir/current"
    mkdir -p "$artdir"
    if [ -n "$art" ]; then
      if [ "$art" != "$(cat "$artdir/url.txt" 2>/dev/null)" ]; then
        case "$art" in
          file://*) cp "${art#file://}" "$artfile" 2>/dev/null || rm -f "$artfile" ;;
          http*) curl -fsSL --max-time 4 "$art" -o "$artfile" 2>/dev/null || rm -f "$artfile" ;;
          *) rm -f "$artfile" ;;
        esac
        printf '%s' "$art" > "$artdir/url.txt"
      fi
      [ -s "$artfile" ] || art=""
    fi

    printf '%s|%s|%s|%s\n' "$title" "$artist" "$status" "$artfile"
    ;;
  *) printf 'unknown action\n' ;;
esac
