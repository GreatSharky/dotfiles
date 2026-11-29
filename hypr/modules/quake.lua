-- Drop-down terminal on its own special workspace, toggled with mainMod + section.
local prefs = require("modules.preferences")

hl.on("hyprland.start", function ()
    hl.exec_cmd(prefs.terminal .. " --title=quakeghostty")
end)

hl.window_rule({
    name = "Quake terminal",
    match = { initial_title = "^(quakeghostty)$" },
    workspace = "special:quake silent",
    float = true,
    size = {"monitor_w", "monitor_h * 0.5"},
    move = {0,0},
})

hl.bind(prefs.mainMod .. " + section", hl.dsp.workspace.toggle_special("quake"))
