local World = require("mods.world-kit.world")
local classes = require("classes")
local Movement = require("mods.actors.movement")
local Patrol = require("mods.actors.patrol")
local partnerReward = require("partner_reward")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local startRivalMusic = require("rival_music")
local state, actors = Q.data, require("actors")
local Trainer, silph, items = require("trainer"), require("silph"), require("items")
local SEVENTH, OFFICE = 487, 491
local seventh, office = Q.map(SEVENTH), Q.map(OFFICE)

-- The original rival victory still unlocks the panel and Lapras on old saves.
local P = require("mods.progression-kit.progression")
local waiting = P.define("silph.rival", {
    P.flag(state, "beatSilphRival", "Panel still guarded by Team Rocket", false),
    P.flag(state, "beatSilphBoss", "Before defeating Giovanni", false),
})
local function panel() return World.block(22, 7, (waiting())) end
seventh:onInteract(22, 7, function() Q.say("Team Rocket is guarding the warp panel.") end, waiting)
actors.onEnter(SEVENTH, panel)

-- Red took the remaining starter. Each ally brings one fully evolved partner.
local venusaur = {3, 37, 345, 188, 202, 36}
local charizard = {6, 37, 53, 403, 337, 163}
local blastoise = {9, 37, 352, 58, 44, 401}
local partners = {{blastoise, charizard}, {venusaur, blastoise}, {charizard, venusaur}}
local squad = {
    {110, 35, 26, 124, 108, 351, 372}, -- Weezing
    {229, 38, 18, 53, 555, 44, 123},   -- Houndoom
    {24, 35, 22, 242, 305, 137, 44},   -- Arbok
}
local looks = require("rival_sprites")
local function hasBattler()
    for _, mon in ipairs(G.GetParty()) do
        if mon.isEgg == 0 and mon.hp > 0 then return true end
    end
    return false
end

local function defend()
    if not waiting() then return end
    local blue, red = Patrol.GetNPC("silph-rival"), Patrol.GetNPC("silph-red")
    local guard = Patrol.GetNPC("silph-archer")
    local ariana, petrel = Patrol.GetNPC("silph-ariana"), Patrol.GetNPC("silph-petrel")
    local info = guard and guard:Inspect()
    if not blue or not red or not ariana or not petrel or not info then return end
    local name = state.rivalName or "Blue"
    if not hasBattler() then
        Q.say(name .. ": You need a Pokémon that can battle!")
        return
    end
    local restore = startRivalMusic()
    blue:Face(0)
    Q.say(name .. ": Over here! That panel leads straight to the president.")
    blue:Face(1)
    guard:Face(0)
    ariana:Face(0)
    petrel:Face(0)
    Q.say("Archer: Giovanni gave us one order. Nobody gets through.")
    Q.say("Ariana: I'll take the one in red.")
    Q.say("Petrel: Then the loud one's mine!")
    red:Face(3)
    Q.say("Red: ...")
    blue:Face(2)
    Q.say(name .. ": Oh, I get it! Three of us. Three Poké Balls on Gramps' table...")
    local p = Q.player:position()
    if p.z == 5 then
        Q.player:walkTo(18, 5)
        Q.player:walkTo(18, 6)
    end
    Q.say(name .. ": Take the middle! Red and I have your back!")
    blue:Face(1)
    red:Face(1)
    while not partners[state.starterChoice1g] do
        state.starterChoice1g = Q.choose("Which Pokémon did you choose in Pallet Town?",
            {"Bulbasaur", "Charmander", "Squirtle"})
    end
    local pair = partners[state.starterChoice1g]
    local won = Trainer.fight(seventh:npc(info.object), "Executives", classes.executives, squad,
        {id = "silph-executives", ai = 7, moneyRate = 12, defeat = "All three of us... defeated?",
         rivals = {pair[1], pair[2], names = {"Red", name, "Ariana", "Archer", "Petrel"}}})
    restore()
    if not won then return end
    state.beatSilphRival = true
    panel()
    local M = Patrol.Move
    Q.say("Archer: Ariana! Petrel! Fall back!")
    actors.leave(petrel, {M.right(2)}, "warp")
    actors.leave(guard, {M.right(3)}, "warp")
    actors.leave(ariana, {M.right(4)}, "warp")
    blue:Face(2)
    red:Face(3)
    Q.say(name .. ": Heh. You two almost kept up with me! Go on. We'll get everyone out.")
    actors.leave(blue, {M.up(2), M.right(2)}, "warp")
    Q.say("Red: ...!")
    actors.leave(red, {M.up(2), M.right(4)}, "warp")
    -- The allies can finish the battle after the player's last Pokemon faints.
    -- Keep their win, but never leave a party with no usable member on the field.
    if not hasBattler() and G.Whiteout() ~= 0 then Q.player:heal() end
