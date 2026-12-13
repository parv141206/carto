-- ==============================================================================
-- CARTO — Hyprland Configuration (Lua)
-- Display: 1920x1080 @ 120Hz | Zero Borders | Zero Gaps | Strict Grid
--
-- Hyprland 0.57 dropped the old hyprland.conf format entirely. This is a
-- straight port of the previous config; the original is kept next to it as
-- hyprland.conf.pre-lua for reference.
-- ==============================================================================

local home = os.getenv("HOME")

-- 1. ENVIRONMENT VARIABLES
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_PICTURES_DIR", home .. "/Pictures")
hl.env("XDG_VIDEOS_DIR", home .. "/Videos")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- NVIDIA PRIME offload. Untouched from the original config: the dGPU stays
-- reserved for `prime-run <command>` (AGENTS.md section 2).
hl.env("__NV_PRIME_RENDER_OFFLOAD", "1")
hl.env("__NV_PRIME_RENDER_OFFLOAD_PROVIDER", "NVIDIA-G0")
hl.env("__GL_GSYNC_ALLOWED", "0")
hl.env("__GL_VRR_ALLOWED", "0")
hl.env("__GL_SHADER_DISK_CACHE", "1")
hl.env("__GL_SHADER_DISK_CACHE_PATH", home .. "/.cache/nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("LIBVA_DRIVER_NAME", "nvidia")

-- 2. MONITOR SETUP (1920x1080 @ 120Hz Native Panel)
hl.monitor({ output = "eDP-1", mode = "1920x1080@120.00", position = "0x0", scale = 1 })

-- 3. AUTOSTART
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    -- Start the Carto rice (see RICES.md). RICE_FORCE pins this session to
    -- Carto even if Glyph was the last rice used.
    hl.exec_cmd("env RICE_FORCE=carto " .. home .. "/.local/bin/rice start")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("rewaita --background")   -- Rewaita owns GTK colours, follows light/dark
    -- Clipboard history
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

-- 4. INPUT & TOUCHPAD GESTURES
hl.config({
    input = {
        kb_layout    = "us",
        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            drag_lock            = false,
            tap_and_drag         = true,
            clickfinger_behavior = true,
        },
    },

    gestures = {
        workspace_swipe_distance           = 180,
        workspace_swipe_min_speed_to_force = 5,
        workspace_swipe_cancel_ratio       = 0.2,
        workspace_swipe_create_new         = true,
        workspace_swipe_forever            = true,
    },
})

-- 1:1 Touchpad Gestures
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "up",         action = "fullscreen" })

-- 5. GENERAL APPEARANCE (NO BORDERS, ZERO GAPS)
-- 6. DECORATION (NO ROUNDING, NO SHADOWS, NO BLUR)
hl.config({
    general = {
        gaps_in                 = 0,
        gaps_out                = 0,
        -- Was -80 under hyprland.conf to kill the workspace-switch gap.
        -- 0.57 clamps this to >= 0; 0 is the same intent (no gap at all).
        gaps_workspaces         = 0,
        border_size             = 0,
        layout                  = "dwindle",
        resize_on_border        = true,
        extend_border_grab_area = 20,
        hover_icon_on_border    = true,
    },

    decoration = {
        rounding = 0,
        shadow = { enabled = false },
        blur   = { enabled = false },
    },

    animations = { enabled = true },

    xwayland = { force_zero_scaling = true },

    dwindle = { preserve_split = true },

    ecosystem = { no_donation_nag = true },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = "rgb(191613)",
    },
})

-- 7. ANIMATIONS
hl.curve("wind",   { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })
hl.curve("winIn",  { type = "bezier", points = { {0.1, 1.1},  {0.1, 1.1}  } })
hl.curve("winOut", { type = "bezier", points = { {0.3, -0.3}, {0, 1}      } })
hl.curve("liner",  { type = "bezier", points = { {1, 1},      {1, 1}      } })

