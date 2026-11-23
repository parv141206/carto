# Glyph — vendored fork

This tree is a fork of **glyph-rice** by Nebelung-cloud, vendored into Carto so
both rices live in one repository.

| | |
|---|---|
| Upstream | https://github.com/Nebelung-cloud/glyph-rice |
| Forked at | `35aa0c3` — "Prepare Glyph v0.4.0 for release" |
| Forked on | 2026-11-23 |
| Licence | **GPL-3.0** — see `LICENSE` in this directory |

Carto itself carries no licence file. This subtree is GPL-3.0 and stays that
way: if Carto is ever published, that has to be stated.

## Not a mirror

This is a hard fork. Upstream is not tracked and will not be pulled. Edit these
files directly — they are the live config, symlinked into place:

```
~/.config/quickshell/glyph -> rices/glyph/config/quickshell/glyph
~/.config/quickshell/rice  -> rices/glyph/config/quickshell/rice
~/.config/hypr/user.lua    -> rices/glyph/config/hypr/user.lua
```

Hyprland loads `~/.config/hypr/glyph-carto.lua`, a Carto-side wrapper that
rewrites Glyph's `vars.kb*` keybind table and then hands over to
`rices/glyph/config/hypr/hyprland.lua`.

## `install.sh` is deliberately absent

Upstream's installer was NOT vendored. It runs `sudo pacman -Syu` (a full
system upgrade), installs and enables SDDM, removes PulseAudio modules, writes
to `/etc/udev/rules.d` and symlinks the whole of `~/.config/hypr` away. None of
that is wanted here, and on this machine it would have taken the NVIDIA driver
and kernel with it. Everything it does that we want was done by hand; see
`../../RICES.md`.

## Where things live

| Path | What |
|---|---|
| `config/quickshell/glyph/` | the shell: bar, launcher, quick settings, deck, lock |
| `config/quickshell/glyph/Theme.qml` | design tokens — greys, accent, fonts, motion |
| `config/quickshell/glyph/components/` | the widget kit: Num, Ring, Seg, Orb, Dm, Notch… |
| `config/quickshell/glyph/settings/Rules.qml` | settings store → `~/.config/demonshot/rules.json` |
| `config/hypr/` | Lua Hyprland config |
| `config/sddm/glyph/` | the login theme (copied to `/usr/share/sddm/themes/glyph`) |
| `config/fonts/` | Doto, Space Grotesk, Space Mono |

## House style

Keep new work in the same language as the rest:

- Colours only from `Theme`: `bg s1 s2 s3 mute grey fg`, plus `accent` and `red`.
- **`accent` is for at most one thing on screen, and only something live.**
  That restraint is the whole look; upstream says so in the source.
- Fonts: `Theme.dot` (Doto) for digits and short words, never below 26px;
  `Theme.ui` for prose; `Theme.mono` for caps labels; `Theme.nf` for icons.
- Motion: `Theme.glide` and `Theme.t` (350ms). Nothing bespoke.
- Build from `components/` before writing a new primitive.
