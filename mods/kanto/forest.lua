local Q = require("mods.scenario-kit.quest")
local items = require("items")
local forest, route = Q.map(442), Q.map(440)

-- Route 2 starts at (32, 64) in the outdoor matrix.
route:onInteract(41, 153, function() Q.say("Route 2 — Viridian City to Pewter City") end)
route:onInteract(48, 92, function() Q.say("Diglett's Cave") end)

local function tip(x, z, text)
    forest:onInteract(x, z, function() Q.say(text) end)
end
tip(44, 71, "Trainer Tips — If you want to avoid battles, stay away from grassy areas!")
tip(33, 56, "For poison, use Antidote! Get it at Pokémon Marts!")
tip(48, 38, "Trainer Tips — Contact Prof. Oak via PC to get your Pokédex evaluated!")
tip(14, 41, "Trainer Tips — No stealing of Pokémon from other trainers! Catch only wild Pokémon!")
tip(36, 72, "Trainer Tips — Weaken Pokémon before attempting capture! When healthy, they may escape!")
tip(11, 24, "Leaving Viridian Forest — Pewter City ahead")

-- Kenon owns the two visitors and three Bug Catchers in kenon_npcs.lua.
local groundItem = require("pickup")
local function pickup(flag, x, z, item, name)
    groundItem(442, flag, x, z, item, name, {named = true, full = "There's no room for this item!"})
end
pickup("forestAntidote", 45, 33, 18, "an Antidote")
pickup("forestPotion", 26, 44, items.potion, "a Potion")
pickup("forestBall", 10, 53, 4, "a Poké Ball")

-- Both gatehouses are part of Route 2. Keep the centre lanes clear for the warps.
local actors = require("actors")
local function visitor(zone, id, sprite, x, z, dir, text)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z, dir = dir,
        talk = function() Q.say(text) end}
end
visitor(440, "forest-maze", 14, 38, 133, 3, "Going into Viridian Forest? Be careful, it's a natural maze!")
visitor(440, "forest-rattata", 154, 43, 133, 2, "Rattata may be small, but its bite is wicked! Did you catch one?")
visitor(440, "forest-habitats", 12, 38, 92, 3, "Some Pokémon live only in forests or caves. Look everywhere to find different kinds!")
visitor(440, "forest-bushes", 69, 43, 92, 2, "Have you noticed the bushes by the road? A special Pokémon move can cut them down.")
visitor(441, "route2-flash", 11, 5, 8, 3, "Once a Pokémon learns Flash, you can get through Rock Tunnel.")
visitor(441, "route2-scientist", 73, 11, 8, 2, "A fainted Pokémon can't fight, but it can still use moves like Cut!")

-- Red walks out from the centre of the north gate once per visit.
local duelRed = require("red_duel")
local patrol = require("mods.actors.patrol")
local move = patrol.Move
local red = require("rival_sprites").red
local startRivalMusic = require("rival_music")
local approached
local function waiting()
    return not Q.data.foughtRedForest and not Q.data.beatBrock
end

local function challengeRed(actor, approach)
    local state = Q.data
    if not waiting() then return end
    local restore = startRivalMusic("red")
    local p = Q.player:position()
    if approach then
        local path = {move.down(1)}
        if p.x == 9 then path[2] = move.left(1) end
        Q.walk(actor, path)
        actor:Face(1)
    end
    local function decline()
        if approach then
            local path = {move.up(1)}
            if p.x == 9 then path[2] = move.right(1) end
            Q.walk(actor, path)
            actor:Face(1)
        end
        restore()
    end
    Q.say("Red: ...")
    if approach then
        Q.say("Red points to a badge pinned to his vest.")
        Q.reward({badge = 0}, "Red's Boulder Badge", "Pewter City Gym", 0)
    end
    if Mod.Game.PartyCount() == 0 or Q.ask("Red holds up a Poké Ball. Battle him?") ~= 1 then
        return decline()
    end
    local won = duelRed("forest", forest:npc(actor:Inspect().object), "foughtRedForest", restore)
    if won == nil then return decline() end
    if not won then return end
    Q.say("Red tips his cap to you.")
    local path = {move.up(1)}
    -- Placement refreshes during the scene. Retire Red only under the fade.
    actors.leave(actor, path, "fade", function(npc)
        state.foughtRedForest = true
        return npc:Despawn()
    end)
    restore()
end

actors.onEnter(442, function()
    if not patrol.GetNPC("red-forest") then approached = false end
end)
local revealRed = actors.place {zone = 442, id = "red-forest", sprite = red.sprite, x = 10, z = 22, dir = 1,
    when = function() return approached and waiting() end, talk = challengeRed}
forest:onStep(function(e)
    -- The sign occupies (11,24). Both walkable lanes lead past Red.
    if e.z ~= 24 or (e.x ~= 9 and e.x ~= 10) or approached or not waiting() then return end
    Q.run("red-forest", function()
        approached = true
        revealRed()
        local actor = patrol.GetNPC("red-forest")
        if not actor then
            approached = false
            return
        end
        challengeRed(actor, true)
    end)
end)
