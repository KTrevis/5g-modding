local L = require("campaign.kanto_text")
local Trainer = require("systems.trainers.trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("characters.actors")
local items = require("data.items")
local hall, library, attic, lab = 735, 736, 737, 738

actors.onEnter(726, function()
    state.mansionSwitch, state.mansionLatch = false, false
end)

local lighting = require("systems.field.field_lighting")
local cutscene = require("mods.cutscene-kit.cutscene")
local kit = require("mods.puzzle-kit.puzzle")
local puzzle = kit.bind(Q, actors.onEnter)
local shutters = puzzle.switch(state, "mansionSwitch")
-- Kenon's steel door pivots at its right edge. Sideways doors use both
-- faces and a crossbar that is visible when viewed edge-on.
local function panelsAt(x, z, sideways)
    local dx, dz = sideways and 0 or 1.25, sideways and 1.25 or 0
    local panels = sideways and {{x+.5, z+1.0625}, {x+.625, z-.0625}, {x+1.0625, z+.5}}
                            or {{x+1.0625, z+.5}}
    -- The crossbar is wider than the wall. Park it beyond the room once
    -- retracted, keeping the original column unique for each shutter.
    local function offset(index, fraction)
        return index == 3 and fraction == 1 and 32 or dz*fraction
    end
    return function(from, to)
        for i, p in ipairs(panels) do
            G.MoveProp(p[1]+dx*from, p[2]+offset(i, from), p[1]+dx*to, p[2]+offset(i, to))
        end
    end
end

local function gate(zone, x, z, openOn, sideways)
    shutters.add(zone, x, z, openOn, panelsAt(x, z, sideways),
        function() Q.say(L("mansion.a_steel_shutter_the_crest_matches")) end)
end
gate(hall, 13, 18, true)
gate(library, 15, 14, false, true)
gate(library, 15, 23, true, true)
gate(attic, 11, 18, true)
gate(lab, 12, 17, false)
gate(lab, 18, 22, true, true)

local function slide(doors, nearest)
    G.PlaySound(nearest.closed() and 1366 or 1365) -- SEQ_SE_CLOSE1 / OPEN2
    kit.slide(doors, 30, cutscene.animate)
end

local function statue(zone, x, z)
    local nearest = assert(shutters.nearest(zone, x, z))
    Q.map(zone):onInteract(x, z, function()
        if Q.ask(L("mansion.one_stone_eye_sinks_under_your")) ~= 1 then return end
        local player = Q.player:position()
        local on = not state.mansionSwitch
        lighting.shot(x, z, 12, function(camera, _, glow)
            cutscene.wait(14)
            G.PlaySound(1367) -- SEQ_SE_BEEP
            -- The stone face sits 30 DS pixels above the camera target.
            cutscene.animate(38, function(t)
                local pulse = math.min(1, t/10, (38-t)/18)
                glow(on and 0xff3519 or 0x42ebff, 2, 8, math.floor(166*pulse), 0, -30)
            end)
            if camera then
                camera.pan(nearest.x, nearest.z, 22)
                cutscene.wait(32)
            end
            slide(shutters.toggle(zone), nearest)
            if camera and player then
                cutscene.wait(12)
                camera.pan(player.x, player.z, 22)
                cutscene.wait(32)
            end
        end)
        Q.say(on and L("mansion.the_shutters_clatter_into_place") or L("mansion.the_shutters_slide_back"))
    end)
end
statue(hall, 11, 20)
statue(hall, 11, 16)
statue(library, 12, 12)
statue(library, 18, 12)
statue(attic, 9, 16)
statue(attic, 13, 20)
statue(lab, 10, 15)
statue(lab, 15, 20)
statue(lab, 21, 20)

-- The service corridor can only be opened from the landing.
local bolt
bolt = puzzle.gate(hall, 20, 24, function() return not state.mansionLatch end, panelsAt(20, 24, true),
    function()
        if Q.player:position().x ~= 21 then Q.say(L("mansion.the_bolt_is_on_the_other")) return end
        state.mansionLatch = true
        slide({bolt}, bolt)
        Q.say(L("mansion.you_draw_the_bolt_the_front"))
    end)

puzzle.teleporter({name="mansionFall", zone=attic, x=9, z=23, width=4},
    {zone=hall, x=23, z=19}, function()
        return Q.ask(L("mansion.you_can_see_the_ground_floor")) == 1
    end)
puzzle.teleporter({name="mansionFall", zone=attic, x=19, z=23, width=2},
    {zone=library, x=21, z=24}, function()
        return Q.ask(L("mansion.a_bookcase_pokes_through_the_floor")) == 1
    end)

local function journal(zone, x, z, text)
    for dx = -1, 1 do Q.map(zone):onInteract(x + dx, z, function() Q.say(text) end) end
end
journal(library, 12, 9, L("mansion.diary_july_5_guyana_south_america"))
journal(library, 8, 23, L("mansion.diary_july_10_we_named_the"))
journal(attic, 12, 10, L("mansion.diary_february_6_mew_gave_birth"))
journal(lab, 14, 25, L("mansion.diary_september_1_mewtwo_is_too"))

local groundItem = require("systems.field.pickup")
local function pickup(index, zone, x, z, item, label, hidden)
    local flag = index == 0 and "gotSecretKey" or "mansionItem" .. index
    groundItem(zone, flag, x, z, item, label, {
        hidden = hidden, key = index == 0 and {title = L("mansion.secret_key"), location = L("mansion.pok_mon_mansion")},
        full = L("mansion.your_bag_is_full_you_can"),
    })
end
pickup(1, hall, 7, 10, 78, L("mansion.an_escape_rope"))
pickup(2, hall, 24, 22, 48, L("mansion.a_carbos"))
pickup(3, library, 24, 16, 49, L("mansion.a_calcium"))
pickup(4, attic, 7, 24, 24, L("mansion.a_max_potion"))
pickup(5, attic, 24, 10, 47, L("mansion.an_iron"))
pickup(6, lab, 23, 10, 50, L("mansion.a_rare_candy"))
pickup(7, lab, 6, 25, 23, L("mansion.a_full_restore"))
pickup(8, lab, 16, 27, 341, L("mansion.tm14_blizzard"))
pickup(9, lab, 22, 26, 349, L("mansion.tm22_solarbeam"))
pickup(10, hall, 6, 24, 81, L("mansion.a_moon_stone"), true)
pickup(11, attic, 6, 14, 29, L("mansion.a_max_revive"), true)
pickup(12, lab, 6, 12, 50, L("mansion.a_rare_candy"), true)
pickup(0, lab, 23, 21, items.secretKey, L("mansion.the_secret_key"))

local scientist, burglar = {73, 52}, {61, 57}
local function trainer(index, zone, x, z, role, name, party, before, after)
    Trainer.place {zone = zone, id = "mansionTrainer" .. index,
        x = x, z = z, dir = 1, sight = 2, sprite = role[1],
        name = name, class = role[2], party = party,
        before = before, after = after}
end
trainer(1, hall, 15, 13, scientist, L("mansion.ames"), {{101,29,43,103,49,209,120}, {110,29,26,123,120,124,108}},
    L("mansion.hold_still_im_measuring_the_charge"), L("mansion.all_the_statues_share_one_circuit"))
trainer(2, library, 8, 14, burglar, L("mansion.kit"), {{4,34,66,232,108,184,53}, {5,34,66,232,108,184,53}},
    L("mansion.i_found_these_books_first"), L("mansion.the_shelves_are_full_of_field"))
trainer(3, attic, 8, 11, burglar, L("mansion.rook"), {{38,38,18,52,98,109,219}},
    L("mansion.keep_your_voice_down_the_floor"), L("mansion.the_wide_gap_goes_all_the"))
trainer(4, attic, 21, 14, scientist, L("mansion.ives"), {{81,33,42,49,86,209,199}, {82,33,42,48,49,86,209}, {100,33,43,49,209,120,205}},
    L("mansion.did_you_trip_the_alarm"), L("mansion.the_narrow_gap_drops_you_back"))
trainer(5, lab, 12, 22, burglar, L("mansion.ashby"), {{58,34,22,43,316,36,172}, {77,34,50,52,23,83,36}},
    L("mansion.hands_off_my_haul"), L("mansion.try_the_statue_between_the_two"))
trainer(6, lab, 21, 12, scientist, L("mansion.lin"), {{81,34,42,49,86,209,199}, {101,34,43,49,209,120,205}},
    L("mansion.who_let_you_into_the_specimen"), L("mansion.we_kept_the_gym_key_in"))

-- Le journal du 1er septembre reste accessible des deux côtés de Red.
local patrol = require("mods.actors.patrol")
local move = patrol.Move
local duelRed = require("zones.mt_silver.red_duel")
local startMusic = require("systems.trainers.rival_music")
local function reading()
    return state.beatSilphBoss and not state.foughtRedMansion and not state.leagueChampion
end

local function challenge(red)
    if not reading() or G.PartyCount() == 0 then return end
    local p = Q.player:position()
    local restore = startMusic("red")
    red:Face(0)
    cutscene.wait(30)
    Q.say(L("mansion.red_is_reading_the_last_entry"))
    Q.say(L("mansion.mewtwo_is_too_powerful"))
    red:Face(p.x < 14 and 2 or p.x > 14 and 3 or 1)
    cutscene.wait(20)
    Q.say(L("mansion.red"))
    if Q.ask(L("mansion.red_holds_up_a_pok_ball")) ~= 1 then
        red:Face(0)
        return restore()
    end
    local won = duelRed("mansion", Q.map(lab):npc(red:Inspect().object), "foughtRedMansion", restore)
    if won == nil then red:Face(0) return restore() end
    if not won then return end
    red:Face(0)
    cutscene.wait(42)
    Q.say(L("mansion.red_traces_the_name_mewtwo_with"))
    cutscene.wait(24)
    local side = p.x < 14 and move.right or move.left
    actors.leave(red, {side(2), move.up(3)}, "fade", function(actor)
        state.foughtRedMansion = true
        return actor:Despawn()
    end)
    restore()
end

actors.place {zone=lab, id="red-mansion", sprite=require("data.rival_sprites").red.sprite,
    x=14, z=26, dir=0, when=reading, talk=challenge}
Q.map(lab):onStep(function(e)
    if not reading() or math.abs(e.x-14)+math.abs(e.z-26) ~= 1 then return end
    local red = patrol.GetNPC("red-mansion")
    if red then Q.run("red-mansion", function() challenge(red) end) end
end)
