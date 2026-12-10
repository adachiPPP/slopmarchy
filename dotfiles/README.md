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
  Shell.qml          rounded top bar, bottom eq strip, desktop widgets
  ControlCenter.qml  Noctalia-style control center (12+ fake pages)
  AppLauncher.qml    Noctalia-style app launcher with search/tabs/grid
  Icons.qml          25 hand-drawn neon SVG icons, embedded as data URIs
  Paths.qml          generated absolute path to helper scripts
icons/               source SVGs for the icon set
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

- `Shell.qml` uses `ShellRoot` + `WlrLayershell` and was tested with Quickshell 0.3.x. Launch it with `qs -p ~/.config/quickshell/Shell.qml` (or `qs -p ~/slopmarchy/dotfiles/quickshell/Shell.qml` from the source tree). A Qt-version-mismatch warning from `qs` is a packaging issue, not this config.
- The top bar, bottom strip, and desktop widgets are instantiated with `Variants { model: Quickshell.screens }` — one set per connected monitor, and they follow monitors as they're plugged/unplugged.
- Click the bar to open the control center; click the 🔍 pill to open the app launcher. Escape/✖ closes them. Launcher tiles call real executables; joke tiles just close the launcher.
- Media page controls call real `playerctl` commands via `scripts/music.sh` (previous, next, play/pause, stop, seek ±5s, volume up/down). Metadata is polled every 5s and shown in the bar.
- Wallpaper page lists 28 wallpapers (25 generated SVGs + 3 from Downloads) with real thumbnails and applies the selected one via `scripts/set-wallpaper.sh` (starts hyprpaper if needed, falls back to swaybg; never reloads Hyprland).
- **Themes page is real**: type a number 1–10000, use the slider, previous/next or random, then apply. `scripts/apply-theme.sh` writes the active `source = ...` into `hypr/themes.conf`, recolors waybar and runs `hyprctl reload` (no session kill).
- Home page shows the live clock, live weather from Open-Meteo, and real album art/metadata from playerctl.
- The control center has a **Settings** page where you type a real **country** and **state/city**; the Weather page fetches live data from Open-Meteo (no API key) via `scripts/weather.sh`. Requires network access; it shows an error instead of fake numbers when offline.
- Desktop widgets (clock, audio visualizer, wallpaper preview, AI status) live on the background layer and don't steal keyboard focus.
- Waybar config is plain JSON (no comments), with modules pointing at the joke scripts.
- Hyprland config uses common directives, but sourcing it will change your workspace names, keybinds, borders, blur, and window rules — that's the point. Opt in deliberately.
- Omarchy compatibility: 0%. Cookies: fake.
