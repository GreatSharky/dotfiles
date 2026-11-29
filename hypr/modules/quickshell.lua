-- Hyprland to Quickshell messages. Quickshell receives each one as a `custom>>name` event, and the
-- names are plain strings on both sides (the events are listed in quickshell/README.md).
local M = {}

function M.emit(eventName)
    hl.dispatch(hl.dsp.event(eventName))
end

return M
