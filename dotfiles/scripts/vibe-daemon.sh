#!/usr/bin/env sh
# the vibe daemon: infinite nonsense, zero system changes.
# Stop it with: pkill -f slopmarchy-vibe-daemon
lines='injecting 212 gradients|generating theme for your theme|training 47 keymaps|cat in tokyo loading|deleting restraint (dry run)|asking AI for permission|hallucinating dotfiles|omarchy compatibility: 0%|vibes: MAXIMUM|GPU feelings: valid'
printf '🧠 slopmarchy vibe daemon started (ctrl-c to stop)\n'
while true; do
  n=$(awk 'BEGIN{srand();print int(rand()*10)+1}')
  printf '  → %s\n' "$(printf '%s\n' "$lines" | tr '|' '\n' | sed -n "${n}p")"
  sleep 3
done
