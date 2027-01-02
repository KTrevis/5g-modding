local G = Mod.Game
local chain = require("mods.ui-kit.chain")
local species, count
local pending, rolled, searched, active
local broken, remaining
local size = {width=640, top=0}

local function reset()
    species, count = nil, 0
    pending, rolled, searched, active = nil, nil, nil, nil
    broken, remaining = nil, 0
    Mod.Publish("chain.state", "0 0")
    Mod.Publish("chain.result", nil)
end
reset()
Mod.On("game.new", reset)
Mod.On("save.load", reset)
Mod.On("route.change", function(e)
    if e.zone ~= e.prev_zone then reset() end
end)

Mod.On("encounter.wild", function(e)
    pending = nil
    if e.species > 0 and e.double_ == 0 and e.species2 == 0 then pending = e.species end
end)

-- Wild setup rolls the personality before battle.start. Only this call has
-- level zero. Match the species so a rejected encounter cannot grant a bonus.
Mod.On("mon.create", function(e)
    if e.level ~= 0 or active or rolled then return end
    searched = false
    for _, packet in ipairs(Mod.Published("navdex.target")) do
        if packet.source == "navdex" and tonumber(packet.data) == e.species then
            searched = true
            break
        end
    end
    if not searched and pending ~= e.species then return end
    rolled = e.species
    if rolled ~= species or count < 10 or e.shiny_mode ~= G.SHINY_ROLL or e.shiny ~= 0 then return end
    local odds = chain.base(count)
    if e.shiny_odds == 0 or odds < e.shiny_odds then e.shiny_odds = odds end
end)

Mod.On("battle.start", function(e)
    if e.wild ~= 1 or active then return end
    active, pending, rolled = rolled, nil, nil
    remaining = 0
    Mod.Publish("chain.result", nil)
end)

Mod.On("battle.end", function(e)
    local target, fromSearch = active, searched
    pending, rolled, searched, active = nil, nil, nil, nil
    if e.wild ~= 1 or not target then return end
    if e.outcome == G.OUTCOME_WIN or e.outcome == G.OUTCOME_CAUGHT then
        count = species == target and count + 1 or 1
        species = target
        broken, remaining = nil, 0
    else
        if count < 2 then return reset() end
        broken, remaining = species, fromSearch and 0 or 150
        species, count = nil, 0
        if fromSearch then Mod.Publish("chain.result", "broken") end
    end
    Mod.Publish("chain.state", (species or 0) .. " " .. count)
end)

Mod.OnFrame(function()
    -- A refused native encounter returns to the field without a battle.
    pending, rolled = nil, nil
    if active or (count < 2 and remaining == 0) or not G.FieldReady() then return end
    if #Mod.Published("navdex.panel") > 0 then return end
    -- A scene such as the VS Seeker can own the same field panel.
    if not Mod.SceneLock(true) then return end
    Mod.SceneLock(false)
    local x, y = size.width - 155, math.max(size.top + 4, 23)
    local p = G.FieldPanel()
    p:box(x, y, 147, 42, 0x222327, 0x57575a, 7, 245)
    p:fill(x + 8, y + 2, 136, 1, broken and 0xff8d82 or count >= 40 and 0xffcc39 or 0x47e6d3)
    p:fill(x + 39, y + 9, 1, 24, 0x48484c)
    p:pokemon(x + 5, y + 1, species or broken, 0)
    if broken then
        p:text(x + 47, y + 13, "Chain broken", 0xff8d82)
        remaining = remaining - 1
    else
        chain.row(p, x + 47, y + 7, 89, count, chain.odds(count, chain.charm()))
    end
    size = p:show(true) or size
end)
