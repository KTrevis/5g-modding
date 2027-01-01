local G = Mod.Game
local species, count
local pending, rolled, searched, active
local notice, remaining

local function reset()
    species, count = nil, 0
    pending, rolled, searched, active = nil, nil, nil, nil
    notice, remaining = nil, 0
    Mod.Publish("chain.result", nil)
end
reset()
Mod.On("game.new", reset)
Mod.On("save.load", reset)

local function multiplier()
    return 1 << math.min(4, count // 10)
end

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
    local odds = 8192 // multiplier()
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
        notice = ("Chain %d  /  Shiny x%d"):format(count, multiplier())
    else
        if not species then return end
        species, count = nil, 0
        notice = "Chain broken"
    end
    if fromSearch then
        Mod.Publish("chain.result", notice)
    else
        remaining = 150
    end
end)

Mod.OnFrame(function()
    -- A refused native encounter returns to the field without a battle.
    pending, rolled = nil, nil
    if remaining == 0 or not G.FieldReady() then return end
    -- FieldPanel has one shared surface. Yield it when the player opens NavDex.
    if #Mod.Published("navdex.panel") > 0 then remaining = 0 return end
    local p = G.FieldPanel()
    p:box(8, 24, 200, 28, 0x0c1018, 0x145468, 7, 240)
    p:text(18, 30, notice, 0x00d5c5, {width=180})
    if p:show(true) then remaining = remaining - 1 end
end)
