-- What to do when something in the every-frame work breaks. Without this, whatever AutoPilot was doing goes on, like running.
local safety = {}

-- Returns fn with a net under it. broke(problem, new) is called each time fn breaks. new: it isn't the same place as last time.
-- A new one also goes to Windower's console, with where it came from.
function safety.guard(fn, broke)
    local last
    return function()
        local ok, trace = xpcall(fn, function(e) return debug.traceback(tostring(e), 2) end)
        if ok then return end
        local problem = trace:match('^[^\n]*')
        local place = problem:match('^.-:%d+:') or problem
        local new = place ~= last
        last = place
        broke(problem, new)
        if new then error(trace, 0) end
    end
end

return safety
