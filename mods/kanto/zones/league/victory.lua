local L = require("campaign.kanto_text")
local slidingGate = require("systems.field.sliding_gate")
local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local Trainer = require("systems.trainers.trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local s, actors = Q.data, require("characters.actors")
local fieldMoves = require("systems.field.field_moves")
local effects = require("mods.visual-effects.field")
local cutscene = require("mods.cutscene-kit.cutscene")
local onEnd = require("mods.scenario-kit.scene").onEnd

-- All grooves point south. The native Castelia switch lies two tiles
-- below the stationary player once the Strength animation has ended.
local function pressPlate()
    local lit = true
    local function clear()
        if lit then effects.radialLight() lit=false end
    end
    onEnd(clear)
    G.PlaySound(1370)
    cutscene.animate(16, function(t)
        effects.radialLight{radius=3,falloff=11,edge=0xffb52c,glow=true,
            opacity=math.min(144,t*32,(17-t)*18),offsetX=0,offsetY=34}
    end)
    clear()
end

World.group({751, 752, 753}, function()
    s.victoryDrop = nil
    for i = 1, 4 do s["victoryPlate"..i] = nil end
end)

-- Each stone slides south along a short groove. Recreate it on the plate after a reload.
local function stone(zone, key, x, z, gateX, gateZ, reverse, dropped)
    local hole = not gateX
    local open
    if not hole then
        -- Block both halves of the rock. Only the far side offers the return path.
        local dx, dz = reverse[1], reverse[2]
        local cross = World.warp {zone=zone, x=gateX-dx, z=gateZ-dz}
        local back = {x=gateX+dx, z=gateZ+dz, inspect=function()
            Q.say(L("victory.a_narrow_return_passage_leads_around"))
            cross(Q.player:position().dir)
        end}
        local panels = {{gateX+.5+dx*.5, gateZ+.5+dz*.5, 1.5*math.abs(dz), -1.5*dx}}
        open = slidingGate {zone=zone, key=key, x=gateX, z=gateZ, panels=panels, back=back, focus=true, silentLatch=true,
            inspect=function()
                Q.say(dropped and L("victory.the_last_plate_is_bare_look") or
                    L("victory.a_rock_blocks_the_passage_push"))
            end}
        actors.place {zone=zone, id=key.."Rest", x=x, z=z+1, sprite=206, dir=1,
            when=function() return s[key] end}
    end
    actors.place {zone=zone, id=key, x=x, z=z, sprite=206, dir=1,
        when=function() return not s[key] and (not dropped or s.victoryDrop) end,
        talk=function(actor)
            local p = Q.player:position()
            if not p or p.x ~= x or p.z ~= z-1 then return Q.say(L("victory.the_groove_runs_south_push_from")) end
            if not fieldMoves.strength(hole and L("victory.use_strength_to_push_the_boulder") or
                L("victory.use_strength_to_slide_the_boulder")) then return end
            local ok, _, info = Q.walk(actor, {Patrol.Move.down(1)}, 120)
            if not ok or info.z ~= z+1 then return end
            if hole then
                if not actor:Despawn() then return end
                Mod.Game.PlaySound(1370) -- SEQ_SE_WALL_HIT
                s[key] = true
                return Q.say(L("victory.a_crash_echoes_below_the_boulder"))
            end
            pressPlate()
            open()
            return Q.say(L("victory.the_plate_sinks_the_rock_slides"))
        end}
end
stone(751,"victoryPlate1",8,19,14,14,{0,-1})
stone(752,"victoryPlate2",8,20,8,14,{0,-1})
stone(753,"victoryPlate3",10,9,15,10,{1,0})
stone(753,"victoryDrop",22,13)
stone(752,"victoryPlate4",22,15,24,20,{0,1},true)
local puzzle = require("mods.puzzle-kit.puzzle").bind(Q)
puzzle.teleporter({name="victory-shaft", zone=753, x=22, z=14}, {zone=752, x=22, z=14, dir=1},
    function() Q.say(L("victory.loose_gravel_gives_way_under_your")) end)

require("quests.legendary") {
    intro = require("systems.field.field_lighting").bird{species=146, sound=1815, cry=72, pan=18, tint=0xbf3910, flare=0xffda73},
    -- It leaves the summit after a knockout or escape and is back on the next visit.
    onMiss = function(actor, outcome)
        if outcome == G.OUTCOME_WIN or outcome == G.OUTCOME_FLED then
            actor:Despawn()
            Q.say(L("victory.moltres_flew_away"))
        end
    end,
    zone = 874, id = "emberMoltres", sprite = 4243, x = 15, z = 11,
    species = 146, level = 50, flag = "beatMoltres",
    prompt = L("victory.a_single_feather_sets_the_dust"),
}

local groundItem = require("systems.field.pickup")
local function pickup(index, zone, x, z, id, label)
    groundItem(zone, "victoryItem" .. index, x, z, id, label)
end
pickup(1,751,5,6,662,L("victory.tm43_sky_attack"))
pickup(2,751,25,17,50,L("victory.a_rare_candy"))
pickup(3,752,12,24,663,L("victory.tm17_submission"))
pickup(4,752,5,6,27,L("victory.a_full_heal"))
pickup(5,752,20,10,664,L("victory.tm05_mega_kick"))
pickup(6,752,27,24,55,L("victory.a_guard_spec"))
pickup(7,753,5,23,29,L("victory.a_max_revive"))
pickup(8,753,25,24,391,L("victory.tm64_explosion"))

local man, woman, belt, nerd = {30,50}, {31,49}, {46,51}, {73,52}
local function trainer(i, zone, x, z, dir, range, kind, name, party, before, after)
    Trainer.place {zone = zone, id = "victoryTrainer" .. i,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after}
end
trainer(1,751,13,16,3,2,woman,L("victory.lina"),{{53,42,7,154,103,185,6}, {77,42,50,97,36,83,23}, {78,42,50,31,83,23,45}, {37,42,18,53,109,98,286}, {38,42,18,219,261,109,83}},
    L("victory.hear_those_claws_on_the_stone"), L("victory.persian_heard_you_before_i_did"))
trainer(2,751,17,7,2,4,man,L("victory.roy"),{{20,42,50,162,228,184,98}, {2,42,65,75,79,230,235}, {8,42,67,55,44,229,39}, {5,42,66,53,163,108,184}, {6,42,66,53,17,108,184}},
    L("victory.my_first_partner_brought_four_friends"), L("victory.we_grew_up_on_the_same"))
trainer(3,752,11,18,1,3,belt,L("victory.bo"),{{67,43,62,193,279,233,66,item=241}, {66,43,62,233,66,238,184,item=241}, {67,43,62,193,279,233,66,item=241}},
    L("victory.i_train_by_moving_rocks_how"), L("victory.try_pushing_south_along_the_groove"))
trainer(4,752,6,11,3,3,nerd,L("victory.pip"),{{96,41,15,96,94,244,207}, {97,41,15,29,139,96,94}, {64,41,39,105,248,272,94}, {64,41,39,105,248,272,94}},
    L("victory.watch_the_pendulum_swing"), L("victory.i_nearly_fell_asleep_myself"))
trainer(5,752,13,5,2,3,man,L("victory.len"),{{53,44,7,6,185,103,154}, {55,44,13,93,103,244,154}},
    L("victory.my_partners_disagree_about_water"), L("victory.they_agree_on_a_good_battle"))
trainer(6,752,27,9,2,2,nerd,L("victory.hugo"),{{5,40,66,232,108,184,53}, {131,40,11,109,195,58,240}, {108,40,20,23,35,50,21}},
    L("victory.my_thermometer_just_melted"), L("victory.follow_the_heat_around_the_east"))
trainer(7,752,23,23,3,3,nerd,L("victory.dex"),{{122,48,43,94,272,3,227}},
    L("victory.one_more_invisible_wall_for_you"), L("victory.that_was_my_last_trick_good"))
trainer(8,753,12,22,2,4,man,L("victory.max"),{{103,42,34,121,93,78,79}, {28,42,8,154,129,40,28}, {91,42,75,131,191,62,48}, {101,42,43,209,49,103,113}, {59,42,22,172,46,44,36}},
    L("victory.five_partners_five_different_climates"), L("victory.we_take_turns_picking_the_campsite"))
trainer(9,753,7,8,3,2,woman,L("victory.ivy"),{{69,42,34,75,51,78,77}, {70,42,34,75,51,79,77}, {71,42,34,75,51,78,79}, {46,42,27,74,163,141,78}, {47,42,27,147,163,141,77}},
    L("victory.my_garden_grows_in_the_dark"), L("victory.i_carry_a_little_sunlight_in"))
trainer(10,753,19,12,3,2,man,L("victory.dean"),{{99,41,52,12,23,341,145}, {61,42,11,34,3,55,95}, {73,42,29,112,35,61,51}, {117,42,38,55,108,239,43}, {9,43,67,55,44,229,240}},
    L("victory.we_climbed_here_from_the_coast"), L("victory.drop_the_rock_down_that_shaft"))
trainer(11,753,24,21,2,3,woman,L("victory.faye"),{{35,42,56,113,322,3,227}, {39,42,56,47,34,205,50}, {53,42,7,6,185,44,103}, {87,42,47,329,36,156,62}, {113,42,30,47,121,135,107}},
    L("victory.need_a_break_my_team_just"), L("victory.chansey_likes_the_warm_air_down"))

-- Species without Double-Edge in the Kanto portion of FireRed's tutor learnsets.
local excluded = {}
for _, species in ipairs({10,11,13,14,88,89,92,93,100,101,109,110,129,132}) do excluded[species] = true end
actors.place {zone=752, id="victory-double-edge", sprite=46, x=26, z=12, dir=1,
    talk=require("characters.move_specialists").tutor("taughtDoubleEdge", 38, L("victory.double_edge"),
        L("victory.double_edge_hurts_the_user_too"),
        function(mon) return mon.species <= 151 and not excluded[mon.species] end)}
