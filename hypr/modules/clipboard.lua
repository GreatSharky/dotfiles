-- Clipboard history (cliphist) and screenshots (grim + slurp, edited in swappy).
local mainMod = require("modules.preferences").mainMod

local command1 = "wl-paste --type text --watch cliphist store"
local command2 = "wl-paste --type image --watch cliphist store"

hl.on("hyprland.start", function ()
    hl.exec_cmd(command1)
    hl.exec_cmd(command2)
end)

local cliphist_browser = "cliphist list | rofi -dmenu -display-columns 2 | cliphist decode | wl-copy"
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd(cliphist_browser))

-- Select an area and open it in swappy:
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd('grim -g "$(slurp)" - | swappy -f -'))

-- Copy a selected area directly to the clipboard:
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd('grim -g "$(slurp -d)" - | wl-copy'))
