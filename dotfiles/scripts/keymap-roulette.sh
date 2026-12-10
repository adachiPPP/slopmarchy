#!/usr/bin/env sh
# pick a keymap you will never learn
keys='SUPER+SPACE|SUPER+ENTER|CTRL+ALT+DELIGHT|SUPER+✨|ALT+F4EVER|SUPER+SHIFT+GLOW|CTRL+C+FAITH|SUPER+BACKSPACE|HYPER+ME|SUPER+TAB+TAB|CTRL+SUPER+AMEN|SUPER+DOTS|ALT+THEOPIAN|SUPER+NOTHING'
n=$(awk 'BEGIN{srand();print int(rand()*14)+1}')
printf '%s\n' "$keys" | tr '|' '\n' | sed -n "${n}p"
