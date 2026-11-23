# Running Carto alongside another rice

Carto shares this machine with [glyph-rice](https://github.com/Nebelung-cloud/glyph-rice).
Both are Hyprland + Quickshell, so they coexist cleanly: each gets its own
Hyprland config and its own Quickshell tree, and you pick one at the login
screen.

Nothing from Glyph's `install.sh` was run. See **Why not install.sh** below.

---

## Switching

**At login (the real switch).** Click the gear on the GDM password screen:

| Session | Rice |
|---|---|
| `Hyprland` | Carto — the cartographer's drafting table |
| `Hyprland (Glyph)` | Glyph — black, white dots, one red |

Each session loads its own Hyprland config, so keybinds, gaps, blur and window
rules all come from that rice.

**Mid-session (shell only).**

```
rice              # which rice is live
rice list         # every installed rice
rice switch glyph # swap the Quickshell shell without logging out
rice restart      # restart the current shell
```

`rice switch` swaps the **shell** — bar, launcher, panels. It cannot swap the
Hyprland config, because Glyph's is Lua and Hyprland does not hot-load a
different config file. For the full rice, log out and pick the other session.

---

## How it is wired

```
carto/
  shell/                        Carto's rice
  rices/glyph/                  Glyph, vendored fork (GPL-3.0, see UPSTREAM.md)
    config/quickshell/glyph/      the shell
    config/hypr/                  its Lua Hyprland config
    config/sddm/glyph/            the login theme

~/.config/quickshell/
    carto  -> carto/shell                            (rice.json)
    glyph  -> carto/rices/glyph/config/quickshell/glyph  (rice.json)
    rice   -> carto/rices/glyph/config/quickshell/rice   (the Rice GUI app)

~/.config/hypr/
    hyprland.lua      Carto's config (Hyprland 0.57 dropped hyprland.conf)
    carto-display.lua Carto's projector binds
    glyph-carto.lua   loads Glyph with Carto's keybinds  <- Glyph session entry
    user.lua -> carto/rices/glyph/config/hypr/user.lua

~/.local/bin/rice        -> carto/tools/bin/rice        (the switcher)
~/.local/bin/rice-glyph  -> carto/tools/bin/rice-glyph  (pins RICE_FORCE=glyph)
~/.local/state/rice/shell    which rice is current
```

Glyph is a **hard fork** as of upstream `35aa0c3` (v0.4.0). Upstream is not
tracked and will not be pulled; edit `rices/glyph/` directly. See
`rices/glyph/UPSTREAM.md` for provenance, licence and house style.

A rice is any directory under `~/.config/quickshell` containing `rice.json`.
Drop a third one in and `rice list` picks it up.

### Two details that matter

**The vendored Quickshell.** The system package is **0.2.0**; both rices need
**0.3.1**. `rice` runs the 0.3.1 build vendored at `tools/usr/bin/quickshell`.
Note that `tools/usr/bin/qs` is a symlink to the *system* binary — do not use
it.

**The iGPU pin.** `rice` carries the same GPU scrub as `run-quickshell.sh`, so
both rices render on Intel and never on the discrete GPU (AGENTS.md section 2).
`CARTO_ALLOW_DGPU=1` opts out.

### Local Glyph overrides

`~/.local/share/glyph/config/hypr/user.lua` — gitignored upstream, so
`git -C ~/.local/share/glyph pull` never clobbers it. It points Glyph at the
shared `rice` switcher, sets the browser to Firefox, and keeps Carto's
projector helpers on `CTRL+ALT+P` / `M` / `L` (`SUPER+P` is Glyph's own).

`~/.config/hypr/user.lua` is a symlink to that file, because Glyph's entry
point probes for it there. Carto's `hyprland.conf` never reads `.lua`, so it is
inert in that directory.

### GTK / terminal theming

Glyph ships `term/` with starship, btop, cava, fastfetch and GTK colours.
`rice` only ever replaces a **symlink or a missing file** — a real config you
wrote by hand is left alone. Carto has no `term/` and manages GTK through
`carto-set-mode`, so switching back to Carto removes the symlinks Glyph planted
and your real configs return.

---

## Why not `install.sh`

Glyph's installer is fine on a fresh machine and wrong for this one. It runs:

```
sudo pacman -Syu --needed "${PACMAN[@]}"
```

a **full system upgrade**. This machine is ~1250 packages behind, so that single
command would jump `linux 7.1.6 -> 7.3.5` and `nvidia-open 610.57 -> 620.73`
together — precisely the hybrid-graphics breakage AGENTS.md section 2 exists to
prevent. It also installs and enables **SDDM** (this machine uses GDM), writes
`/etc/sddm.conf.d/`, `/etc/udev/rules.d/`, runs `pacman -R` on PulseAudio
modules, and symlinks the whole of `~/.config/hypr` away — taking Carto's
config with it.

None of that is needed. Everything above was done by hand instead.

To update Glyph later:

```
git -C ~/.local/share/glyph pull     # safe: configs are symlinked, user.lua is gitignored
```

Never run its `install.sh`.
