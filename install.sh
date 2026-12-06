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
random() { awk 'BEGIN{srand();print int(rand()*1000000)}'; }
pick() { awk -v n="$1" 'BEGIN{srand();print int(rand()*n)+1}'; }

banner() {
  printf '\n'
  say "$MAG$BOLD" '   ✦  s l o p m a r c h y  ✦'
  say "$DIM" '   the arguably perfect AI-generated desktop setup'
  say "$DIM" '   omarchy, but with the safety off'
  printf '\n'
}

progress() {
  label="$1"
  delay="${2:-0.045}"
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
    i=$((i + $((1 + $(random) % 6))))
    [ "$i" -gt 100 ] && i=100
    sleep "$delay"
  done
  printf '\n'
}

spinner() {
  label="$1"
  ticks="${2:-30}"
  i=0
  while [ "$i" -lt "$ticks" ]; do
    case $((i % 4)) in 0) c='|' ;; 1) c='/' ;; 2) c='-' ;; 3) c='\\' ;; esac
    printf '\r  %b%s%b  %s' "$CYA" "$label" "$RST" "$c"
    sleep 0.05
    i=$((i + 1))
  done
  printf '\r  %b%s%b  ✓ done\n' "$GRN" "$label" "$RST"
}

bullshit_line() {
  r=$(pick 60)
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
    12) say "$CYA" '  → reading your dotfiles respectfully (we did not)' ;;
    13) say "$GRN" '  ✓ added a live horoscope to your status bar' ;;
    14) say "$DIM" '  → optimizing folders by deleting doubt' ;;
    15) say "$GRN" '  ✓ generated 10,000 themes, filed under final_final_v7' ;;
    16) say "$RED" '  ✖ fate: incompatible with good design — skipped' ;;
    17) say "$CYA" '  → installing RAM (the software kind)' ;;
    18) say "$DIM" '  → teaching Hyprland to follow you around' ;;
    19) say "$GRN" '  ✓ omarchy compatibility: 0% (intentional)' ;;
    20) say "$YEL" '  ! vibes exceeded recommended maximum — good' ;;
    21) say "$DIM" '  → generating commit message: fix glow (best effort)' ;;
    22) say "$GRN" '  ✓ installed 4,000 emojis and one (1) restraint' ;;
    23) say "$CYA" '  → consulting DHH… he is not involved, please stop asking' ;;
    24) say "$GRN" '  ✓ vibe check: PASSED ✨' ;;
    25) say "$DIM" '  → rotating color wheels 47 times for luck' ;;
    26) say "$GRN" '  ✓ installed 9,000 things you did not ask for' ;;
    27) say "$YEL" '  ! theme registry hallucinated 3 extra themes' ;;
    28) say "$CYA" '  → downloading more glow… glow already at maximum' ;;
    29) say "$DIM" '  → asking the model to name the theme… "wet asphalt 2"' ;;
    30) say "$GRN" '  ✓ keymap roulette enabled (SUPER + random key)' ;;
    31) say "$RED" '  ✖ restraint.so: no such file or directory' ;;
    32) say "$DIM" '  → generating wallpaper: cats, but cyberpunk, but again' ;;
    33) say "$GRN" '  ✓ blur applied to all windows, including the ones you like' ;;
    34) say "$CYA" '  → upgrading status bar with your horoscope and CPU feelings' ;;
    35) say "$YEL" '  ! 47 browser tabs open — installer is not judging, much' ;;
    36) say "$DIM" '  → writing /dev/null (we respect your files)' ;;
    37) say "$GRN" '  ✓ installed 212 gradients on top of 212 gradients' ;;
    38) say "$RED" '  ✖ taste: denied by policy' ;;
    39) say "$CYA" '  → compiling shaders for the concept of vibes' ;;
    40) say "$DIM" '  → generating theme for the theme for the theme' ;;
    41) say "$GRN" '  ✓ hyprland now follows you with sparkles' ;;
    42) say "$YEL" '  ! warning: screen brightness increased emotionally' ;;
    43) say "$DIM" '  → deleting common sense (dry run)' ;;
    44) say "$GRN" '  ✓ installed a font that is only emoji' ;;
    45) say "$CYA" '  → asking AI to summarize this install… "certainly!"' ;;
    46) say "$DIM" '  → generating 4K wallpaper of cat in Tokyo (again)' ;;
    47) say "$GRN" '  ✓ configured 47 keymaps you will discover by accident' ;;
    48) say "$RED" '  ✖ sleep schedule: removed' ;;
    49) say "$CYA" '  → contacting the vibe cloud… vibes are云端' ;;
    50) say "$DIM" '  → optimizing for maximum aesthetic throughput' ;;
    51) say "$GRN" '  ✓ installed neon on everything, including the logs' ;;
    52) say "$YEL" '  ! gradient count exceeds what your monitor can feel' ;;
    53) say "$DIM" '  → generating random bullshit… this is that' ;;
    54) say "$GRN" '  ✓ system now 0.3ms faster than doing nothing' ;;
    55) say "$CYA" '  → asking model to retire… model declined' ;;
    56) say "$DIM" '  → installing 10,000 themes into a theme for themes' ;;
    57) say "$GRN" '  ✓ pulseaudio now plays the sound of purple' ;;
    58) say "$YEL" '  ! warning: vibes may become self-aware' ;;
    59) say "$DIM" '  → generating cat wallpaper with extra neon' ;;
    60) say "$GRN" '  ✓ absolutely nothing was changed, very professionally' ;;
  esac
}

