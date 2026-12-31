-- A nearly dead enemy: finish it with your strongest weaponskill, as it won't live to see the end of a new skillchain.
-- Only instead of the first step of a chain you made or had planned. A chain that is going on is finished.
local overkill = require('lib/overkill')
local finish = {}

local BLOWS = 2 -- nearly dead: this many of your strongest weaponskill take what it has left

local function about(n)
    local text, k = tostring(math.floor(n / 100 + 0.5) * 100), nil
    repeat text, k = text:gsub('^(%d+)(%d%d%d)', '%1,%2') until k == 0
    return text
end

-- Puts it in the plan brain made. Without numbers for the enemy or the first step, the plan stays as it is.
function finish.plan(s, p, ctx)
    if p.chain.finish == false or not s.engaged or not s.target or ctx.live or not ctx.more_steps or not (ctx.custom or ctx.steps) then return ctx end
    local left, first = overkill.left(s.target.id), overkill.does(ctx.path[1].name, s.target.name)
    if not left or not first then return ctx end
    local best, most = ctx.path[1].name, first
    local function try(name)
        local does = overkill.does(name, s.target.name)
        if does and does > most then best, most = name, does end
    end
    for _, w in ipairs(s.ws) do try(w.name) end -- the ones you may use on one enemy
    for _, step in ipairs(ctx.path) do
        for _, w in ipairs(s.all_ws) do if w.name == step.name then try(w.name) end end
    end
    if left > most * BLOWS then return ctx end
    return {mode = ctx.mode, path = {{name = best}}, more_steps = false, long_chain = false, finish = 'finishing it, about ' .. about(left) .. ' HP left'}
end

return finish
