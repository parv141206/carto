-- =============================================================================
-- Carto display / presentation keybinds.
--
-- Required from hyprland.lua. These work even if the Carto shell is not
-- running, so a projector can always be driven from the keyboard.
--
-- To disable: comment out the `require("carto-display")` line in hyprland.lua
-- and run `hyprctl reload`.
-- =============================================================================

-- Catch-all so any newly plugged screen lights up immediately.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Super+P          cycle mirror -> extend -> external only -> laptop only
-- Super+Shift+P    presentation mode ON  (mirror, no sleep, HDMI audio)
-- Super+Ctrl+P     presentation mode OFF
-- Super+Shift+M    mirror now
-- Super+Shift+E    extend to the right
-- Super+Shift+L    laptop only (panic button: always gets you back)
hl.bind("SUPER + P",         hl.dsp.exec_cmd("carto-display cycle"))
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("carto-display present on"))
hl.bind("SUPER + CTRL + P",  hl.dsp.exec_cmd("carto-display present off"))
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd("carto-display mirror"))
hl.bind("SUPER + SHIFT + E", hl.dsp.exec_cmd("carto-display extend right"))
hl.bind("SUPER + SHIFT + L", hl.dsp.exec_cmd("carto-display internal"))
