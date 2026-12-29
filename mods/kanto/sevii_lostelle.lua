local speak = require("mods.actors.speaker")
local keys = require("sevii_items")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Patrol = require("actors"), require("mods.actors.patrol")
local World, Trainer = require("mods.world-kit.world"), require("trainer")
local fx, items = require("mods.visual-effects.field"), require("items")
local M, state = Patrol.Move, Q.data
local corner, town = Q.map(835), Q.map(812)
local ASKED, DISPUTE, CLEAR, RETURNING, HOME = 1, 2, 3, 4, 5
local function stage() return state.lostelleStage or 0 end
local function visit() return state.seviiTrip == 1 end
local function wait(n) for _ = 1, n do coroutine.yield() end end
local function face(dir)
    for _ = 1, 16 do
        if G.GetPlayerFacing() == dir then break end
        G.HoldDirections(dir)
        coroutine.yield()
    end
    G.HoldDirections()
end
local function place(zone, id, sprite, x, z, dir, when, talk)
    actors.place {zone=zone, id=id, sprite=sprite, x=x, z=z, dir=dir, when=when, talk=talk}
end
local function give(id, label, key)
    if not Q.player:receiveItem(id) then return Q.say("Your Bag is full. I'll keep the " .. label .. " here for you.") end
    state[key] = true
    Q.reward(id, label, "Sevii Islands", items.keyItemJingle)
end

local function father()
    if stage() < HOME then
        if visit() then return Q.say("Please look for my daughter Lostelle on Three Island. She likes picking Berries in the forest.") end
        return Q.say("I'm expecting a delivery from Bill. He knows how much I love unusual stones.")
    end
    if visit() then
        Q.say("What's that you're carrying? A Meteorite? Where did you find it?")
        if not keys.migrate() then return Q.say("Make some room in your Bag and come back.") end
        if not keys.exchange({items.meteorite}) then return end
        state.seviiTrip = 2
        Q.say("You handed over the Meteorite. Bill sent it? Thank him for me when you get back to One Island!")
    end
    if not state.lostelleStone then return give(81, "Moon Stone", "lostelleStone") end
    Q.say("I put Bill's Meteorite on the top shelf. Lostelle checks it for shooting stars every night.")
end
place(835, "lostelle-dad", 24, 8, 6, 1, nil, father)
local function daughter()
    Q.say("Lostelle: Daddy and I packed two lunches today. You can have one next time we go picking Berries!")
end
place(835, "lostelle-back", 9, 7, 6, 3, function()
    return stage() >= RETURNING and state.seviiTrip ~= 3
end, daughter)
place(837, "lostelle-home", 9, 10, 8, 1, function()
    return state.seviiTrip == 3 and stage() == HOME
end, daughter)

local function lunch(dad)
    Q.walk(dad, {M.left(2), M.right(2)})
    Q.say("Where's Lostelle? She always brings me lunch at noon. It's nearly closing time!")
    dad:Face(1)
    wait(16)
    local p = Q.player:position()
    if p and p.z == 9 then
        if p.x ~= 7 then Q.player:walkTo(7, 9) end
        Q.walk(dad, {M.down(3)})
        dad:Face(2)
        face(3)
    end
    Q.say("Do you know my daughter? She went picking Berries on Three Island. Please go look for her!")
    G.PlaySound(1365)
    if p and p.z == 9 then Q.player:walkTo(6, 9) wait(15) face(3) end
    local rider = Patrol.SpawnNPC {id="lostelle-visitor", zone=835, sprite=62, x=7, z=9, dir=0}
    if rider then
        Q.walk(rider, {M.up(1)})
        for _, dir in ipairs({2,3,0}) do rider:Face(dir) wait(15) end
    end
    Q.say("Biker: Hey! Where's the rest of the gang? This is Three Island, right?")
    Q.say("Wrong stop! This is Two Island. And get that bike off my floor!")
    if rider then
        rider:Face(1)
        wait(12)
        Q.walk(rider, {M.down(1)})
        rider:Despawn()
    end
    G.PlaySound(1365)
    wait(18)
    Q.say("Tire marks all the way to the door... Never mind the floor. Please find Lostelle!")
    state.lostelleStage = ASKED
    local info = dad:Inspect()
    if info and info.z == 9 then Q.walk(dad, {M.up(3)}) dad:Face(1) end
