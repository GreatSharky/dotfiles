-- Focus, move, resize and close windows.
local mainMod = require("modules.preferences").mainMod
local quickshell = require("modules.quickshell")
local quake = require("modules.quake")
local guard = require("modules.guard")

-- Windows that must not be closed or tiled. The quake terminal would lose its place and size.
local protected = { quake.isQuake }

hl.bind(mainMod .. " + W", guard.unlessAny(protected, hl.dsp.window.close()))
hl.bind(mainMod .. " + V", guard.unlessAny(protected, hl.dsp.window.float({ action = "toggle" })))

-- Move focus with mainMod + H/J/K/L
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Swap the focused column, then tell the Quickshell navigation bar to re-read the window order.
-- Hyprland sends no event for a layout swap, so emit a custom one (handled by the Connections in
-- quickshell/components/NavigationBar.qml).
local function swapColumn(direction)
    return function()
        hl.dispatch(hl.dsp.layout("swapcol " .. direction))
        quickshell.emit("nav-refresh")
    end
end

hl.bind(mainMod .. " + SHIFT + H", swapColumn("l"))
hl.bind(mainMod .. " + SHIFT + L", swapColumn("r"))

-- Toggle the focused window's size: a floating window is maximized and restored, a tiled column
-- cycles through the configured widths.
hl.bind(mainMod .. " + O", function()
    local window = hl.get_active_window()
    if window and window.floating then
        hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
    else
        hl.dispatch(hl.dsp.layout("colresize +conf"))
    end
end)

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