bullshit() {
  count="$1"
  delay="${2:-0.15}"
  n=1
  while [ "$n" -le "$count" ]; do
    bullshit_line
    sleep "$delay"
    n=$((n + 1))
  done
}

download_chunks() {
  i=1
  while [ "$i" -le 30 ]; do
    size=$(((random % 900) + 100))
    r=$(pick 8)
    case "$r" in
      1) name='gradients.pack' ;;
      2) name='themes.tar.zst' ;;
      3) name='keymaps.bin' ;;
      4) name='wallpaper-cat-4k.webp' ;;
      5) name='vibes.model' ;;
      6) name='glow.lib' ;;
      7) name='taste.deleted' ;;
      8) name='horoscope.service' ;;
    esac
    say "$DIM" "  ↓ chunk $(printf '%02d' "$i")  ${size}kb  $name"
    sleep 0.22
    i=$((i + 1))
  done
}

generate_themes() {
  i=1
  while [ "$i" -le 18 ]; do
    t=$(pick 10)
    case "$t" in
      1) name='neon midnight' ;; 2) name='wet asphalt 2' ;; 3) name='catppuccin but louder' ;;
      4) name='tokyo rain (ai)' ;; 5) name='purple haze deluxe' ;; 6) name='terminal sunshine' ;;
      7) name='glass regret' ;; 8) name='glow mode: yes' ;; 9) name='3am browser tab' ;;
      10) name='omarchy-incompatible' ;;
    esac
    n=$((i * 713))
    say "$GRN" "  ✓ theme $(printf '%05d' "$n"): $name"
    sleep 0.33
    i=$((i + 1))
  done
}

train_keymaps() {
  i=1
  while [ "$i" -le 18 ]; do
    k=$(pick 14)
    case "$k" in
      1) key='SUPER+SPACE' ;; 2) key='SUPER+ENTER' ;; 3) key='CTRL+ALT+DELIGHT' ;;
      4) key='SUPER+✨' ;; 5) key='ALT+F4EVER' ;; 6) key='SUPER+SHIFT+GLOW' ;;
      7) key='CTRL+C+FAITH' ;; 8) key='SUPER+BACKSPACE' ;; 9) key='HYPER+ME' ;;
      10) key='SUPER+TAB+TAB' ;; 11) key='CTRL+SUPER+AMEN' ;; 12) key='SUPER+DOTS' ;;
      13) key='ALT+THEOPIAN' ;; 14) key='SUPER+NOTHING' ;;
    esac
    say "$CYA" "  → binding $key → absolutely something"
    sleep 0.28
    i=$((i + 1))
  done
}

