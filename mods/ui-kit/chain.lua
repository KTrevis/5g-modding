-- Shared by the passive field tracker and the NavDex search banner.
local chain = {}
local CYAN, GOLD, EMPTY = 0x47e6d3, 0xffcc39, 0x53555c

function chain.base(count)
    return 8192 >> math.min(4, count // 10)
end

function chain.charm()
    for _, packet in ipairs(Mod.Published("shiny.charm")) do
        local id = math.tointeger(packet.data)
        if id and id > 0 and id < 65535 and (Mod.Game.ItemCount(id) or 0) > 0 then return true end
    end
    return false
end

function chain.odds(count, charm, search)
    -- Only the native roll is boosted by the chain. Each bonus roll is independent.
    local extra = (charm and 2 or 0) + (search and search >= 50 and 1 or 0)
    local miss = (1 - 1 / chain.base(count)) * (8191 / 8192) ^ extra
    return "1/" .. math.floor(1 / (1 - miss) + 0.5)
end

function chain.search(species, level)
    for _, packet in ipairs(Mod.Published("chain.state")) do
        if packet.source == "shiny-chain" then
            local id, n = packet.data:match("^(%d+) (%d+)$")
            local count = math.tointeger(n)
            if count and count >= 0 then
                if tonumber(id) ~= species then count = 0 end
                return {count=count, odds=chain.odds(count, chain.charm(), level)}
            end
        end
    end
end

-- Ten segments to the next tier. The fourth tier stays full and gold.
function chain.row(p, x, y, w, count, odds, showFirst)
    local max = count >= 40
    local color = max and GOLD or CYAN
    local sx = x + w - 13 - #odds * 6
    p:fill(sx + 3, y + 4, 1, 7, GOLD)
    p:fill(sx, y + 7, 7, 1, GOLD)
    p:fill(sx + 2, y + 6, 3, 3, GOLD)
    p:text(x + w, y, odds, GOLD, {align="right"})
    if count < 2 and not (showFirst and count == 1) then return end
    p:text(x, y, "x" .. count, color)
    for i = 0, 9 do
        local filled = max or i < count % 10
        local left = i * (w + 1) // 10
        local width = (i + 1) * (w + 1) // 10 - left - 1
        p:fill(x + left, y + 18, width, 4, filled and color or EMPTY)
        if filled then p:fill(x + left, y + 18, width, 1, max and 0xffef99 or 0xd2fff9) end
    end
end

return chain --[[@as EidosChainTracker]]
