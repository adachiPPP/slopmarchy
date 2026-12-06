#!/usr/bin/env sh
# slopmarchy installer — the arguably perfect AI-generated desktop setup.
# IMPORTANT: this is a joke. It does not modify your system. It just talks a lot.

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  BOLD='\033[1m'; MAG='\033[35m'; CYA='\033[36m'; GRN='\033[32m'
  RED='\033[31m'; YEL='\033[33m'; DIM='\033[2m'; RST='\033[0m'
else
  BOLD=''; MAG=''; CYA=''; GRN=''; RED=''; YEL=''; DIM=''; RST=''
fi

say() { printf '%b%s%b\n' "$1" "$2" "$RST"; }
pause() { sleep "${1:-0.4}"; }

clear_screen() { printf '\033[2J\033[H' 2>/dev/null || true; }

banner() {
  printf '\n'
  say "$MAG$BOLD" '   ✦  s l o p m a r c h y  ✦'
  say "$DIM" '   the arguably perfect AI-generated desktop setup'
  say "$DIM" '   omarchy, but with the safety off'
  printf '\n'
}

random() { awk 'BEGIN{srand();print int(rand()*1000000)}'; }
pick() { awk -v n="$1" 'BEGIN{srand();print int(rand()*n)+1}'; }

progress() {
  label="$1"
  bar=''
  i=0
  while [ "$i" -lt 100 ]; do
    filled=$((i / 5))
    while [ ${#bar} -lt "$filled" ]; do bar="${bar}█"; done
    pad=$((20 - ${#bar}))
    [ "$pad" -lt 0 ] && pad=0
    printf '\r  %b%s%b  %3d%% [' "$CYA" "$label" "$RST" "$i"
    printf '%s' "$bar"
    j=0
    while [ "$j" -lt "$pad" ]; do printf '·'; j=$((j + 1)); done
    printf ']'
    i=$((i + $((1 + $(random) % 7))))
    [ "$i" -gt 100 ] && i=100
    sleep 0.025
  done
  printf '\n'
}

bullshit() {
  count="$1"
  n=1
  while [ "$n" -le "$count" ]; do
    r=$(pick 24)
    case "$r" in
      1)  say "$GRN" '  ✓ downloaded 212 gradients (maximal setting)' ;;
      2)  say "$YEL" '  ! warning: taste module not found — continuing anyway' ;;
      3)  say "$DIM" '  → generating a new theme for your theme…' ;;
      4)  say "$GRN" '  ✓ trained keymap on 47 shortcuts you will forget' ;;
      5)  say "$CYA" '  → asking the AI if this is a good idea… it said yes' ;;
      6)  say "$DIM" '  → compiling vibes (this is normal)' ;;
      7)  say "$GRN" '  ✓ installed wallpaper: cat in cyberpunk Tokyo (4K)' ;;
      8)  say "$RED" '  ✖ error: common sense not installed (optional)' ;;
      9)  say "$DIM" '  → touching grass (simulated)' ;;
      10) say "$GRN" '  ✓ blurred 100% of your soul' ;;
      11) say "$YEL" '  ! keymap conflict resolved by adding another keymap' ;;
      12) say "$CYA" '  → reading your dotfiles very respectfully (we did not)' ;;
      13) say "$GRN" '  ✓ added a live horoscope to your status bar' ;;
      14) say "$DIM" '  → optimizing folder structure by deleting doubt' ;;
      15) say "$GRN" '  ✓ generated 10,000 themes, filed under "final_final_v7"' ;;
      16) say "$RED" '  ✖ fate: incompatible with good design — skipped' ;;
      17) say "$CYA" '  → installing RAM (the software kind)' ;;
      18) say "$DIM" '  → teaching Hyprland to follow you around' ;;
      19) say "$GRN" '  ✓ omarchy compatibility: 0% (intentional)' ;;
      20) say "$YEL" '  ! vibes exceeded recommended maximum — good' ;;
      21) say "$DIM" '  → generating commit message: "fix glow (best effort)"' ;;
      22) say "$GRN" '  ✓ installed 4,000 emojis and one (1) restraint' ;;
      23) say "$CYA" '  → consulting DHH… he is not involved, please stop asking' ;;
      24) say "$GRN" '  ✓ vibe check: PASSED ✨' ;;
    esac
    n=$((n + 1))
  done
}

main() {
  banner
  say "$BOLD" '  omarchy detected on this system.'
  say "$DIM" '  (we inferred this from your impeccable taste.)'
  printf '\n'
  printf '  this will add 212 gradients, 10,000 themes, and 47 keymaps.\n'
  printf '  continue? [y/N] '
  read -r answer
  if [ "$answer" = 'y' ] || [ "$answer" = 'Y' ] || [ "$answer" = 'yes' ]; then
    say "$GRN" '  excellent. no further questions.'
  else
    say "$YEL" '  too late. we already generated a theme for your refusal.'
  fi
  printf '\n'

  say "$DIM" '  running preflight checks…'
  pause 0.3
  say "$GRN" '  ✓ taste detected: absent (expected)'
  say "$GRN" '  ✓ GPU feelings: valid'
  say "$GRN" '  ✓ browser tabs: 47 (all needed)'
  say "$GRN" '  ✓ safety: off'
  printf '\n'

  progress 'fetching vibes'
  progress 'compiling aesthetics'
  progress 'generating themes'
  printf '\n'

  say "$DIM" '  installing packages (metaphorically)…'
  bullshit 9
  printf '\n'

  progress 'finalizing'
  printf '\n'
  say "$GRN$BOLD" '  ✅ slopmarchy is installed.'
  say "$MAG" '     your desktop is now objectively louder. you'"'"'re welcome.'
  printf '\n'
  say "$DIM" '  ps: this script changed nothing on your system. it is a website joke.'
  say "$DIM" '      please do not pipe random scripts into sh — not even ours.'
  printf '\n'
}

main "$@"
