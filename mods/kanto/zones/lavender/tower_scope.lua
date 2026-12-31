local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local battles = require("systems.trainers.battles")
local state, actors = Q.data, require("characters.actors")
local scope = require("data.items").silphScope
local purified = require("zones.lavender.tower_floors").purified
local SIXTH, CITY = 507, 473

local function canSee()
    return G.GetInventory():Count(scope) > 0
end

-- Keep the warp closed even when approaching from the side or loading a save.
local function stairs()
    return World.block(12, 18, not state.beatGhostMarowak)
end
actors.onEnter(SIXTH, stairs)

Mod.On("catch.attempt", function()
    return Q.active() == "tower-mother"
end)

-- Keep unidentified encounters out of the Pokédex, including the mother.
local function ghost()
    Q.wildBattle(92, 20, battles.masked)
end

local function spirit()
    Q.say(L("tower_scope.a_voice_echoes_through_the_stairwell"))
    if not canSee() then
        ghost()
    else
        local outcome = Q.wildBattle(105, 30, battles.revealed)
        if outcome == G.OUTCOME_WIN then
            state.beatGhostMarowak = true
            stairs()
            G.PlayCry(105)
            Q.say(L("tower_scope.the_ghost_was_the_restless_spirit"))
            Q.say(L("tower_scope.the_mothers_spirit_was_calmed_it"))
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
local entrances = {{28,37}, {28,29}, {24,33}, {33,33}, {28,28}, {23,33}, {34,33}}
actors.onEnter(CITY, World.barrier(entrances, function()
    return not state.rescuedFuji and not state.beatSilphBoss
end))
for _, offset in ipairs({0, 1}) do
    actors.place {zone = CITY, id = "silph-watch-" .. offset, sprite = require("characters.rocket").male[1],
        x = 28 + offset, z = 38, dir = 1,
        when = function() return not state.beatSilphBoss and (state.rescuedFuji and 1 or 0) == offset end,
        talk = function()
            if state.rescuedFuji then
                Q.say(L("tower_scope.what_happened_to_the_squad_in"))
            else
                Q.say(L("tower_scope.silph_co_is_closed_our_squad"))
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
local encounters = require("mods.adventure.step_encounters")
local limits = {51,102,141,166,191,216,229,242,253,256}

-- Tower interiors have no native grass rolls. Give the player a few safe
-- steps on each landing, and let scripted battles and the shrine go first.
for zone = 504, 508 do
    encounters {
        zone = zone, id = "tower-wild", minimum = 6, scale = 256,
        rate = zone >= SIXTH and 15 or 10, slots = wild[zone], limits = limits,
        eligible = function(e)
            if G.PartyCount() == 0 then return false end
            if zone == 506 and purified(e.x, e.z) then return false end
            return not (zone == SIXTH and e.x == 11 and e.z == 18)
        end,
        known = canSee,
        override = function()
            if canSee() then return false end
            ghost()
            return true
        end,
        battle = Q.wildBattle,
    }
end
