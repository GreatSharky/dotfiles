-- Conditional key binds.
local M = {}

-- Wrap a dispatcher so that it does nothing when any of the checks returns true. Each check is
-- called with the focused window, which is nil when no window is focused.
function M.unlessAny(checks, dispatcher)
    return function()
        local window = hl.get_active_window()
        for _, check in ipairs(checks) do
            if check(window) then return end
        end
        hl.dispatch(dispatcher)
    end
end

return M
