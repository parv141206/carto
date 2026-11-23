-- =============================================================================
-- Glyph, with Carto's keybindings.
--
-- Glyph registers most of its binds from the `vars.kb*` table in
-- variables.lua, and it does that BEFORE user.lua is loaded. Re-binding a key
-- from user.lua therefore leaves BOTH binds live and both fire. So this file
-- loads variables.lua first, rewrites the keys, and only then hands over to
-- Glyph's real entry point.
--
-- Pure Carto-side file: nothing in ~/.local/share/glyph is modified, so
-- `git -C ~/.local/share/glyph pull` stays clean.
-- =============================================================================

local glyph = os.getenv("HOME") .. "/projects/carto/rices/glyph/config/hypr"
package.path = glyph .. "/?.lua;" .. glyph .. "/?/init.lua;" .. package.path

local vars = require("variables")

-- Glyph's env.lua sets QT_QPA_PLATFORMTHEME=qtengine, which is not installed
-- on this machine, so Qt apps got no theming at all. qt6ct-kde is installed
-- and already points at ~/.config/qt6ct/colors/matugen.conf, which Rules.gtk()
-- writes, so Qt follows the palette and the light/dark switch like GTK does.
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-- Apps, as Carto launches them
vars.terminal     = "kitty"
vars.browser      = "firefox"
vars.fileExplorer = "nautilus"

-- Carto's keys. Each of these also FREES the key Glyph had it on, which is
-- what lets user.lua bind that key without a duplicate.
vars.kbTerminal      = "SUPER + Return"      -- was SUPER + Q
vars.kbBrowser       = "SUPER + B"           -- was SUPER + W  (frees W for wallpaper)
vars.kbMoveWinToWs   = "SUPER + SHIFT"       -- was SUPER + ALT (numbers)
vars.kbLock          = "SUPER + CTRL + L"    -- was SUPER + L  (frees L for focus-right)
vars.kbSpecialWs     = "SUPER + grave"       -- was SUPER + S  (frees S for togglesplit)
vars.kbEditor        = "SUPER + SHIFT + E"   -- was SUPER + SHIFT + K (frees K for move-up)

-- Hand over to Glyph. It requires user.lua last, where the remaining Carto
-- binds are added.
dofile(glyph .. "/hyprland.lua")
