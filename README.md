# Carto

A Hyprland + Quickshell (Qt 6 / QML) desktop for Arch Linux, built around a
cartographer's drafting table: a textured frame, a ruled chart grid, and
drawers that snap to the grid.

![Carto](carto_preview.png)

This repository holds two rices that share one machine:

| Rice | What it is | Where |
|---|---|---|
| **Carto** | the drafting-table shell | `shell/`, `config/`, `tools/` |
| **Glyph** | black, white dots, one red | `rices/glyph/` |

Pick one at the login screen (`Hyprland` or `Hyprland (Glyph)`), or swap the
shell mid-session with `rice switch glyph` / `rice switch carto`. See
[RICES.md](RICES.md) for details.

## Credits: Glyph

**Glyph is not my work.** The `rices/glyph/` tree is taken (forked) from
[**glyph-rice**](https://github.com/Nebelung-cloud/glyph-rice) by
[Nebelung-cloud](https://github.com/Nebelung-cloud). Full credit for Glyph's
design and code goes to its author; I only made local changes on top of it.
The fork point and what changed are recorded in
[rices/glyph/UPSTREAM.md](rices/glyph/UPSTREAM.md).

Glyph is licensed under **GPL-3.0** (see [rices/glyph/LICENSE](rices/glyph/LICENSE)),
and that licence still applies to everything under `rices/glyph/`.

## GTK theming

GTK colours can be handed to [Rewaita](https://github.com/SwordPuffin/Rewaita):
pick the `rewaita` GTK mode in Glyph's prefs and neither rice touches
`gtk.css`; Hyprland starts `rewaita --background` so it follows light/dark.
