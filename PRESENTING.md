# Presenting on a projector or smart board

Short version for the day: **plug in → the Displays panel opens by itself → click
START PRESENTATION.** Everything below is the detail behind that, plus what to
do if the room fights back.

---

## Before you leave

Run the pre-flight check:

```
carto-doctor
```

It walks the whole chain — session, GPUs, connectors, Hyprland's DRM backend,
the screen-sharing portal, PipeWire, audio routing — and tells you what is
broken and how to fix it. `carto-doctor --fix` additionally starts any portal
or PipeWire service that should be running.

Expect `warn no external display plugged in right now` at home. That one is
fine. Anything printed as **FAIL** is not.

If you can, **test with a real HDMI cable once before the day.** A monitor, a
TV, anything. The one thing this setup cannot rehearse without hardware is the
actual mode negotiation with the room's screen.

---

## In the room

### 1. Plug the cable in

The Displays panel opens on its own the moment a cable is detected. If it does
not, click the **󰍺 screen icon** in the right-hand frame.

### 2. Pick a layout

| Button | What you get |
|---|---|
| **START PRESENTATION** | Mirror + no sleep + notifications held + audio to HDMI. **Use this one.** |
| Mirror | Same picture on both screens |
| Extend | Second desktop to the right (notes on the laptop, slides on the board) |
| External only | Laptop panel off |
| Laptop only | External off — the panic button |

**START PRESENTATION** is the one to press. It does four things people forget:

- mirrors at a mode projectors actually accept (1920×1080@60 where offered),
- stops the machine idling, blanking or suspending mid-talk,
- holds notifications so your messages do not land on the big screen,
- moves audio to the HDMI sink so the room's speakers work.

Press it again to come out of presentation mode.

### 3. If the screen stays black

Work down this list:

1. **Check the input source on the screen itself.** HDMI 1 vs HDMI 2 is the
   single most common cause. Nothing on the laptop can fix it.
2. Press **Super+P** to cycle layouts: mirror → extend → external only →
   laptop only. One of them will usually take.
3. Open a terminal and run `carto-display status`. It prints every connector,
   whether a cable is seen, and what Hyprland is driving.
4. Force a safe mode: `carto-display external` drives the external screen
   alone at a conservative resolution.
5. **Super+Shift+L** always brings you back to the laptop panel alone.

---

## Keyboard fallbacks (work without the Carto shell)

These are bound in `~/.config/hypr/carto-display.conf` and call the
`carto-display` script directly, so they still work if the shell has crashed.

| Keys | Action |
|---|---|
| `Super+P` | Cycle mirror → extend → external only → laptop only |
| `Super+Shift+P` | Presentation mode ON |
| `Super+Ctrl+P` | Presentation mode OFF |
| `Super+Shift+M` | Mirror now |
| `Super+Shift+E` | Extend to the right |
| `Super+Shift+L` | **Laptop only — the panic button** |

From a terminal:

```
carto-display status            # what is connected and what is being driven
carto-display mirror
carto-display extend right
carto-display external          # external only
carto-display internal          # laptop only
carto-display present on|off
carto-display audio             # move sound to the HDMI sink
carto-display audio <id>        # or pick a sink by id
```

To disable all of this, delete the `source = ~/.config/hypr/carto-display.conf`
line from `hyprland.conf` and run `hyprctl reload`.

---

## Screen sharing (Zoom, Teams, Meet, browsers)

Already verified working on this machine: the Hyprland portal is running and
the ScreenCast interface answers on the session bus.

When you hit "Share screen", a **Hyprland picker** appears asking which output
or window to share. That dialog is the portal — if you never see it, screen
sharing is not wired up and `carto-doctor` will say so.

Notes that matter in practice:

- **Share the screen, not the window**, when mirroring. Window capture can miss
  the compositor's overlays.
- In **Firefox**, pick the monitor entry in the portal dialog. It works out of
  the box.
- In **Chrome/Chromium/Edge**, screen sharing needs the PipeWire backend. It is
  on by default in current versions; if the picker never appears, enable
  `chrome://flags/#enable-webrtc-pipewire-capturer` and restart the browser.
- **Electron apps** (Teams, Slack, Discord) need Wayland hints. This machine
  already sets `ELECTRON_OZONE_PLATFORM_HINT=auto` in `hyprland.conf`.
- If an app refuses outright, **use the browser version** instead. Meet, Teams
  and Zoom all work in Firefox on this setup.

---

## How the hardware is wired (why this needed work at all)

```
card2  i915    eDP-1      the laptop panel
card2  i915    DP-1       USB-C DisplayPort alt mode
card1  nvidia  HDMI-A-1   the physical HDMI port
```

**The HDMI port is wired to the discrete NVIDIA GPU**, not the Intel one that
draws the desktop. That is why this is more fragile under Hyprland than it was
under GNOME, which handled the hand-off silently.

The good news: `nvidia_drm modeset=1` is already set in
`/etc/modprobe.d/nvidia.conf`, and Hyprland registers **both** GPUs at startup
(`carto-doctor` checks this and prints `Hyprland registered 2 GPUs`). So the
HDMI port is reachable. Nothing here touches drivers, modules or packages.

Two things would break it, and `carto-doctor` watches for both:

- **`AQ_DRM_DEVICES` pinned to the Intel card.** If that variable ever names
  only `card2`, Hyprland will never see the HDMI port. It is currently unset,
  which is correct.
- **A missing catch-all monitor rule.** `monitor = , preferred, auto, 1` is what
  makes a newly plugged screen light up without being configured first. It is
  present in both `hyprland.conf` and `carto-display.conf`.

---

## Multi-monitor and the Carto frame

Carto draws its frame, chart grid and clock on **every** connected screen. In
extend mode the projector gets its own full drafting frame rather than a bare
desktop.

Drawers (settings, Wi-Fi, this Displays panel) open on one screen only — they
are modal surfaces, and duplicating them onto the projector would mean the room
watches you fiddle with Wi-Fi settings.
