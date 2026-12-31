local L = require("campaign.kanto_text")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Patrol = require("characters.actors"), require("mods.actors.patrol")
local speak = require("mods.actors.speaker")
local Shop = require("mods.shop-kit.shop")(Q)
local World = require("mods.world-kit.world")
local items, state = require("data.items"), Q.data
local square, shop = 983, 984
local map = Q.map(square)

local function open()
    local hour = G.ClockHour()
    return hour and hour >= 10 and hour < 18
end
local function notice()
    Q.say(L("moon_square.mt_moon_gift_shop_open_daily"))
end
map:onInteract(22, 10, notice)
-- Block the actual transition so the doorstep stays walkable after closing.
local doorX, doorZ = 18, 10
local blocked
local function door()
    local closed = not open()
    if closed == blocked then return end
    if not World.block(doorX, doorZ, closed) then return false end
    blocked = closed
end
actors.onEnter(square, function() blocked = nil return door() end)
map:onIdle(door)
map:onInteract(doorX, doorZ, notice, function() return not open() end)
local counter = Shop.counter{
    prompt = L("moon_square.welcome_what_would_you_like_to"),
    offers = {
        {item=30, label=L("moon_square.fresh_water"), price=200},
        {item=32, label=L("moon_square.lemonade"), price=350},
        {item=31, label=L("moon_square.soda_pop"), price=300},
        {item=items.heartMail, label=L("moon_square.heart_mail"), price=50},
        {item=79, label=L("moon_square.repel"), price=350},
        {item=items.pokeDoll, label=L("moon_square.pok_doll"), price=1000},
    },
    success = L("moon_square.thank_you_have_a_safe_trip"),
    funds = L("moon_square.you_dont_have_enough_money"), failed = L("moon_square.your_bag_is_full"),
}
local function browse()
    if open() then counter() else notice() end
end
actors.place{zone=shop, id="moon-clerk", sprite=77, x=5, z=5, dir=1, talk=browse}
Q.map(shop):onInteract(5, 6, function() speak("moon-clerk", browse) end)
actors.place{zone=shop, id="moon-hiker", sprite=64, x=9, z=7, dir=2, talk=function()
    if state.leagueChampion then
        Q.say(L("moon_square.i_saw_a_clefable_in_the"))
    else
        Q.say(L("moon_square.on_monday_nights_i_hear_little"))
    end
end}
require("systems.field.pickup")(square, "squareMaxRevive", 35, 9, 29, L("moon_square.a_max_revive"), {hidden=true})

-- Count the hours after midnight as part of Monday's visit.
local function monday()
    local hour, day = G.ClockHour(), G.ClockWeekday()
    if not hour or not G.ClockDay then return end
    if day == 1 and hour >= 20 then return G.ClockDay() end
    if day == 2 and hour < 4 then return G.ClockDay() - 1 end
end
local function available()
    local night = monday()
    return night and night > (state.squareMonday or 0)
end
local function currentVisit()
    return state.squareReflection and state.squareMonday and monday() == state.squareMonday
end
local function takeStone(actor)
    if not state.squareStone or not currentVisit() then return end
    if not Q.player:receiveItem(81) then return Q.say(L("moon_square.your_bag_is_full")) end
    state.squareStone = nil
    actor:Despawn()
    Q.say(L("moon_square.you_found_a_moon_stone"))
    Q.reward(81, L("moon_square.moon_stone"), L("moon_square.left_by_the_clefairy"))
end
local refreshStone = actors.place{zone=square, id="moon-gift", sprite=110, x=8, z=11, dir=1,
    when=function() return state.squareStone and currentVisit() end, talk=takeStone}
local shining
local function refresh()
    if state.squareReflection and not currentVisit() then
        state.squareStone, state.squareReflection = nil, nil
        refreshStone()
    end
    local visible = not not (available() or currentVisit())
    if shining == visible then return end
    if visible then
        if not G.MoveProp(9.5, 30, 9.5, 8.75) then return false end
    else
        if not G.MoveProp(9.5, 8.75, 9.5, 30) then return false end
    end
    shining = visible
    if not visible then state.squareStone, state.squareReflection = nil, nil end
    return refreshStone()
end
actors.onEnter(square, function() shining = true return refresh() end)
map:onIdle(refresh)
Mod.On("route.change", function(e)
    if e.prev_zone == square and e.zone ~= square then
        state.squareStone, state.squareReflection = nil, nil
    end
end)

-- Two pairs circle opposite corners of the shore. The other two keep watch
-- at the side stairways. Each path returns to its own starting point.
local M = Patrol.Move
local cast = {
    {7,11,3}, {8,12,0}, {10,12,0}, {11,11,2}, {6,9,1}, {12,9,1},
}
local function dance()
    local night = monday()
    if not available() then return end
    local steps = {
        {M.right(1), M.down(1), M.left(1), M.up(1)},
        {M.left(1), M.up(1), M.right(1), M.down(1)},
        {M.right(1), M.up(1), M.left(1), M.down(1)},
        {M.left(1), M.down(1), M.right(1), M.up(1)},
    }
    local escape = {
        {M.run(2,1), M.run(0,2), M.run(2,3)},
        {M.run(2,2), M.run(0,3), M.run(2,3)},
        {M.run(3,2), M.run(0,3), M.run(3,3)},
        {M.run(3,1), M.run(0,2), M.run(3,3)},
        {M.run(2,3)}, {M.run(3,3)},
    }
    local group = {}
    local function clear()
        for _, actor in ipairs(group) do actor:Despawn() end
    end
    if not Q.player:walkTo(9,15) then return end
    for i, pos in ipairs(cast) do
        local actor = Patrol.SpawnNPC{id="square-clefairy-"..i, sprite=4132, zone=square,
            x=pos[1], z=pos[2], dir=pos[3]}
        if not actor then return clear() end
        group[i] = actor
    end
    G.PlayCry(35)
    if not Q.player:walkTo(9,13) then return clear() end
    for _ = 1, 3 do
        for i, path in ipairs(steps) do group[i]:Play(M.sequence(path)) end
        for i = 1, 4 do Q.waitForWalk(group[i]) end
        G.PlayCry(35)
    end
    for _, actor in ipairs(group) do actor:Face(1) end
    group[2]:Alert()
    Q.say(L("moon_square.clefairy_pi_pi"))
    for i, path in ipairs(escape) do group[i]:Play(M.sequence(path)) end
    for _, actor in ipairs(group) do Q.waitForWalk(actor) actor:Despawn() end
    state.squareMonday, state.squareReflection, state.squareStone = night, true, true
    refreshStone()
    Q.say(L("moon_square.the_clefairy_left_something_by_the"))
end

map:onStep(function(e)
    if Q.active() then return end
    if available() then
        if e.z == 15 and e.x >= 8 and e.x <= 10 then Q.run("moon-dance", dance) end
        return
    end
    if state.leagueChampion and not state.squareStone and (e.x == 4 or e.x == 14)
        and e.z >= 5 and e.z <= 13 and G.RepelSteps() == 0 and math.random(100) == 1 then
        Q.run("moon-clefable", function() Q.wildBattle(36, 42) end)
    end
end)
