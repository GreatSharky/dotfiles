-- Session services and startup apps. The quake terminal is started in quake.lua.
hl.on("hyprland.start", function ()
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("quickshell & hyprpaper & firefox")
    hl.exec_cmd("hypridle")
end)
