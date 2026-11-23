local vars = require("variables")

hl.config({
    gestures = {
        workspace_swipe_distance                 = 700,
        workspace_swipe_cancel_ratio             = 0.15,
        workspace_swipe_min_speed_to_force       = 5,
        workspace_swipe_direction_lock           = true,
        workspace_swipe_direction_lock_threshold = 10,
        workspace_swipe_create_new               = true,
    },
})

-- Carto fork: the workspace swipe follows the workspace ANIMATION. A sideways
-- slide with a vertical swipe feels wrong, so Rules.swipe() writes the wanted
-- axis here and reloads. Missing file or unreadable -> glyph's own "vertical".
local function wsSwipeDir()
    local p = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/rice/ws-swipe"
    local f = io.open(p)
    if not f then return "vertical" end
    local d = (f:read("l") or ""):gsub("%s", "")
    f:close()
    return (d == "horizontal" or d == "vertical") and d or "vertical"
end

hl.gesture({ fingers = vars.workspaceSwipeFingers, direction = wsSwipeDir(), action = "workspace" })
hl.gesture({ fingers = vars.gestureFingers, direction = "up", action = "special", workspace_name = "special" })
hl.gesture({
    fingers   = vars.gestureFingers,
    direction = "down",
    action    = function()
        hl.dispatch(hl.dsp.workspace.toggle_special("special"))
    end,
})
hl.gesture({
    fingers   = vars.gestureFingersMore,
    direction = "down",
    action    = function()
        hl.exec_cmd(vars.sleepGestureCmd)
    end,
})
