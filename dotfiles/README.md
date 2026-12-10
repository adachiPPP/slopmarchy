# slopmarchy dotfiles ✦

Bloated Hyprland / Waybar / Quickshell configs with **10,000 themes**, 47 keymaps, 212 gradients, and absolutely no restraint.

## SAFETY FIRST

`install.sh` now **backs up first, then overwrites**:

- Existing `~/.config/hypr`, `~/.config/waybar`, and `~/.config/quickshell` are copied to a timestamped folder under `~/.config-backup/`.
- The pack's `hypr/`, `waybar/`, and `quickshell/` are then copied into `~/.config/`, overwriting matching files.
- The full asset pack (themes, scripts, wallpapers) also lives at `~/.config/slopmarchy/`, which is where the configs source from.
- It does **not** kill your session, restart waybar, or run `hyprctl reload`. Reloading is opt-in.

## Run it

Run `install.sh` directly — it asks `continue? [y/N]` before touching anything:

```sh
sh install.sh            # prompts y/n, then backup + overwrite
sh install.sh --reload   # same, then `hyprctl reload` (opt-in)
printf 'y\n' | sh install.sh   # non-interactive yes
```

`run.sh` is just a thin wrapper that forwards arguments to `install.sh`.

Answering anything other than `y`/`yes` aborts with no changes. No process is ever killed; `hyprctl reload` only runs with `--reload`.

You can restore from the newest backup with:

```sh
cp -R ~/.config-backup/<timestamp>/hypr ~/.config/
cp -R ~/.config-backup/<timestamp>/waybar ~/.config/
cp -R ~/.config-backup/<timestamp>/quickshell ~/.config/
```

## What's inside

```
hypr/
  hyprland.conf      main config, sources the rest
  keybinds.conf      47 keybinds (as advertised)
  windowrules.conf   dozens of window/layer rules
  animations.conf    40 bezier curves for no reason
  themes.conf        picks one of the 10,000 themes
waybar/
  config             JSON config with 30+ modules
  style.css          huge neon/glass/animated stylesheet
quickshell/
  Shell.qml          top bar, bottom eq bars, overlay panel
scripts/
  vibe-check.sh, horoscope.sh, keymap-roulette.sh,
  wallpaper-sleep.sh, vibe-daemon.sh, theme-roulette.sh
themes/
  theme-00001.conf … theme-10000.conf
wallpapers/
  12 "4K AI cat in cyberpunk Tokyo" SVGs
generate-themes.sh   regenerates all 10,000 themes (idempotent)
install.sh           backup-then-overwrite installer
run.sh               install now, optional `--reload` flag
```

All scripts print joke output; they don't set wallpapers, change configs, or poke at your session.

## Themes

Pick one manually:

```sh
sh ~/.config/slopmarchy/scripts/theme-roulette.sh
# prints: source = /home/you/.config/slopmarchy/themes/theme-04269.conf
```

Paste that line into `hypr/themes.conf` (which already sources one theme). Regenerate all 10,000 with:

```sh
sh generate-themes.sh
```

## Notes

- Quickshell APIs vary between versions; `Shell.qml` is a maximalist joke config and may need small adjustments for your Quickshell build.
- Waybar config is plain JSON (no comments), with modules pointing at the joke scripts.
- Hyprland config uses common directives, but sourcing it will change your workspace names, keybinds, borders, blur, and window rules — that's the point. Opt in deliberately.
- Omarchy compatibility: 0%. Cookies: fake.
