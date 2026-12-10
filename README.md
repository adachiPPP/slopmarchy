# slopmarchy ✦

A deliberately over-the-top parody site: "the arguably perfect AI-generated Linux desktop setup." It takes Omarchy's self-serious minimalism and drowns it in 212 gradients, a marquee, a fake desktop, confetti, and absolutely no taste.

## Run it

Open `index.html` directly in a browser, or serve the folder:

```sh
python3 -m http.server 8000
# then visit http://localhost:8000
```

No build step, no dependencies, no network requests for the site itself.

For a piped install (`curl -fsSL …/install.sh | sh`), the installer reads y/n from `/dev/tty` instead of stdin, and finds the dotfiles locally or downloads `dotfiles.tar.gz` from the same host. Upload `dotfiles.tar.gz` next to `install.sh` on `slopmarchy.adachip.dev`. For non-interactive use: `curl … | sh -s -- --yes`.

## What's inside

- `index.html` — all the sections and copy
- `styles.css` — the eye candy: animated auroras, glass panels, conic-gradient borders, grid floor, scanlines, noise, marquee, shimmer text, and responsive/reduced-motion rules
- `script.js` — particle canvas, cursor glow + trail, scroll reveals, 3D card tilt, magnetic buttons, typing terminal, counting stats, copy-to-clipboard, confetti/sparkles, scroll meter, theme cycler, and the floating **vibe controls** panel
- `install.sh` — real installer: backs up existing configs, installs the working dotfiles, then prints a few seconds of silly status lines. Run with `--yes` to skip the prompt, `--reload` to also run `hyprctl reload`.
- `dotfiles/` — **actually working** Hyprland / Waybar / Quickshell configs with 10,000 applicable themes, 28 wallpapers, real playerctl media, real weather and custom icons. See `dotfiles/README.md`.

Use the ✨ button in the bottom-right corner to randomize chaos, glow, blur, speed, and hue. The big **copy it** button copies the install command to your clipboard — nothing is executed by the website.

Parody only; not affiliated with Omarchy, DHH, or Arch Linux.