end
-- Wait for the placement callbacks after a door transition or an escort warp.
corner:onIdle(function()
    if not visit() then return end
    if stage() == 0 then
        local dad = Patrol.GetNPC("lostelle-dad")
        if dad then Q.run("lostelle-lunch", function() lunch(dad) end) end
    elseif stage() == RETURNING then
        local girl, dad = Patrol.GetNPC("lostelle-back"), Patrol.GetNPC("lostelle-dad")
        if not (girl and dad) then return end
        Q.run("lostelle-reunion", function()
            face(0)
            dad:Face(2)
            Q.say("Lostelle! I'm so sorry. I thought you'd just lost track of time. Thank you for bringing her home!")
            girl:Face(3)
            Q.say("Lostelle: It's all right, Daddy. I made a new friend!")
            girl:Face(1)
            Q.say("Lostelle: Did you want to show Daddy that rock? He's right next to me.")
            state.lostelleStage = HOME
        end)
    end
end)

Q.map(812):onEnter(function()
    if visit() then state.seviiDetour = true end
end)
place(812, "lostelle-port", 26, 123, 74, 2, nil, function()
    if stage() >= RETURNING then return Q.say("They found Lostelle! The whole harbor was waiting for that news.") end
    if stage() >= CLEAR then return Q.say("The last bike is aboard. Now we can look for that little girl.") end
    Q.say("A gang of bikers just rode into town. I could hear their engines over the ferry horn.")
end)