wallpaper_preview() {
  i=0
  while [ "$i" -lt 10 ]; do
    printf '\r  '
    j=0
    while [ "$j" -lt 28 ]; do
      g=$(pick 5)
      case "$g" in 1) ch='█' ;; 2) ch='▓' ;; 3) ch='▒' ;; 4) ch='░' ;; 5) ch='✦' ;; esac
      printf '%s' "$ch"
      j=$((j + 1))
    done
    sleep 0.28
    i=$((i + 1))
  done
  printf '\n'
  say "$GRN" '  ✓ cat in cyberpunk Tokyo generated (again)'
}

ai_reasoning() {
  i=1
  while [ "$i" -le 22 ]; do
    r=$(pick 12)
    case "$r" in
      1) tok='def' ;; 2) tok='vibe' ;; 3) tok='await' ;; 4) tok='gradient(' ;;
      5) tok='while True' ;; 6) tok='glow++' ;; 7) tok='hallucinate' ;; 8) tok='taste=null' ;;
      9) tok='assert vibes' ;; 10) tok='import neon' ;; 11) tok='yield ✨' ;; 12) tok='regenerate' ;;
    esac
    say "$DIM" "  ... token $(printf '%02d' "$i"): $tok"
    sleep 0.24
    i=$((i + 1))
  done
}

final_checks() {
  i=1
  while [ "$i" -le 16 ]; do
    r=$(pick 6)
    case "$r" in
      1) say "$GRN" '  ✓ vibes: maximum' ;;
      2) say "$GRN" '  ✓ gradients: 212' ;;
      3) say "$GRN" '  ✓ keymaps: 47' ;;
      4) say "$GRN" '  ✓ themes: 10,000' ;;
      5) say "$GRN" '  ✓ taste: successfully removed' ;;
      6) say "$GRN" '  ✓ omarchy: thoroughly mocked' ;;
    esac
    sleep 0.22
    i=$((i + 1))
  done
}

main() {
  banner
  say "$BOLD" '  omarchy detected on this system.'
  say "$DIM" '  (we inferred this from your impeccable taste.)'
  printf '\n'
  printf '  this will add 212 gradients, 10,000 themes, and 47 keymaps.\n'
  printf '  it will also take approximately one minute of your life.\n'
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
  progress 'downloading cat wallpapers'
  progress 'training keymaps'
  progress 'blurring everything'
  progress 'hallucinating config'
  progress 'finalizing slop'

  printf '\n'
  say "$DIM" '  downloading packages (metaphorically)…'
  download_chunks
  printf '\n'

  say "$DIM" '  installing packages (still metaphorically)…'
  bullshit 34 0.18
  printf '\n'

  spinner 'compiling glow shaders' 44
  spinner 'generating 10,000 themes' 44
  spinner 'training the keymap' 44
  spinner 'removing restraint' 44
  printf '\n'

  say "$DIM" '  generating themes…'
  generate_themes
  printf '\n'

  say "$DIM" '  binding keymaps…'
  train_keymaps
  printf '\n'

  say "$DIM" '  generating wallpaper preview…'
  wallpaper_preview
  printf '\n'

  say "$DIM" '  AI is thinking…'
  ai_reasoning
  printf '\n'

  say "$DIM" '  more installation nonsense…'
  bullshit 30 0.18
  printf '\n'

  say "$DIM" '  final verification…'
  final_checks
  progress 'verifying vibes'
  printf '\n'

  say "$GRN$BOLD" '  ✅ slopmarchy is installed.'
  say "$MAG" '     your desktop is now objectively louder. you'"'"'re welcome.'
  printf '\n'
  say "$DIM" '  ps: HAHAHAHA THIS IS ACTUALLY A JOKE HAHAH BWAHAHHA anyways dont forget to smile'
  printf '\n'
}

main "$@"
