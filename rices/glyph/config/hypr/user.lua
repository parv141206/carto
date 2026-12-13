-- Local overrides for the Glyph rice on this machine.
-- Gitignored upstream, so `git pull` in ~/.local/share/glyph never clobbers it.
--
-- Loaded last, after every hyprland/*.lua module, so anything set here wins.

local vars = require("variables")

-- The rice switcher lives in the Carto checkout, not in glyph's own tree: it
-- runs the vendored quickshell 0.3.1 (the system package is 0.2.0, too old for
-- either rice) and keeps the iGPU pin from Carto's AGENTS.md section 2.
vars.rice    = os.getenv("HOME") .. "/.local/bin/rice-glyph"
vars.lockCmd = vars.rice .. " lock"
vars.relockCmd = vars.rice .. " relock"

-- Apps that actually exist here.
vars.browser = "firefox"

-- Carto's projector / HDMI helpers, so the smart-board workflow survives a
-- mood swing. SUPER+P and SUPER+SHIFT+P are already Glyph's (pact, pin), so
-- these sit on CTRL+ALT.
hl.bind("CTRL + ALT + P", hl.dsp.exec_cmd("carto-display cycle"))
hl.bind("CTRL + ALT + M", hl.dsp.exec_cmd("carto-display mirror"))
hl.bind("CTRL + ALT + L", hl.dsp.exec_cmd("carto-display internal"))

-- Panel at native 1:1. Glyph's hyprland.lua uses scale = "auto", which picks
-- 1.5 on this 1920x1080 panel and makes everything oversized.
hl.monitor({ output = "eDP-1", mode = "1920x1080@120.00", position = "0x0", scale = 1 })


-- =============================================================================
-- Carto keybindings.
--
-- The keys these occupy were freed in glyph-carto.lua by moving Glyph's own
-- bind off them, so none of these double up.
-- =============================================================================

-- Apps
-- Wallpapers: Glyph's own picker on both keys. SUPER + W is free because
-- glyph-carto.lua moved the browser to SUPER + B; SUPER + SHIFT + W is
-- Glyph's own hardcoded bind, so it is left alone rather than bound twice.
hl.bind("SUPER + W", hl.dsp.global("shell:wall"))

-- Hide the bar and reveal it by hovering its edge. Not fullscreen: the
-- window keeps its exclusive zone, so nothing reflows and the gap stays.
hl.bind("SUPER + SHIFT + F", hl.dsp.global("shell:barPeek"))

-- Split toggle (SUPER + S, freed from Glyph's special workspace)
hl.bind("SUPER + S", hl.dsp.layout("togglesplit"))

-- Vim-key focus. SUPER + L is free because the lock moved to SUPER + CTRL + L.
hl.bind("SUPER + H", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + J", hl.dsp.focus({ direction = "down" }))
hl.bind("SUPER + K", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + L", hl.dsp.focus({ direction = "right" }))

-- Vim-key window moves. SUPER + SHIFT + L is deliberately NOT bound: Glyph
-- hardcodes suspend there and a second bind on it would fire as well. Use
-- SUPER + SHIFT + Right, which Glyph already provides.
hl.bind("SUPER + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind("SUPER + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
hl.bind("SUPER + SHIFT + K", hl.dsp.window.move({ direction = "up" }))

-- Huion pen tablet: map the whole pad to the laptop screen only, so it isn't
-- split across the Android extended display (TAB-1). Use "current" instead
-- to follow whichever monitor is focused.
hl.config({ input = { tablet = { output = "eDP-1" } } })
