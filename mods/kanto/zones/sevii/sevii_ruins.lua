local L = require("campaign.kanto_text")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Trainer, moves = require("characters.actors"), require("systems.trainers.trainer"), require("systems.field.field_moves")
local classes = require("data.classes")
local fx, M = require("mods.visual-effects.field"), require("mods.actors.patrol").Move
local s = Q.data

local function quake()
    local p = Q.player:position()
    local function strike(t)
        if t == 1 or t == 23 then
            G.PlaySound(1370)
            G.FocusCamera(p.x+1, p.z, 3)
        elseif t == 5 or t == 27 then
            G.FocusCamera(p.x-1, p.z, 4)
        elseif t == 10 or t == 32 then
            G.FocusCamera(p.x, p.z, 4)
        end
    end
    fx.run(42, strike)
    G.FollowPlayer()
    G.PlaySound(1369)
    Q.say(L("sevii_ruins.a_deep_rumble_rolls_out_to"))
end
-- The original seven starting positions and pressure plates, translated by (+8,+8).
-- Keep each boulder where it was pushed across saves within this visit.
local initial = {{15,14},{16,14},{16,17},{14,18},{16,18},{14,17},{14,14}}
local seats = {{15,10},{12,12},{18,12},{13,14},{17,14},{13,16},{17,16}}
local rocks, strength = {}, false
local function plate(x,z)
    for i,seat in ipairs(seats) do
        if x==seat[1] and z==seat[2] then return 1 << (i-1) end
    end
end
local function remember()
    local cells = {}
    for i,r in ipairs(rocks) do cells[i]=string.char(r.x,r.z) end
    s.tanobyLayout=table.concat(cells)
end
actors.onEnter(816,function()
    -- Leaving the cave resets a jammed puzzle. The seven occupied plates are permanent.
    if s.tanobyStones~=127 then s.tanobyStones=nil end
    s.tanobyLayout=nil
    strength=false
end)
actors.onEnter(948,function()
    strength=false
    local p=Q.player:position()
    if not p then return false end
    local legacy = not s.tanobyLayout and s.tanobyStones~=127 and s.tanobyStones~=nil
    for _,cell in ipairs(initial) do
        if p.x==cell[1] and p.z==cell[2] then legacy=true end
    end
    for i,r in ipairs(rocks) do
        if s.tanobyLayout then
            r.x,r.z=s.tanobyLayout:byte(i*2-1,i*2)
        elseif ((s.tanobyStones or 0) & (1 << (i-1)))~=0 then
            r.x,r.z=table.unpack(seats[i])
        elseif legacy then
            -- A pre-update save can put the player on a new starting tile.
            local x,z=table.unpack(seats[i])
            r.x,r.z=x+(x==15 and 0 or x<15 and 1 or -1), z+(x==15 and 1 or 0)
        else
            r.x,r.z=table.unpack(initial[i])
        end
    end
    remember()
end)
local function push(rock,actor)
    if plate(rock.x,rock.z) then return Q.say(L("sevii_ruins.the_stone_fits_snugly_into_its")) end
    local p = Q.player:position()
    local dx,dz = rock.x-p.x,rock.z-p.z
    if math.abs(dx)+math.abs(dz)~=1 then return end
    local x,z = rock.x+dx,rock.z+dz
    if z>21 then return Q.say(L("sevii_ruins.keep_the_way_out_clear")) end
    if not strength then
        if not moves.strength(L("sevii_ruins.use_strength_to_move_boulders_until")) then return end
        strength=true
    end
    local step = dx==-1 and M.left or dx==1 and M.right or dz==-1 and M.up or M.down
    local ok,_,info = Q.walk(actor,{step(1)},120)
    if not ok or info.x~=x or info.z~=z then
        return Q.say(L("sevii_ruins.it_wont_budge_that_way_leave"))
    end
    rock.x,rock.z=x,z
    remember()
    local flag=plate(x,z)
    if flag then s.tanobyStones=(s.tanobyStones or 0) | flag end
    Q.player:walkTo(x-dx,z-dz)
    if s.tanobyStones==127 then return quake() end
    if flag then
        G.PlaySound(1370)
        Q.say(L("sevii_ruins.click_the_switch_sank_into_the"))
    end
