local Q, G = Mod.Quest(), Mod.Game
local state, actors = Q.data, require("actors")
local scope = require("items").silphScope
local purified = require("tower_floors").purified
local SIXTH, CITY = 507, 473

local function canSee()
    return G.GetInventory():Count(scope) > 0
end

-- Keep the warp closed even when approaching from the side or loading a save.
local function stairs()
    return G.SetTileBlocked(12, 18, not state.beatGhostMarowak)
end
actors.onEnter(SIXTH, stairs)

Mod.On("catch.attempt", function()
    return Q.active() == "tower-mother"
end)

-- Keep unidentified encounters out of the Pokédex, including the mother.
local function ghost()
    Q.ghostBattle(92, 20, false)
end

local function spirit()
    Q.say("A voice echoes through the stairwell. Stay away from my child!")
    if not canSee() then
        ghost()
    else
        local outcome = Q.ghostBattle(105, 30, true)
        if outcome == G.OUTCOME_WIN then
            state.beatGhostMarowak = true
            stairs()
            Q.say("It was Cubone's mother. Her last cry fades, and the mist lifts from the stairs.")
            return
        end
        if outcome == G.OUTCOME_LOSS or G.Zone() ~= SIXTH then return end
    end
    Q.player:walkTo(11, 17)
end
local floor = Q.map(SIXTH)
local function sealed() return not state.beatGhostMarowak end
floor:onStep(function(e)
    if sealed() and e.x == 11 and e.z == 18 then
        Q.run("tower-mother", spirit)
    end
end)
floor:onInteract(12, 18, function()
    local pos = Q.player:position()
    if pos and pos.x == 11 and pos.z == 18 then spirit() end
end, sealed)

-- The rescue moves the guard, even if the player left the Flute at the refuge.
actors.onEnter(CITY, function()
    -- All four entrances in the city plan lead to the same lobby.
    local closed = not state.rescuedFuji and not state.beatSilphBoss
    return G.SetTileBlocked(28, 37, closed) and G.SetTileBlocked(28, 29, closed)
        and G.SetTileBlocked(24, 33, closed) and G.SetTileBlocked(33, 33, closed)
        and G.SetTileBlocked(28, 28, closed) and G.SetTileBlocked(23, 33, closed)
        and G.SetTileBlocked(34, 33, closed)
end)
for _, offset in ipairs({0, 1}) do
    actors.place {zone = CITY, id = "silph-watch-" .. offset, sprite = require("rocket").male[1],
        x = 28 + offset, z = 38, dir = 1,
        when = function() return not state.beatSilphBoss and (state.rescuedFuji and 1 or 0) == offset end,
        talk = function()
            if state.rescuedFuji then
                Q.say("What happened to the squad in Lavender? I need to call the boss!")
            else
                Q.say("Silph Co. is closed. Our squad in Lavender Tower has orders to keep it that way.")
            end
        end}
end

-- Red uses a separate species/level table on each haunted floor.
local fourth = {{92,20},{92,21},{92,22},{92,23},{92,19},{92,18},{93,25},{104,20},{104,22},{92,24}}
local wild = {
    [504] = {{92,20},{92,21},{92,22},{92,23},{92,19},{92,18},{92,24},{104,20},{104,22},{93,25}},
    [505] = fourth,
    [506] = fourth,
    [507] = {{92,21},{92,22},{92,23},{92,24},{92,20},{92,19},{93,26},{104,22},{104,24},{93,28}},
    [508] = {{92,21},{92,22},{92,23},{92,24},{92,20},{93,28},{104,22},{104,24},{93,28},{93,30}},
}
local limits = {51,102,141,166,191,216,229,242,253,256}

-- Tower interiors have no native grass rolls. Give the player a few safe
-- steps on each landing, and let scripted battles and the shrine go first.
for zone = 504, 508 do
    local map, steps = Q.map(zone), 0
    map:onEnter(function() steps = 0 end)
    map:onStep(function(e)
        if Q.active() or G.PartyCount() == 0 then return end
        if zone == 506 and purified(e.x, e.z) then return end
        if zone == SIXTH and e.x == 11 and e.z == 18 then return end
        steps = steps + 1
        if steps < 6 or math.random(256) > (zone >= SIXTH and 15 or 10) then return end
        steps = 0
        Q.run("tower-wild", function()
            if not canSee() then
                ghost()
                return
            end
            local roll = math.random(256)
            for i, limit in ipairs(limits) do
                if roll <= limit then
                    Q.wildBattle(table.unpack(wild[zone][i]))
                    return
                end
            end
        end)
    end)
end
