local L = require("campaign.kanto_text")
local Gym = require("mods.gym-kit.gym")
local classes = require("data.classes")
local Patrol = require("mods.actors.patrol")
local region = require("campaign.region")
local registry = require("mods.regions.registry")
local rocket = require("characters.rocket")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local startRivalMusic = require("systems.trainers.rival_music")
local moves = require("systems.field.field_moves")
local state, player, M = Q.data, Q.player, Patrol.Move
local actors, Trainer, items = require("characters.actors"), require("systems.trainers.trainer"), require("data.items")
local city, gym = Q.map(458), Q.map(464)
local misty, junior, swimmer = gym:npc(0), gym:npc(1), gym:npc(2)
local CASCADE = 1

misty:visibleWhen(require("systems.trainers.vs_seeker").home(2))
actors.onTalk(misty, Gym.leader {
    id = "beatMisty", badge = CASCADE, region = region, receiveBadge = registry.receiveBadge,
    retire = {"beatCeruleanJunior", "beatCeruleanSwimmer"},
    challenge = function()
        Q.say(L("cerulean.misty_see_how_still_the_pool"))
        return Trainer.fight(misty, L("cerulean.misty"), classes.misty, {{120,18,30,33,106,105,352}, {121,21,30,129,105,229,352}})
    end,
    victory = function() Q.say(L("cerulean.misty_you_kept_your_footing_through")) end,
    retry = L("cerulean.misty_come_back_for_your_cascade"),
    earned = function()
        Q.say(L("cerulean.1_received_the_cascade_badge", G.GetPlayer().name))
        Q.say(L("cerulean.misty_once_you_have_hm01_a"))
    end,
    prize = {
        flag = "gotTM11", item = items.tm11, title = L("cerulean.tm11"), caption = L("cerulean.water_pulse"), jingle = items.keyItemJingle,
        full = L("cerulean.misty_make_room_in_your_bag"),
    },
    after = function()
        Q.say(L("cerulean.misty_water_pulse_can_confuse_your"))
    end,
})

local function gymTrainer(npc, flag, z, dir, sight, name, class, party, before, after)
    Trainer.place {npc = npc, zone = 464, id = flag, leader = "beatMisty", lane = z,
        dir = dir, sight = sight, name = name, class = class, party = party,
        fieldText = true, before = before, after = after}
end

gymTrainer(junior, "beatCeruleanJunior", 7, 3, 4, L("cerulean.diana"), 3, {{118,19,33,39,346,48,30}},
    L("cerulean.diana_my_goldeen_can_hear_your"),
    L("cerulean.diana_misty_trains_here_long_after"))
-- Luis swims beside the walkway. He sees one tile, so he never climbs out.
gymTrainer(swimmer, "beatCeruleanSwimmer", 13, 2, 1, L("cerulean.luis"), 84,
    {{116,16,33,145,108,43}, {90,16,75,33,110,333,48}},
    L("cerulean.luis_one_more_lap_no_lets"),
    L("cerulean.luis_you_made_it_past_me"))
actors.place {id = "cerulean-guide", zone = 464, x = 10, z = 16, sprite = 82, dir = 2,
    talk = function()
        Q.say(state.beatMisty and L("cerulean.that_cascade_badge_looks_good_on")
            or L("cerulean.misty_trains_water_types_grass_and"))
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
    local restoreMusic, battleMusic = startRivalMusic()
    local name = state.rivalName or L("character.blue")
    local steps = {}
    if pos.z < p.z and pos.x ~= p.x then
        steps[1] = (pos.x > p.x and M.left or M.right)(math.abs(p.x - pos.x))
    end
    if p.z > pos.z + 1 then steps[#steps + 1] = M.down(p.z - pos.z - 1) end
    if #steps > 0 then Q.walk(actor, steps) end
    if pos.z < p.z then actor:Face(1) end
    Q.say(L("cerulean.1_hey_2_i_just_got", name, G.GetPlayer().name))
    -- Old saves only recorded the parcel stage. Recover the original
    -- starter explicitly, even if the player already boxed or traded it.
    while not rivalStarter[state.starterChoice1g] do
        state.starterChoice1g = Q.choose(L("cerulean.which_pok_mon_did_you_choose"),
            {L("cerulean.bulbasaur"), L("cerulean.charmander"), L("cerulean.squirtle")})
    end
    local won = Trainer.fight(city:npc(pos.object), name, classes.blue, {
        {17,17,51,33,28,16,98}, {63,16,28,100},
        {19,15,50,33,39,98},
        rivalStarter[state.starterChoice1g],
    }, {music = battleMusic})
    restoreMusic()
    if not won then return end
    state.beatCeruleanRival = true
    Q.say(L("cerulean.1_guess_i_spent_too_long", name))
    Q.say(L("cerulean.1_ive_started_a_field_journal", name))
    Q.say(L("cerulean.field_journal_unlocked_ask_witnesses_to"))
    actors.leave(actor, {p.x == 167 and M.right(1) or M.left(1), M.down(10)})
end
actors.place {id = "cerulean-rival", zone = 458, x = 168, z = 64, sprite = 12548, dir = 1,
    when = function() return not state.beatCeruleanRival end, talk = challengeRival}

-- The officer only leaves the doorway after Bill successfully gives the ticket.
local function officer()
    Q.say(state.gotSSTicket and L("cerulean.you_can_go_in_now_watch")
        or L("cerulean.police_investigation_someone_broke_into"))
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
        Q.say(player:hasItem(items.tm28) and L("cerulean.you_found_dig_keep_it_my")
            or L("cerulean.the_thief_took_my_dig_tm"))
    end}
actors.place {id = "cerulean-resident", zone = 461, x = 10, z = 8, sprite = 15, dir = 2,
    talk = function() Q.say(L("cerulean.see_that_hole_in_the_back")) end}

local function challengeThief(actor)
    local pos = actor:Inspect()
    if not pos or state.gotTM28 then return end
    if not state.beatCeruleanThief then
        Q.say(L("cerulean.rocket_what_hole_i_was_just"))
        if not Trainer.fight(city:npc(pos.object), L("cerulean.grunt"), rocket.male[2], {{66,17,62,67,43,116,2}, {96,17,15,95,50,93,29}}, {id = "cerulean-thief"}) then return end
        state.beatCeruleanThief = true
        Q.say(L("cerulean.rocket_all_right_i_stole_it"))
    end
    if not player:receiveItem(items.tm28) then
        Q.say(L("cerulean.rocket_your_bags_full_ill_wait"))
        return
    end
    state.gotTM28 = true
    Q.reward(items.tm28, L("cerulean.tm28"), L("cerulean.dig"), items.keyItemJingle)
    Q.say(L("cerulean.rocket_im_out_of_here"))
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
