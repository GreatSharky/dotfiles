-- Drop-down terminal on its own special workspace, toggled with mainMod + section.
local prefs = require("modules.preferences")

local TITLE = "quakeghostty" -- identifies the terminal, so rules and binds can tell it apart
local NAME = "quake"
local WORKSPACE = "special:" .. NAME

local M = {}

function M.isQuake(window)
    return window ~= nil and window.initial_title == TITLE
end

local function find()
    for _, window in ipairs(hl.get_windows()) do
        if M.isQuake(window) then return window end
    end
end

local function isShown()
    local special = hl.get_active_special_workspace()
    return special ~= nil and special.name == WORKSPACE
end

local function focus(window)
    hl.dispatch(hl.dsp.focus({ window = "address:" .. window.address }))
end

local function launch()
    hl.exec_cmd(prefs.terminal .. " --title=" .. TITLE)
end

-- Show or hide the terminal, starting a new one if the shell has exited.
function M.toggle()
    local window = find()
    if not window then
        launch()
        if isShown() then return end
    end
    hl.dispatch(hl.dsp.workspace.toggle_special(NAME))
    if window and isShown() then focus(window) end
end

hl.on("hyprland.start", launch)

hl.window_rule({
    name = "Quake terminal",
    match = { initial_title = "^(" .. TITLE .. ")$" },
    workspace = WORKSPACE .. " silent",
    float = true,
    size = {"monitor_w * 0.99", "monitor_h * 0.5"},
    move = {10,0},
})

-- Only the terminal belongs on its workspace. Anything else opened while it is showing would be
-- hidden under it, so move it to the regular workspace and put the terminal away.
hl.on("window.open", function(window)
    if M.isQuake(window) then
        -- The silent window rule leaves a newly started terminal unfocused
        if isShown() then focus(window) end
        return
    end
    if not window.workspace or window.workspace.name ~= WORKSPACE then return end

    local shown = isShown()
    local target = hl.get_active_workspace()
    hl.dispatch(hl.dsp.window.move({ workspace = target.id, window = window, follow = false }))
    if shown then
        hl.dispatch(hl.dsp.workspace.toggle_special(NAME))
        focus(window)
    end
end)

hl.bind(prefs.mainMod .. " + section", M.toggle)

return M
