-- The VS Seeker arranges one rematch at a time with a Gym Leader. Celio hands
-- it over once his machine reaches Kanto. The Leader waits in a fixed place
-- with a full team. The first win earns a reward. Any Leader can be fought
-- again with the same team, but never twice in a row.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Movement = require("mods.actors.patrol").Move
local actors, items = require("actors"), require("items")
local leaders, view, Trainer = require("vs_leaders"), require("vs_view"), require("trainer")
local Oak = require("oak_challenge")
local s = Q.data
local Seeker = {}

local KEY = {A = 1, B = 2, right = 16, left = 32, up = 64, down = 128}

local function id(leader) return "vs-" .. leader.name:lower():gsub("%W", "") end

local function beaten(slot) return (s.vsBeaten or 0) & 1 << slot - 1 ~= 0 end
local function total()
    local n = 0
    for slot = 1, #leaders do if beaten(slot) then n = n + 1 end end
    return n
end

local function cards()
    local list = {}
    for slot, leader in ipairs(leaders) do
        local locked = not s[leader.beaten]
        local early = leader.last and total() < #leaders - 1
        list[slot] = {leader = leader, slot = slot - 1, locked = locked, beaten = beaten(slot),
            early = early, open = not (locked or early), active = not locked and s.vsChallenge == slot,
            resting = s.vsLast == slot}
    end
    return list
end

-- Draw until `handle` returns true, then wait for the buttons to be released.
local function window(draw, handle)
    local size, held, closing = {width = 640, height = 360}, 0xffff, false
    while true do
        local p = G.FieldPanel()
        if closing then p:fill(0, 0, 1, 1, 0, 0) else draw(p, size) end
        local input = p:show()
        if not input then return end
        size = input
        if closing then
            if input.buttons == 0 then return end
        else
            closing = handle(input.buttons & ~held, input.hit)
        end
        held = input.buttons
        coroutine.yield()
    end
end

-- A reward stays owed until the Bag has room for it.
local function collect(slot)
    local bit = 1 << slot - 1
    if (s.vsPrizes or 0) & bit ~= 0 then return true end
    if not Q.player:receiveItem(leaders[slot].item) then return false end
    s.vsPrizes = (s.vsPrizes or 0) | bit
    return true
end
local function collectOwed()
    for slot, leader in ipairs(leaders) do
        if beaten(slot) and (s.vsPrizes or 0) & 1 << slot - 1 == 0 then
            if collect(slot) then Q.reward(leader.item, leader.prize, "Reward from " .. leader.name, items.keyItemJingle)
            else Q.say("Make room in your Bag for " .. leader.name .. "'s reward.") end
        end
    end
end

-- A beaten Leader stays in place until the farewell ends.
local pending, refresh, stale, leaving = false, {}, false, nil
local function open()
    if not s.vsLinked then
        return Q.say("No one answers. A powerful machine could help the VS Seeker reach distant Trainers.")
    end
    collectOwed()
    local list, cursor = cards(), s.vsChallenge or 1
    window(function(p, size) view.grid(p, size, list, cursor, total()) end, function(keys, hit)
        if keys & KEY.B ~= 0 then return true end
        if hit and list[hit] then cursor = hit end
        local column, row = (cursor-1) % 4, (cursor-1)//4
        if keys & KEY.right ~= 0 then column = (column + 1) % 4 end
        if keys & KEY.left ~= 0 then column = (column - 1) % 4 end
        if keys & (KEY.up | KEY.down) ~= 0 then row = 1 - row end
        cursor = row*4 + column + 1
        local card = list[cursor]
        if keys & KEY.A == 0 then return end
        if not card.open or card.resting then G.PlaySound(1370) return end
        s.vsChallenge = not card.active and cursor or nil
        stale = true
        G.PlaySound(1365)
        list = cards()
    end)
end

