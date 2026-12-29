local World = require("mods.world-kit.world")
local healParty = require("heal_party")
local Q = require("mods.scenario-kit.quest")
local Shop = require("mods.shop-kit.shop")(Q)
local retry = require("scene_retry")(16)
local actors = require("actors")
local hall, league = Q.map(755), require("league")
local plateau = {}
local toHall = World.warp {zone=755, x=6, z=21, dir=0, retry=retry}

Q.map(754):onInteract(18, 12, function()
    Q.say("Indigo Plateau. League registration straight ahead. Route 23 to the south.")
end)

local interview = require("field_journal").interview
local facing = {clerk = 1, challenger = 3, ["black-belt"] = 2}
local function staff(id, sprite, x, z, talk)
    if id == "black-belt" then talk = interview(9, talk) end
    if id == "challenger" then talk = interview(10, talk) end
    actors.place {zone = 755, id = "indigo-" .. id, sprite = sprite, x = x, z = z, dir = facing[id] or 1, talk = talk}
end

local function heal()
    if Q.ask("Your team made the climb, too. Shall I give them a rest?") ~= 1 then return end
    healParty()
    Q.say("All rested! You'll come back here if you lose a League match.")
end

local shop = Shop.counter {
    prompt = "What do you need for the League?",
    offers = {
        {item = 25, label = "Hyper Potion", price = 1200},
        {item = 23, label = "Full Restore", price = 3000},
        {item = 28, label = "Revive", price = 1500},
        {item = 27, label = "Full Heal", price = 600},
        {item = 2, label = "Ultra Ball", price = 1200},
        {item = 3, label = "Great Ball", price = 600},
        {item = 24, label = "Max Potion", price = 2500},
        {item = 77, label = "Max Repel", price = 700},
    },
    success = "Packed and ready. Good luck in there!",
    funds = "You're a little short on cash.",
    failed = "There's no room in your Bag. You can keep your money.",
}

staff("nurse", 78, 6, 19, heal)
staff("clerk", 77, 15, 19, shop)
hall:onInteract(6, 20, heal)
hall:onInteract(8, 20, (require("item_pc")))
hall:onInteract(15, 20, shop)

staff("challenger", 31, 8, 22, function()
    Q.say("I saved my last Revive for the Champion. Next time I'll use it when I need it.")
end)
staff("guide", 12554, 14, 10, function()
    Q.say("Once you go through that door, there's no turning back. Beat the Elite Four in a row to face the Champion.")
end)

staff("guard", 72, 9, 9, function()
    if Q.data.leagueChampion then
        if Mod.Game.NationalDex and Mod.Game.NationalDex() == 0 then
            Q.say("Professor Oak can expand your Pokédex once you've caught 60 species in Kanto.")
        end
        return Q.say(Q.data.seviiComplete and "The Elite Four have finished training on the islands. Expect a tougher challenge!"
            or "Celio needs a Champion's help at the Net Center on One Island.")
    end
    Q.say("Stand in front of the door to register. Each victory opens the door to the next room. Good luck!")
end)
staff("black-belt", 46, 15, 16, function()
    Q.say("Your team won't get a rest between battles. Check your supplies before you go in!")
end)

local function gate()
    return World.block(11, 8, not league.registered())
end
hall:onEnter(league.reset)
actors.onEnter(755, gate)

local patrol = require("mods.actors.patrol")
local wait = require("mods.cutscene-kit.cutscene").wait
local duelRed, rivalMusic = require("red_duel"), require("rival_music")
local redSprite = require("rival_sprites").red.sprite

-- The player is still in the lobby. Leave registration closed after the duel.
local function surprise()
    local M = patrol.Move
    local red = retry(patrol.SpawnNPC, {zone=755, id="red-league", sprite=redSprite, x=11, z=8, dir=0})
    if not red then return end
    if red:ExitDoor() then
        wait(20)
        if not Q.walk(red, {M.down(1)}) then return red:Despawn() end
    else
        red:Face(1)
    end
    wait(30)
    local restore = rivalMusic("red")
    local won = duelRed("league", hall:npc(red:Inspect().object), "foughtRedLeague", restore)
    if won == false then return end
    if won then
        wait(36)
        red:Face(0)
        wait(56)
        actors.leave(red, {M.right(1), M.down(10)}, nil, function(actor)
            Q.data.foughtRedLeague = true
            return actor:Despawn()
        end)
    else
        red:Despawn()
    end
    restore()
end

local function registrationDialogue()
    local accepted, why = league.register()
    if not accepted then
        if why == "party" then
            Q.say("Bring a Pokémon with you to enter the League.")
        else
            Q.say("Registration requires all eight Gym Badges. Check your Badge case before you return.")
        end
        return
    end
    if Q.ask("Eight Badges confirmed. You can't turn back once you enter. Start the League challenge?") ~= 1 then return end
    if World.block(11, 8, false, retry) then return true end
    Q.say("The gate is stuck. Please register again.")
end

local function register()
    -- Both triggers put the player two tiles east of the guard.
    local guard = patrol.GetNPC("indigo-guard")
    local before = guard and guard:Inspect()
    local original = before and before.dir
    if original then guard:Face(3) end
    local confirmed = registrationDialogue()
    if original then guard:Face(original) end
    if not confirmed then return end
    if not Q.data.leagueChampion and not Q.data.foughtRedLeague then
        surprise()
        if Mod.Game.Zone() == 755 then retry(gate) end
        return
    end
    league.start()
end

hall:onInteract(11, 8, register, function()
    local p = Q.player:position()
    return p and p.x == 11 and p.z == 9 and not league.registered()
end)
hall:onStep(function(e)
    if e.x == 11 and e.z == 9 and not league.registered() then
        Q.run("league-registration", register)
    elseif league.registered() and (e.x ~= 11 or e.z > 9) then
        league.reset()
        Q.run("league-close", function() retry(gate) end)
    end
end)

-- Called from the battle scene before a native whiteout can choose another Center.
function plateau.defeat()
    Q.player:heal()
    return plateau.returnToHall()
end

function plateau.returnToHall()
    -- A failed attempt must never permit a rematch in the same room.
    league.reset()
    if toHall() then return true end
    Q.say("The way back is blocked. Take a step to try again.")
    return false
end

return plateau
