local L = require("campaign.kanto_text")
local effects = require("mods.visual-effects.field")
local Patrol = require("mods.actors.patrol")
local Trainer = require("systems.trainers.trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("characters.actors")
local fieldMoves = require("systems.field.field_moves")
local kit = require("mods.puzzle-kit.puzzle")
local puzzle = kit.bind(Q)

-- Route 20 belongs to two independent matrices, one on each side of the caves.
local origins = {[740]={64,384}, [741]={0,416}, [747]={64,384}}
local man, woman, keeper = {40,84}, {41,85}, {30,50}
local function trainer(zone, index, kind, name, x, z, dir, range, party, before, after)
    x, z = x + origins[zone][1], z + origins[zone][2]
    Trainer.place {zone = zone, id = "foamTrainer" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after}
end

trainer(740,1,man,L("seafoam.reed"),25,12,3,4,{{72,30,29,132,51,61,35}, {90,30,75,333,48,62,182}},
    L("seafoam.first_one_to_the_reef_wins"), L("seafoam.i_should_have_said_which_reef"))
trainer(740,2,man,L("seafoam.finn"),34,14,2,3,{{118,29,33,48,30,175,31}, {116,29,33,108,43,55,239}, {120,29,30,105,293,129,61}},
    L("seafoam.i_found_a_star_in_broad"), L("seafoam.staryu_still_glows_under_all_that"))
trainer(740,3,man,L("seafoam.cal"),32,19,2,4,{{60,30,11,95,55,3,240}, {61,30,11,95,55,3,240}},
    L("seafoam.see_those_spirals_under_the_waves"), L("seafoam.i_count_the_turns_to_steady"))
trainer(740,4,man,L("seafoam.hal"),23,24,3,4,{{116,27,33,145,108,43,55}, {72,27,29,48,132,51,61}, {72,27,29,48,132,51,61}, {118,27,33,346,48,30,175}},
    L("seafoam.thats_my_cap_floating_away"), L("seafoam.keep_it_if_it_washes_up"))
trainer(740,5,man,L("seafoam.noel"),36,29,2,4,{{118,29,33,48,30,175,31}, {90,29,75,333,48,62,182}, {119,29,33,48,30,175,31}},
    L("seafoam.watch_my_wake_somethings_gaining_on"), L("seafoam.seaking_could_tow_me_all_the"))
trainer(740,6,man,L("seafoam.ian"),27,32,2,3,{{116,30,33,108,43,55,239}, {116,30,33,108,43,55,239}},
    L("seafoam.can_you_tell_these_twins_apart"), L("seafoam.one_always_aims_for_my_goggles"))
trainer(740,7,woman,L("seafoam.pearl"),21,42,3,4,{{60,27,11,95,55,3,240}, {118,27,33,346,48,30,175}, {119,27,33,346,48,30,175}, {118,27,33,346,48,30,175}, {60,27,11,95,55,3,240}},
    L("seafoam.we_swim_in_formation_count_us"), L("seafoam.the_little_ones_set_the_pace"))
trainer(740,8,woman,L("seafoam.coral"),30,46,2,4,{{118,30,33,48,30,175,31}, {119,30,33,48,30,175,31}},
    L("seafoam.i_followed_a_flash_of_gold"), L("seafoam.all_fins_and_scales_no_treasure"))
trainer(740,9,man,L("seafoam.ari"),32,50,3,3,{{72,27,29,48,132,51,61}, {72,27,29,48,132,51,61}, {120,27,30,229,105,293,129}, {116,27,33,145,108,43,55}, {73,27,29,48,132,51,61}},
    L("seafoam.mind_the_tentacles_below_us"), L("seafoam.turn_west_here_for_the_seafoam"))
trainer(740,10,woman,L("seafoam.liv"),17,47,3,3,{{120,29,30,105,293,129,61}, {120,29,30,105,293,129,61}, {120,29,30,105,293,129,61}},
    L("seafoam.three_stars_make_a_fine_compass"), L("seafoam.unless_they_all_swim_away"))
trainer(741,11,man,L("seafoam.ray"),54,13,2,4,{{90,31,75,333,48,62,182}, {91,31,75,110,48,62,182}},
    L("seafoam.hear_that_snap_over_the_surf"), L("seafoam.cloyster_just_cracked_another_shell"))
trainer(741,12,woman,L("seafoam.fern"),28,16,2,4,{{117,30,38,108,43,55,239}, {116,30,33,108,43,55,239}, {117,30,38,108,43,55,239}},
    L("seafoam.the_tide_brought_in_a_family"), L("seafoam.they_like_the_cold_water_near"))
trainer(747,13,woman,L("seafoam.may"),42,11,2,4,{{119,35,33,48,30,175,31}},
    L("seafoam.i_can_see_the_lab_roof"), L("seafoam.it_vanishes_in_the_trough_of"))
trainer(741,14,woman,L("seafoam.jo"),20,18,3,3,{{72,30,29,132,51,61,35}, {116,30,33,108,43,55,239}, {86,30,47,45,196,62,156}},
    L("seafoam.feel_that_chill_race_me_to"), L("seafoam.i_heard_the_rapids_go_quiet"))
trainer(747,15,man,L("seafoam.otis"),32,17,3,4,{{120,35,30,293,129,61,107}},
    L("seafoam.i_only_brought_one_partner"), L("seafoam.one_is_plenty_for_a_long"))
trainer(741,16,man,L("seafoam.gus"),43,18,3,4,{{116,28,33,145,108,43,55}, {116,28,33,145,108,43,55}, {117,28,38,145,108,43,55}, {116,28,33,145,108,43,55}},
    L("seafoam.how_far_can_you_swim_against"), L("seafoam.i_let_it_carry_me_back"))
trainer(747,17,keeper,L("seafoam.kit"),39,14,2,3,{{22,30,51,45,43,31,228}, {22,30,51,45,43,31,228}, {17,30,51,16,98,18,17}},
    L("seafoam.my_scouts_spotted_a_blue_tail"), L("seafoam.they_came_back_with_frost_on"))
trainer(747,18,woman,L("seafoam.bea"),24,10,3,3,{{90,30,75,333,48,62,182}, {90,30,75,333,48,62,182}, {91,30,75,110,48,62,182}},
    L("seafoam.i_dive_for_shells_at_low"), L("seafoam.these_three_came_up_on_their"))
trainer(747,19,woman,L("seafoam.lou"),22,18,2,4,{{118,31,33,48,30,175,31}, {119,31,33,48,30,175,31}},
    L("seafoam.i_train_between_the_islands"), L("seafoam.look_west_for_the_red_roof"))
trainer(747,20,woman,L("seafoam.iris"),10,12,3,4,{{60,31,11,55,3,240,34}, {119,31,33,48,30,175,31}},
    L("seafoam.last_sprint_before_cinnabar"), L("seafoam.i_can_almost_smell_the_hot"))

local upper = kit.group(state, {"foamWest", "foamEast"}, 3)
local lower = kit.group(state, {"foamDeepWest", "foamDeepEast"}, true)
local calm, deepCalm = upper.solved, lower.solved
local function leave()
    upper.resetIncomplete()
    lower.resetIncomplete()
end
Q.map(741):onEnter(leave)
Q.map(747):onEnter(leave)

local function shaft(floor, x, key)
    local zone, z = 742 + floor, floor == 3 and 16 or 11 + floor
    local function present()
        if floor == 3 then return not state[key] end
        return (state[key] or 0) == floor
    end
    actors.place {zone=zone, id=key..floor, sprite=206, x=x, z=z-1, dir=1, when=present,
        talk=function(actor)
            local ok, why = puzzle.push(actor, {
                x=x, z=z, dx=0, dz=1, steps={Patrol.Move.down(1)}, timeout=120, remove=true,
                allow=function()
                    return fieldMoves.strength(L("seafoam.use_strength_to_push_the_rock"),
                        L("seafoam.a_pok_mon_could_push_this")) == true
                end,
            })
            if why == "side" then return Q.say(L("seafoam.push_from_the_north_side_toward")) end
            if not ok then return end
            Mod.Game.PlaySound(1370) -- SEQ_SE_WALL_HIT
            state[key] = floor == 3 or floor + 1
            if floor < 2 then return Q.say(L("seafoam.the_rock_landed_with_a_thud")) end
            if (floor == 2 and calm()) or (floor == 3 and deepCalm()) then
                return Q.say(L("seafoam.a_splash_echoes_below_the_rushing"))
            end
            return Q.say(L("seafoam.the_rock_splashes_into_the_water"))
        end}
    -- Keep the landing clear of the second pair on B3F.
    local landing = ({13, 14, 14, 20})[floor+1]
    puzzle.teleporter({zone=zone, x=x, z=z, name="seafoam-fall"},
        {zone=zone+1, x=x, z=landing}, function() Q.say(L("seafoam.the_ground_drops_away")) end)
end
for floor = 0, 3 do
    shaft(floor,20,floor == 3 and "foamDeepWest" or "foamWest")
    shaft(floor,26,floor == 3 and "foamDeepEast" or "foamEast")
end

-- The same rectangle drives the visible rapids and the forced movement.
-- Both rock pairs are pushed from the floor above, so entry also covers reloads.
local function current(zone, x, z, width, height, dir, stopped, sweep)
    local map = Q.map(zone)
    map:onEnter(function()
        effects.current{x=x, z=z, width=stopped() and 0 or width, height=height,
            dir=dir, period=zone == 745 and 3 or 2}
    end)
    puzzle.area({zone=zone, x=x, z=z, width=width, height=height, name="seafoam-rapids",
        when=function() return not stopped() end}, function(e) sweep(e.x, e.z) end)
end

current(745, 15, 4, 2, 24, 1, calm, function(x, z)
    -- Avoid the rocks and recesses on the banks at the ends of the channel.
    local landing = math.max(13, math.min(27, z + 3))
    Q.player:walkTo(x, landing)
    Q.player:walkTo(x == 15 and 12 or 19, landing)
end)
current(746, 3, 16, 26, 1, 2, deepCalm, function(x, z)
    local landing = math.max(3, x - 3)
    Q.player:walkTo(landing, z)
    Q.player:walkTo(landing, 19)
end)

require("quests.legendary") {
    zone = 746, id = "seafoamBird", sprite = 4241, x = 16, z = 9,
    intro = require("systems.field.field_lighting").bird{species=144, sound=1717, cry=68, pan=20, tint=0x5da7e8, flare=0xe0ffff},
    species = 144, level = 50, flag = "beatArticuno",
    prompt = L("seafoam.frost_settles_on_your_sleeves_approach"),
}

Q.map(740):onInteract(90,390,function()
    Q.say(L("seafoam.route_19_swim_south_then_turn"))
end)
Q.map(741):onInteract(13,432,function()
    Q.say(L("seafoam.east_entrance_push_both_boulders_down"))
end)
Q.map(747):onInteract(119,400,function()
    Q.say(L("seafoam.west_entrance_cinnabar_island_lies_acro"))
end)
Q.map(746):onInteract(24,21,function()
    Q.say(deepCalm() and L("seafoam.the_water_is_calm_a_cold") or
        L("seafoam.danger_push_both_boulders_into_the"))
end)
Q.map(746):onInteract(9,10,function()
    Q.say(L("seafoam.survey_log_ice_keeps_forming_on"))
end)
