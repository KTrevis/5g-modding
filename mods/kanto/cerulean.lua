local Gym = require("mods.gym-kit.gym")
local classes = require("classes")
local Patrol = require("mods.actors.patrol")
local region = require("region")
local registry = require("mods.regions.registry")
local rocket = require("rocket")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local startRivalMusic = require("rival_music")
local moves = require("field_moves")
local state, player, M = Q.data, Q.player, Patrol.Move
local actors, Trainer, items = require("actors"), require("trainer"), require("items")
local city, gym = Q.map(458), Q.map(464)
local misty, junior, swimmer = gym:npc(0), gym:npc(1), gym:npc(2)
local CASCADE = 1

misty:visibleWhen(require("vs_seeker").home(2))
actors.onTalk(misty, Gym.leader {
    id = "beatMisty", badge = CASCADE, region = region, receiveBadge = registry.receiveBadge,
    retire = {"beatCeruleanJunior", "beatCeruleanSwimmer"},
    challenge = function()
        Q.say("Misty: See how still the pool looks? My team can turn it into a whirlpool in seconds!")
        return Trainer.fight(misty, "Misty", classes.misty, {{120,18,30,33,106,105,352}, {121,21,30,129,105,229,352}})
    end,
    victory = function() Q.say("Misty: You kept your footing through all that! I owe you a Badge.") end,
    retry = "Misty: Come back for your Cascade Badge in a moment.",
    earned = function()
        Q.say(G.GetPlayer().name .. " received the Cascade Badge!")
        Q.say("Misty: Once you have HM01, a Pokémon that can learn Cut can use it outside battle, too.")
    end,
    prize = {
        flag = "gotTM11", item = items.tm11, title = "TM11", caption = "Water Pulse", jingle = items.keyItemJingle,
        full = "Misty: Make room in your Bag. I'll keep your TM safe.",
    },
    after = function()
        Q.say("Misty: Water Pulse can confuse your opponent. Even a strong swimmer can lose its bearings!")
    end,
})

local function gymTrainer(npc, flag, z, dir, sight, name, class, party, before, after)
    Trainer.place {npc = npc, zone = 464, id = flag, leader = "beatMisty", lane = z,
        dir = dir, sight = sight, name = name, class = class, party = party,
        fieldText = true, before = before, after = after}
end

gymTrainer(junior, "beatCeruleanJunior", 7, 3, 4, "Diana", 3, {{118,19,33,39,346,48,30}},
    "Diana: My Goldeen can hear your steps on the boards. Ready?",
    "Diana: Misty trains here long after everyone else has gone home.")
-- Luis swims beside the walkway. He sees one tile, so he never climbs out.
gymTrainer(swimmer, "beatCeruleanSwimmer", 13, 2, 1, "Luis", 84,
    {{116,16,33,145,108,43}, {90,16,75,33,110,333,48}},
    "Luis: One more lap? No, let's have a battle instead!",
    "Luis: You made it past me. Watch out for Starmie!")
actors.place {id = "cerulean-guide", zone = 464, x = 10, z = 16, sprite = 12554, dir = 2,
    talk = function()
        Q.say(state.beatMisty and "That Cascade Badge looks good on you!"
            or "Misty trains Water types. Grass and Electric moves will give you an edge.")
    end}

-- Cerulean City starts at (128,64) in matrix 281. The bridge is three tiles wide.
local rivalStarter = {
    {4,18,66,232,52,45,10}, -- Charmander vs Bulbasaur
    {7,18,67,33,39,110,55}, -- Squirtle vs Charmander
    {1,18,65,79,77,22,73}, -- Bulbasaur vs Squirtle
}

