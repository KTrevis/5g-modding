-- The Link Cable evolves a Pokémon as a trade would. Its species' rows in
-- a/0/1/9 (tools/link_cable.py) make it work like an evolution stone. These
-- handlers add what a stone lacks: the held item some trades require.
local G = Mod.Game

-- species = {{held item, evolved species}, ...}
local held = {
    [61]={{221,186}}, [79]={{221,199}}, [95]={{233,208}}, [112]={{321,464}}, [117]={{235,230}},
    [123]={{233,212}}, [125]={{322,466}}, [126]={{323,467}}, [137]={{252,233}}, [233]={{324,474}},
    [349]={{537,350}}, [356]={{325,477}}, [366]={{226,367},{227,368}},
}
-- Held item to consume, by personality. The party screen checks every member.
local pending = {}

Mod.On("mon.evolve", function(e)
    local rows = held[e.from]
    if e.method ~= G.EVOLVE_ITEM or e.to == 0 or not rows then return end
    local traded
    for _, row in ipairs(rows) do traded = traded or row[2] == e.to end
    if not traded then return end -- Poliwhirl's Water Stone
    local mon = G.GetPartyMember(e.mon.slot + 1)
    if not mon then return true end
    pending[mon.personality] = nil
    for _, row in ipairs(rows) do
        if mon.item == row[1] then
            e.to = row[2]
            pending[mon.personality] = {item=row[1], species=row[2]}
            return
        end
    end
    return true
end)

-- The scene registers the new species right after the change. Cancelling
-- the evolution never gets here, so the Pokémon keeps its item.
Mod.On("dex.register", function(e)
    if not next(pending) then return end
    for _, mon in ipairs(G.GetParty()) do
        local use = pending[mon.personality]
        if use and use.species == e.species and mon.species == e.species then
            if mon.item == use.item then mon.item = 0 end
            pending[mon.personality] = nil
        end
    end
end)

local function reset() pending = {} end
Mod.On("game.new", reset)
Mod.On("save.load", reset)
