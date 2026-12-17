-- The item numbers the page needs for its FFXIAH links. Only items the auction house takes.
local auction = {}

local function sells(item) return item.flags and not item.flags['No Auction'] and not item.flags['No PC Trade'] end

-- items is the game's item list. Returns {[name in lower case] = id}.
function auction.index(items)
    local full, short = {}, {}
    for id, item in pairs(items) do
        if type(item) == 'table' and item.en and sells(item) then
            local long = (item.enl or item.en):lower()
            for _, name in ipairs({item.en:lower(), long}) do full[name] = math.min(full[name] or id, id) end
            local rest = long:match('^%l+ of (.+)') -- the wiki says Spectral Goldenrod, the game says square of it
            if rest then short[rest] = math.min(short[rest] or id, id) end
        end
    end
    return setmetatable(full, {__index = short})
end

-- text has one name on each line. Returns {[name] = id} for those you can sell.
function auction.find(index, text)
    local found = {}
    for name in text:gmatch('[^\r\n]+') do found[name] = index[(name:lower():gsub(' %(scroll%)$', ''))] end
    return found
end

return auction