end
for i,cell in ipairs(initial) do
    local rock={zone=948,id="tanoby-rock-"..i,sprite=206,x=cell[1],z=cell[2],dir=1}
    rock.talk=function(actor) push(rock,actor) end
    rocks[i]=rock
    actors.place(rock)
end

Mod.On("encounter.wild", function(e)
    if e.zone >= 949 and e.zone <= 955 and s.tanobyStones ~= 127 then return true end
end)

local function bug(i, name, x, z, sprite, class, party, hello, after)
    Trainer.place {zone=888, id="patternTrainer"..i, x=x, z=z, dir=1, sight=2,
        sprite=sprite, class=class, name=name, party=party, before=hello, after=after}
end
bug(1,L("sevii_ruins.bethany"),48,15,35,18,{{113,50,30,47,121,111,113}},
    L("sevii_ruins.i_packed_a_whole_basket_of"), L("sevii_ruins.chansey_likes_to_share_hers_with"))
bug(2,L("sevii_ruins.allison"),10,5,35,18,{{35,48,56,322,236,113,309}, {35,48,56,322,236,113,309}, {36,48,56,47,3,107,118}},
    L("sevii_ruins.watch_the_pattern_of_their_steps"), L("sevii_ruins.the_biggest_one_leads_the_dance"))
bug(3,L("sevii_ruins.garret"),51,6,0x3129,classes.bugCatcher,{{214,49,62,280,68,36,179}},
    L("sevii_ruins.i_found_a_champion_on_this"), L("sevii_ruins.that_horn_can_lift_a_whole"))
bug(4,L("sevii_ruins.jonah"),12,13,0x3129,classes.bugCatcher,{{193,45,3,197,253,17,48}, {15,45,68,228,42,97,283}, {193,46,3,197,253,17,48}, {15,47,68,228,42,97,283}},
    L("sevii_ruins.get_ready_for_a_whole_swarm"), L("sevii_ruins.i_can_tell_them_apart_by"))
bug(5,L("sevii_ruins.vance"),37,23,0x3129,classes.bugCatcher,{{48,48,14,78,60,79,94}, {49,48,19,78,16,60,79}},
    L("sevii_ruins.i_followed_a_trail_of_sparkling"), L("sevii_ruins.it_leads_right_back_to_this"))
bug(6,L("sevii_ruins.nash"),32,5,0x312B,classes.youngster,{{70,47,34,78,51,230,75}, {70,47,34,78,51,230,75}, {71,49,34,22,79,230,75}},
    L("sevii_ruins.those_leaves_have_teeth_want_to"), L("sevii_ruins.nobody_ever_asks_for_a_closer"))
bug(7,L("sevii_ruins.cordell"),52,20,11,2,{{83,48,51,14,97,163,206}, {83,48,51,14,97,163,206}},
    L("sevii_ruins.i_sent_them_out_for_firewood"), L("sevii_ruins.both_came_back_with_leeks"))
bug(8,L("sevii_ruins.dalia"),8,21,15,3,{{187,46,34,79,73,178,72}, {187,47,34,79,73,178,72}, {188,47,34,79,73,178,72}, {188,48,34,79,73,178,72}},
    L("sevii_ruins.one_gust_and_my_team_will"), L("sevii_ruins.i_always_carry_a_net_on"))
bug(9,L("sevii_ruins.joana"),39,6,15,3,{{209,49,22,122,46,99,36}},
    L("sevii_ruins.dont_let_that_scowl_scare_you"), L("sevii_ruins.she_just_wants_someone_to_play"))
bug(10,L("sevii_ruins.riley"),6,9,0x312A,classes.camper,{{127,49,52,280,12,66,14}, {214,50,62,280,68,36,179}},
    L("sevii_ruins.which_is_stronger_pincers_or_a"), L("sevii_ruins.i_think_well_call_it_a"))
bug(11,L("sevii_ruins.marcy"),19,23,15,3,{{46,48,27,147,163,74,202}, {46,48,27,147,163,74,202}, {47,49,27,141,147,163,74}},
    L("sevii_ruins.i_collect_mushrooms_in_the_shade"), L("sevii_ruins.these_are_already_spoken_for"))
bug(12,L("sevii_ruins.layton"),30,19,64,74,{{28,48,8,40,163,129,154}, {95,48,69,225,201,21,231}, {28,48,8,40,163,129,154}},
    L("sevii_ruins.look_at_all_these_bare_patches"), L("sevii_ruins.i_wonder_what_tunnels_run_beneath"))