end
actors.place {zone = SEVENTH, id = "silph-rival", x = 19, z = 6, dir = 1, sprite = looks.blue.sprite,
    when = waiting, talk = defend}
actors.place {zone = SEVENTH, id = "silph-red", x = 17, z = 6, dir = 1, sprite = looks.red.sprite,
    when = waiting, talk = defend}
actors.place {zone = SEVENTH, id = "silph-ariana", x = 17, z = 8, dir = 0, sprite = 0x3101,
    when = waiting, talk = defend}
actors.place {zone = SEVENTH, id = "silph-archer", x = 18, z = 8, dir = 0, sprite = 0x3102,
    when = waiting, talk = defend}
actors.place {zone = SEVENTH, id = "silph-petrel", x = 19, z = 8, dir = 0, sprite = 0x3103,
    when = waiting, talk = defend}
seventh:onStep(function(e)
    if waiting() and e.z == 5 and e.x >= 17 and e.x <= 19 then Q.run("silph-rival", defend) end
end)

actors.onTalk(seventh:npc(0), function()
    if waiting() then Q.say("Please stop those three!") return end
    if state.gotLapras then Q.say("Lapras loves to carry people across the sea. Take good care of it!") return end
    if Q.ask("I've kept Lapras safe here. Will you take it somewhere it can swim freely?") ~= 1 then return end
    local destination = G.GivePokemon(131, 25)
    if not destination then Q.say("Make some room first. Lapras can wait here with me.") return end
    state.gotLapras = true
    partnerReward(131, "Lapras", 25)
    Q.say(destination == "box" and "Lapras was sent to your PC!" or "Lapras joined your team!")
end)

local function occupied() return not state.beatSilphBoss end
local function boss(actor)
    local info = actor:Inspect()
    if not info or not occupied() then return end
    Q.say("Giovanni: You again! I was just explaining to the president how useful his new Poké Ball could be.")
    Q.say("Giovanni: I won't let you ruin another deal!")
    if not Trainer.fight(office:npc(info.object), "Giovanni", classes.giovanni, {{33,37,38,40,30,270,31}, {115,35,48,39,252,5,99}, {111,37,69,23,31,184,350}, {31,41,38,39,24,40,34}}) then return end
    state.beatSilphBoss = true
    Q.say("Giovanni: The deal is off. All units, leave Silph Co.! We still have business elsewhere.")
    local M, p = Patrol.Move, Q.player:position()
    -- Both corridors can be visible. Send the east guard to the lift while
    -- the west guard walks back to the warp panel.
    local east = Patrol.GetNPC("silphTrainer29")
    local pos = east and east:Inspect()
    local routes = {}
    if pos and pos.z > 4 then
        routes[1] = {actor = east, optional = true, steps = {M.up(pos.z - 4), M.left(3)}}
    end
    Movement.parallel(routes, function()
        local guard = Patrol.GetNPC("silphTrainer30")
        local a = guard and guard:Inspect()
        if a and a.z > 6 then actors.leave(guard, {M.up(a.z - 6)}, "warp") end
    end)
    local path = p.x == 13 and {M.left(1), M.down(7)} or {M.down(7)}
    path[#path + 1] = M.left(p.x == 13 and 4 or 5)
    path[#path + 1] = M.up(12)
    path[#path + 1] = M.right(1)
    actors.leave(actor, path, "warp", function(boss)
        boss:Despawn()
        silph.liberate()
    end)
    Q.say("The building is quiet again. The president is waiting by his desk.")
end
actors.place {zone = OFFICE, id = "silph-boss", x = 13, z = 11, dir = 1, sprite = 12556,
    when = occupied, talk = boss}
office:onStep(function(e)
    if not occupied() or e.z ~= 14 or (e.x ~= 12 and e.x ~= 13) then return end
    local actor = Patrol.GetNPC("silph-boss")
    if actor then Q.run("silph-boss", function() boss(actor) end) end
end)

actors.onTalk(office:npc(0), function()
    if occupied() then Q.say("Please help us! Giovanni wants our prototype!") return end
    if state.gotMasterBall then Q.say("Thank you for saving everyone at Silph Co.!") return end
    Q.say("President: You saved our company. I'd like you to have our only working prototype.")
    if not Q.player:receiveItem(1) then Q.say("Your Bag is full. Come back when you have room.") return end
    state.gotMasterBall = true
    Q.reward(1, "Master Ball", "Silph Co.", items.keyItemJingle)
    Q.say("President: The Master Ball will catch any wild Pokémon without fail. Choose carefully!")
end)

actors.place {zone = OFFICE, id = "silph-secretary", x = 14, z = 12, dir = 1, sprite = 53,
    talk = function()
        Q.say(occupied() and "The president won't give Giovanni the Master Ball. Please help him!"
            or "You rescued everyone at Silph Co.! We all admire your courage.")
    end}
