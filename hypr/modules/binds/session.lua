-- Launchers, screen lock and exit.
local prefs = require("modules.preferences")
local mainMod = prefs.mainMod

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(prefs.terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(prefs.fileManager))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(prefs.menu))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(prefs.browser))

hl.bind(mainMod .. "+ SHIFT + X", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
