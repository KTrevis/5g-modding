local L = require("campaign.kanto_text")
local Q = require("mods.scenario-kit.quest")
local items = require("data.items")
local forest, route = Q.map(442), Q.map(440)

-- Route 2 starts at (32, 64) in the outdoor matrix.
route:onInteract(41, 153, function() Q.say(L("forest.route_2_viridian_city_to_pewter")) end)
route:onInteract(48, 92, function() Q.say(L("forest.digletts_cave")) end)

local function tip(x, z, text)
    forest:onInteract(x, z, function() Q.say(text) end)
end
tip(44, 71, L("forest.trainer_tips_if_you_want_to"))
tip(33, 56, L("forest.for_poison_use_antidote_get_it"))
tip(48, 38, L("forest.trainer_tips_contact_prof_oak_via"))
tip(14, 41, L("forest.trainer_tips_no_stealing_of_pok"))
tip(36, 72, L("forest.trainer_tips_weaken_pok_mon_before"))
tip(11, 24, L("forest.leaving_viridian_forest_pewter_city_ahe"))

-- Kenon owns the two visitors and three Bug Catchers in kenon_npcs.lua.
local groundItem = require("systems.field.pickup")
local function pickup(flag, x, z, item, name)
    groundItem(442, flag, x, z, item, name, {named = true, full = L("forest.theres_no_room_for_this_item")})
end
pickup("forestAntidote", 45, 33, 18, L("forest.an_antidote"))
pickup("forestPotion", 26, 44, items.potion, L("forest.a_potion"))
pickup("forestBall", 10, 53, 4, L("forest.a_pok_ball"))

-- Both gatehouses are part of Route 2. Keep the centre lanes clear for the warps.
local actors = require("characters.actors")
local function visitor(zone, id, sprite, x, z, dir, text)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z, dir = dir,
        talk = function() Q.say(text) end}
end
visitor(440, "forest-maze", 14, 38, 133, 3, L("forest.going_into_viridian_forest_be_careful"))
visitor(440, "forest-rattata", 154, 43, 133, 2, L("forest.rattata_may_be_small_but_its"))
visitor(440, "forest-habitats", 12, 38, 92, 3, L("forest.some_pok_mon_live_only_in"))
visitor(440, "forest-bushes", 69, 43, 92, 2, L("forest.have_you_noticed_the_bushes_by"))
visitor(441, "route2-flash", 11, 5, 8, 3, L("forest.once_a_pok_mon_learns_flash"))
visitor(441, "route2-scientist", 73, 11, 8, 2, L("forest.a_fainted_pok_mon_cant_fight"))

-- Red walks out from the centre of the north gate once per visit.
local duelRed = require("zones.mt_silver.red_duel")
local patrol = require("mods.actors.patrol")
local move = patrol.Move
local red = require("data.rival_sprites").red
local startRivalMusic = require("systems.trainers.rival_music")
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
    Q.say(L("forest.red"))
    if approach then
        Q.say(L("forest.red_points_to_a_badge_pinned"))
        Q.reward({badge = 0}, L("forest.reds_boulder_badge"), L("forest.pewter_city_gym"), 0)
    end
    if Mod.Game.PartyCount() == 0 or Q.ask(L("forest.red_holds_up_a_pok_ball")) ~= 1 then
        return decline()
    end
    local won = duelRed("forest", forest:npc(actor:Inspect().object), "foughtRedForest", restore)
    if won == nil then return decline() end
    if not won then return end
    Q.say(L("forest.red_tips_his_cap_to_you"))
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