local teams = {
    {{109,37,26,114,108,124,33}, {88,37,1,151,103,107,124}},
    {{109,38,26,114,108,124,33}},
    {{88,38,1,124,107,103,151}},
    {{110,39,26,120,124,108,114}, {89,39,1,124,107,103,151}},
}
local names = {"Mack", "Len", "Joss", "Paxton"}
local lines = {
    "Mack: Better count your cash now. You won't have much left!",
    "Len: You're from Kanto too! Whose side are you on?",
    "Joss: The boss came here for a vacation. You just ruined it!",
    "Paxton: My crew is my responsibility. I'll settle this myself!",
}
local function rider(i) return Patrol.GetNPC("lostelle-bike-" .. i) end
local function moveAcross(actor, from, to, vertical, back)
    local steps = {}
    if back then steps[#steps+1] = M.up(vertical) end
    if from ~= to then steps[#steps+1] = (from < to and M.right or M.left)(math.abs(to-from)) end
    if not back then steps[#steps+1] = M.down(vertical) end
    return Q.walk(actor, steps)
end
local function accuse()
    Q.say("Resident: You tore up our gardens! Who's in charge of this gang?")
    Q.say("Paxton: Me. We're on vacation. If your island can't handle a few bikes, that's your problem.")
    Q.say("Resident: We're searching for a lost child. Clear the road!")
    state.lostelleStage = DISPUTE
end
local function challenge(x)
    if stage() == ASKED then accuse() end
    if stage() ~= DISPUTE then return end
    local first = rider(1)
    if not first then return end
    local approached = x and moveAcross(first, 121, x, 1)
    if speak(first, Q.ask, "Mack: You want us off this road? Think you can take us on?") ~= 1 then
        if x then Q.player:walkTo(x, 69) end
        if approached then moveAcross(first, x, 121, 1, true) end
        first:Face(2)
        return
    end
    for i, team in ipairs(teams) do
        local actor = rider(i)
        if not actor then return end
        if i == 4 and x then
            if x == 121 then Q.walk(first, {M.left(1)}) end
            moveAcross(actor, 121, x, 2)
        end
        if i == 3 then
            for j=5,7 do
                local watcher = rider(j)
                if watcher then watcher:Face(j == 5 and 3 or 2) end
            end
        end
        speak(actor, Q.say, lines[i])
        if not Trainer.fight(town:npc(actor:Inspect().object), names[i], 72, team, {id="lostelle-duel-" .. i}) then return end
        if i == 1 and approached then moveAcross(first, x, 121, 1, true) end
    end
    speak(rider(4), Q.say, "Paxton: You win. We're heading back to Kanto. Boys, take the ferry!")
    state.lostelleStage = CLEAR
    local function clear()
        for i=1,7 do local actor = rider(i) if actor then actor:Despawn() end end
    end
    if not fx.run(36, function(t, rect)
        rect(-256, 0, 896, 216, 0, math.min(255, t*17, (37-t)*17))
        if t == 18 then clear() end
    end) then clear() end
end
local function present() return visit() and stage() < CLEAR end
local spots = {{121,66}, {118,66}, {124,66}, {121,65}, {118,65}, {124,65}, {125,66}}
for i, pos in ipairs(spots) do
    place(812, "lostelle-bike-" .. i, 12573, pos[1], pos[2], 2, present, function()
        if i == 7 then return Q.say("See that road? It belongs to the Kanto Riders now!") end
        if stage() == 0 then return Q.say("We're waiting for our boss. One of our guys took the wrong ferry.") end
        challenge()
    end)
end
local function remaining() return visit() and stage() < RETURNING end
place(812, "lostelle-defender", 24, 117, 65, 3, remaining, function()
    if stage() < CLEAR then return Q.say("Those tires crushed every flower we planted. Can you help us?") end
    if state.lostelleRestore then return Q.say("The road is quiet at last. Thanks again!") end
    if Q.ask("You stood up for all of us! Will you take this Full Restore?") == 1 then
        give(23, "Full Restore", "lostelleRestore")
    end
end)
place(812, "lostelle-guide", 14, 117, 66, 3, remaining, function()
    if stage() < CLEAR then return Q.say("They won't let anyone search the woods. A little girl is missing!") end
    Q.say("Follow the road north, then cross Bond Bridge to the west. Lostelle picks Berries in the northwest corner of Berry Forest.")
end)
town:onStep(function(e)
    if not present() or stage() == 0 or e.x < 119 or e.x > 123 then return end
    if e.z == 69 and stage() == ASKED then Q.run("lostelle-dispute", accuse)
    elseif e.z == 68 and e.dir ~= 1 then Q.run("lostelle-duels", function() challenge(e.x) end) end
end)

local escort = World.warp {zone=835, x=7, z=7, dir=0, retry=require("scene_retry")(16),
    accepted=function() state.lostelleStage = RETURNING end}
place(887, "lostelle-forest", 9, 8, 14, 1, function()
    return visit() and stage() == CLEAR
end, function(girl)
    if not state.lostelleEscorted then
        local before = girl:Inspect()
        Q.say("Lostelle: Don't move! Every time I try to leave, something comes out of the trees...")
        girl:ApproachPlayer(1, before.dir)
        girl:Face(2)
        wait(16)
        girl:Face(3)
        wait(8)
        girl:Face(2)
        Q.say("Lostelle: There it is again! It's staring right at me!")
        G.PlayCry(97)
        local outcome = Q.wildBattle(97, 30)
        if outcome ~= G.OUTCOME_WIN and outcome ~= G.OUTCOME_CAUGHT and outcome ~= G.OUTCOME_FLED then return end
        girl:Face(before.dir)
        if Q.player:receiveItem(163) then
            Q.reward(163, "Iapapa Berry", "Berry Forest", items.keyItemJingle)
        else
            Q.say("Lostelle: I picked this Iapapa Berry for you, but your Berry pocket is full.")
        end
        Q.say("Lostelle: What's your name? " .. G.GetPlayer().name .. "? I'm Lostelle! Let's go back to Daddy together.")
        state.lostelleEscorted = true
    end
    if not escort() then Q.say("Lostelle: Can we try the path home again?") end
end)
