#!/usr/bin/env sh
# slopmarchy vibe check — prints nonsense, changes nothing
short="${1:-}"
if [ "$short" = "--short" ]; then
  n=$(awk 'BEGIN{srand();print int(rand()*15)}')
  printf '%s%%\n' "$((85 + n))"
  exit 0
fi
printf '✨ vibe check: PASSED\n'
printf '  gradients: 212\n  themes: 10,000\n  keymaps: 47\n  taste: absent (expected)\n'