local function challengeRival(actor)
    local pos, p = actor:Inspect(), player:position()
    if not pos or not p or state.beatCeruleanRival then return end
    local name = state.rivalName or "Blue"
    local steps = {}
    if pos.z < p.z and pos.x ~= p.x then
        steps[1] = (pos.x > p.x and M.left or M.right)(math.abs(p.x - pos.x))
    end
    if p.z > pos.z + 1 then steps[#steps + 1] = M.down(p.z - pos.z - 1) end
    if #steps > 0 then Q.walk(actor, steps) end
    if pos.z < p.z then actor:Face(1) end
    local restoreMusic = startRivalMusic()
    Q.say(name .. ": Hey, " .. G.GetPlayer().name .. "! I just got back from the cape. Let's see who's caught the better team!")
    -- Old saves only recorded the parcel stage. Recover the original
    -- starter explicitly, even if the player already boxed or traded it.
    while not rivalStarter[state.starterChoice1g] do
        state.starterChoice1g = Q.choose("Which Pokémon did you choose in Pallet Town?",
            {"Bulbasaur", "Charmander", "Squirtle"})
    end
    local won = Trainer.fight(city:npc(pos.object), name, classes.blue, {
        {17,17,51,33,28,16,98}, {63,16,28,100},
        {19,15,50,33,39,98},
        rivalStarter[state.starterChoice1g],
    })
    restoreMusic()
    if not won then return end
    state.beatCeruleanRival = true
    Q.say(name .. ": Guess I spent too long looking at Bill's collection. His cottage is past the bridge, up on the cape.")
    Q.say(name .. ": I've started a Field Journal. Talk to people who know the local Trainers and you can read their stories, too!")
    Q.say("Field Journal unlocked! Ask witnesses to see your notes.")
    actors.leave(actor, {p.x == 167 and M.right(1) or M.left(1), M.down(10)})
end
actors.place {id = "cerulean-rival", zone = 458, x = 168, z = 64, sprite = 12548, dir = 1,
    when = function() return not state.beatCeruleanRival end, talk = challengeRival}

-- The officer only leaves the doorway after Bill successfully gives the ticket.
local function officer()
    Q.say(state.gotSSTicket and "You can go in now. Watch your step near the broken wall."
        or "Police investigation. Someone broke into this house and stole a TM. Please stay outside.")
end
actors.place {id = "cerulean-officer", zone = 458, x = 175, z = 75, sprite = 72,
    when = function() return not state.gotSSTicket end, talk = officer}
actors.place {id = "cerulean-officer-side", zone = 458, x = 176, z = 75, sprite = 72,
    when = function() return state.gotSSTicket end, talk = officer}

-- Without Cut, the way south goes through the burgled house. The gap is the
-- last row of the city, so its tile answers for the tree on the Route 5 side.
local function cutTree()
    if moves.cut() then state.cutCerulean = true return true end
end
local function treeStands() return not state.cutCerulean end
actors.place {id = "cerulean-tree", zone = 458, x = 171, z = 95, sprite = moves.cutTreeSprite, dir = 1,
    when = treeStands, talk = function(actor) if cutTree() then actor:Despawn() end end}
Q.map(471):onInteract(171, 95, cutTree, treeStands)

actors.place {id = "cerulean-owner", zone = 461, x = 4, z = 5, sprite = 63,
    talk = function()
        Q.say(player:hasItem(items.tm28) and "You found Dig! Keep it. My Diglett can learn the move on its own."
            or "The thief took my Dig TM! I was going to teach it to my Diglett.")
    end}
actors.place {id = "cerulean-resident", zone = 461, x = 10, z = 8, sprite = 15, dir = 2,
    talk = function() Q.say("See that hole in the back wall? That's how the thief got away!") end}

local function challengeThief(actor)
    local pos = actor:Inspect()
    if not pos or state.gotTM28 then return end
    if not state.beatCeruleanThief then
        Q.say("Rocket: What hole? I was just passing through! You didn't see a thing!")
        if not Trainer.fight(city:npc(pos.object), "Grunt", rocket.male[2], {{66,17,62,67,43,116,2}, {96,17,15,95,50,93,29}}, {id = "cerulean-thief"}) then return end
        state.beatCeruleanThief = true
        Q.say("Rocket: All right, I stole it. Take it back!")
    end
    if not player:receiveItem(items.tm28) then
        Q.say("Rocket: Your Bag's full! I'll wait while you make room.")
        return
    end
    state.gotTM28 = true
    Q.reward(items.tm28, "TM28", "Dig", items.keyItemJingle)
    Q.say("Rocket: I'm out of here!")
    local p = player:position()
    local path = p.x == 179 and p.z == 69 and {M.down(1), M.right(3), M.down(9)}
        or {M.right(3), M.down(10)}
    actors.leave(actor, path)
end
actors.place {id = "cerulean-thief", zone = 458, x = 178, z = 69, sprite = rocket.male[1], dir = 2,
    when = function() return not state.gotTM28 end, talk = challengeThief}

city:onStep(function(e)
    if not state.beatCeruleanRival and e.x >= 167 and e.x <= 169 and e.z == 67 then
        local rival = Patrol.GetNPC("cerulean-rival")
        if rival then Q.run("cerulean-rival", function() challengeRival(rival) end) end
    elseif not state.beatCeruleanThief and e.x == 178 and (e.z == 68 or e.z == 70) then
        local thief = Patrol.GetNPC("cerulean-thief")
        if thief then
            Q.run("cerulean-thief", function()
                thief:Face(e.z == 68 and 0 or 1)
                challengeThief(thief)
            end)
        end
    end
end)