hl.animation({ leaf = "windows",     enabled = true, speed = 3,  bezier = "wind",   style = "slide" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 3,  bezier = "winIn",  style = "slide" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3,  bezier = "winOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3,  bezier = "wind",   style = "slide" })
hl.animation({ leaf = "border",      enabled = true, speed = 1,  bezier = "liner" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 30, bezier = "liner",  style = "loop" })
hl.animation({ leaf = "fade",        enabled = true, speed = 3,  bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 3,  bezier = "wind" })

-- 9. KEYBINDINGS
local mainMod = "SUPER"

-- Applications
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("kitty"))
hl.bind(mainMod .. " + C",      hl.dsp.window.close())
hl.bind(mainMod .. " + Space",  hl.dsp.exec_cmd("rofi -show drun -theme " .. home .. "/.config/rofi/carto.rasi"))
hl.bind(mainMod .. " + W",      hl.dsp.exec_cmd(home .. "/.local/bin/carto-wallpaper-selector"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(home .. "/.local/bin/carto-wallpaper-selector"))
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd("nautilus"))
hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. " + V",      hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F",      hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + S",      hl.dsp.layout("togglesplit"))

-- Focus navigation (Vim keys & Arrows)
local focusKeys = { H = "left", L = "right", K = "up", J = "down" }
for key, dir in pairs(focusKeys) do
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = dir }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mainMod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
end

-- Workspaces 1-9, and moving windows to them
for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i,             hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. i,     hl.dsp.window.move({ workspace = i }))
end

-- Relative workspace navigation (Super + Ctrl + Left / Right)
hl.bind(mainMod .. " + CTRL + right",         hl.dsp.focus({ workspace = "r+1" }), { repeating = true })
hl.bind(mainMod .. " + CTRL + left",          hl.dsp.focus({ workspace = "r-1" }), { repeating = true })
hl.bind(mainMod .. " + CTRL + SHIFT + right", hl.dsp.window.move({ workspace = "r+1" }), { repeating = true })
hl.bind(mainMod .. " + CTRL + SHIFT + left",  hl.dsp.window.move({ workspace = "r-1" }), { repeating = true })

-- Mouse window control
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Media Player Keys
hl.bind("XF86AudioPlay",    hl.dsp.exec_cmd("playerctl play-pause"),  { locked = true })
hl.bind("XF86AudioPause",   hl.dsp.exec_cmd("playerctl play-pause"),  { locked = true })
hl.bind("XF86AudioNext",    hl.dsp.exec_cmd("playerctl next"),        { locked = true })
hl.bind("XF86AudioPrev",    hl.dsp.exec_cmd("playerctl previous"),    { locked = true })
hl.bind("XF86AudioStop",    hl.dsp.exec_cmd("playerctl stop"),        { locked = true })
hl.bind("XF86AudioRewind",  hl.dsp.exec_cmd("playerctl position 10-"), { locked = true })
hl.bind("XF86AudioForward", hl.dsp.exec_cmd("playerctl position 10+"), { locked = true })
hl.bind("XF86AudioMedia",   hl.dsp.exec_cmd("playerctl play-pause"))

-- Volume Keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),        { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),       { locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),     { locked = true })

-- Brightness Keys (Display & Keyboard Backlight)
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })
hl.bind("XF86KbdBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -d \"dell::kbd_backlight\" set +1"), { locked = true, repeating = true })
hl.bind("XF86KbdBrightnessDown", hl.dsp.exec_cmd("brightnessctl -d \"dell::kbd_backlight\" set 1-"), { locked = true, repeating = true })

-- Hardware & Utility Keys
hl.bind("XF86Calculator", hl.dsp.exec_cmd("gnome-calculator || qalculate-gtk || speedcrunch"))

-- Screenshots (Satty + Grim)
hl.bind("Print",                      hl.dsp.exec_cmd(home .. "/.local/bin/carto-screenshot region"))
hl.bind(mainMod .. " + SHIFT + S",    hl.dsp.exec_cmd(home .. "/.local/bin/carto-screenshot region"))
hl.bind(mainMod .. " + Print",        hl.dsp.exec_cmd(home .. "/.local/bin/carto-screenshot window"))
hl.bind(mainMod .. " + CTRL + Print", hl.dsp.exec_cmd(home .. "/.local/bin/carto-screenshot output"))

-- 10. WINDOW RULES
hl.window_rule({
    name  = "wallpaper-picker",
    match = { title = "wallpaper-picker" },

    float        = true,
    center       = true,
    size         = "1800 320",
    stay_focused = true,
})

-- Carto display / presentation keybinds (comment out to disable)
require("carto-display")