local function fight(slot, actor)
    local leader, again = leaders[slot], beaten(slot)
    local info = actor:Inspect()
    if not info then return end
    Q.say(leader.before)
    local won = Trainer.fight(Q.map(leader.zone):npc(info.object), leader.name, leader.class, leader.party, {
        id = id(leader), ai = 7, moneyRate = 25, double = leader.double, defeat = leader.defeat,
        onDefeat = function()
            Q.player:heal()
            Q.say(leader.lost)
        end,
    })
    if not won then return end
    s.vsChallenge, s.vsLast, leaving = nil, slot, slot
    s.returnWins = (s.returnWins or 0) + 1
    s.vsBeaten = (s.vsBeaten or 0) | 1 << slot - 1
    local received = collect(slot)
    Q.say(leader.after)
    local at = Q.player:position()
    local steps = {}
    for _, step in ipairs(leader.around and at and at.z > leader.z and leader.around or leader.leave) do
        steps[#steps+1] = Movement[step[1]](step[2])
    end
    actors.leave(actor, steps, "stairs")
    leaving = nil
    if again then return end
    G.PlaySound(1365)
    window(function(p, size) view.victory(p, size, leader, slot - 1, total()) end, function(keys)
        return keys & (KEY.A | KEY.B) ~= 0
    end)
    if not received then Q.say("Your Bag is full. Make room, then use the VS Seeker to collect your reward.") end
    if Oak.waiting() then Oak.invite() end
end

-- A Leader who left for a rematch is not at the Gym.
function Seeker.home(slot) return function() return s.vsChallenge ~= slot end end

-- Celio links the VS Seeker to his machine. Older saves may already hold one.
-- Returns false when there is nothing left to hand over.
function Seeker.fromCelio()
    if s.vsLinked then return false end
    Q.say("Celio: Oh, and one more thing! My machine can reach Kanto's Gym Leaders. They all want a rematch with the Champion!")
    if not Q.player:hasItem(items.vsSeeker) then
        if not Q.player:receiveItem(items.vsSeeker) then
            Q.say("Celio: I have a VS Seeker for you. Make room in your Bag, then come and see me.")
            return true
        end
        s.vsSeeker, s.vsLinked = true, true
        Q.reward(items.vsSeeker, "VS Seeker", "Key Items", items.keyItemJingle)
    else
        s.vsSeeker, s.vsLinked = true, true
        Q.say("Celio connected your VS Seeker to the Network Machine!")
    end
    Q.say("Celio: Use it from your Bag to call a Gym Leader. Be careful: they aren't holding back anymore!")
    return true
end

function Seeker.register()
    Q.onReady(function()
        pending, stale, leaving = false, false, nil
        if s.vsSeeker and not Q.player:hasItem(items.vsSeeker) then Q.player:receiveItem(items.vsSeeker) end
    end)
    Mod.OnFieldItem(function(e)
        if e.item ~= items.vsSeeker or not s.vsSeeker then return end
        pending = true
        return true
    end)
    for slot, leader in ipairs(leaders) do
        refresh[leader.zone] = actors.place {zone = leader.zone, id = id(leader),
            sprite = leader.sprite, x = leader.x, z = leader.z, dir = leader.dir,
            when = function() return s.vsChallenge == slot or leaving == slot end,
            talk = function(actor) fight(slot, actor) end}
    end
    for _, zone in ipairs(require("geography").zones) do
        local map = Q.map(zone)
        map:onIdle(function()
            if pending then
                pending = false
                Q.run("vs-seeker", open)
            elseif stale then
                -- The player may be standing where the Leader waits.
                stale = refresh[zone] ~= nil and refresh[zone]() == false
            end
        end)
    end
    actors.place {zone = 547, id = "vs-coach", sprite = 26, x = 5, z = 13, dir = 1, talk = function()
        if not s.vsLinked then
            return Q.say("Gym Leaders hold back at their Gyms. They save their real teams for a Champion!")
        end
        if Oak.waiting() then
            return Q.say("All eight Leaders, at full strength? I heard Prof. Oak wants to see you at his lab!")
        end
        Q.say("A Gym Leader never takes two rematches in a row. Give them time to train, and call someone else!")
    end}
end

return Seeker
