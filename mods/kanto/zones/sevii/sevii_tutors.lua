local L = require("campaign.kanto_text")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, moves, items = require("characters.actors"), require("characters.move_specialists"), require("data.items")
local state = Q.data
local ultimate = {
    [3]={338,"taughtFrenzyPlant"}, [6]={307,"taughtBlastBurn"}, [9]={308,"taughtHydroCannon"},
}

local function master()
    if state.taughtBlastBurn and state.taughtHydroCannon and state.taughtFrenzyPlant then
        return Q.say(L("sevii_tutors.youve_learned_all_three_of_my"))
    end
    local mon = G.GetPartyMember(1)
    local lesson = mon and mon.isEgg==0 and ultimate[mon.species]
    if not lesson then return Q.say(L("sevii_tutors.put_venusaur_charizard_or_blastoise_fir")) end
    local move, key = table.unpack(lesson)
    local name = G.MoveName(move)
    if state[key] then return Q.say(L("sevii_tutors.ive_already_passed_on_1_try", name)) end
    if Q.ask(L("sevii_tutors.may_i_teach_1_my_ultimate", mon:Name(), name)) ~= 1 then return end
    if Q.ask(L("sevii_tutors.i_can_only_teach_1_once", name)) ~= 1 or not mon:IsValid() then return end
    if moves.teach(mon,move,name) then
        state[key]=true
        Q.say(L("sevii_tutors.1_learned_2_give_it_time", mon:Name(), name))
    end
end
actors.place {zone=836,id="brink-master",sprite=29,x=4,z=5,dir=1,talk=master}

local TINY, BIG = 86, 87
local function recall(mon)
    local known, options, ids = {}, {}, {}
    for i=1,4 do known[mon["move"..i]]=true end
    -- BW_MOVE_MAX. Only level-up moves available at this level, never TMs or egg moves.
    for id=1,559 do
        if not known[id] then
            local how=G.SpeciesLearns(mon.species,mon.form,id,mon.level)
            if how and how>0 and how & 1 ~= 0 then
                options[#options+1], ids[#ids+1] = G.MoveName(id), id
            end
        end
    end
    if #options==0 then Q.say(L("sevii_tutors.your_pok_mon_already_knows_everything")) return end
    local offset=0
    while true do
        local page={}
        for i=offset+1,math.min(offset+5,#options) do page[#page+1]=options[i] end
        if #options>5 then page[#page+1]=L("sevii_tutors.more_moves") end
        local choice=Q.choose(L("sevii_tutors.which_move_should_it_remember"),page)
        if not choice then return end
        if #options<=5 or choice<#page then return ids[offset+choice] end
        offset=offset+5
        if offset>=#options then offset=0 end
    end
end
local function reminder()
    local bag=G.GetInventory()
    local tiny,big=bag:Count(TINY)>=2,bag:Count(BIG)>=1
    if not tiny and not big then return Q.say(L("sevii_tutors.ill_help_a_pok_mon_remember")) end
    if Q.ask(L("sevii_tutors.trade_mushrooms_for_a_move_your"))~=1 then return end
    local mon,why=Q.choosePokemon(L("sevii_tutors.who_needs_a_reminder"),function(m)
        if m.isEgg==0 then return m:Name() end
    end)
    if why=="empty" then return Q.say(L("sevii_tutors.come_back_with_a_pok_mon")) end
    if not mon then return end
    local move=recall(mon)
    if not move or not mon:IsValid() then return end
    local name=G.MoveName(move)
    if tiny and big then
        local choice=Q.choose(L("sevii_tutors.which_mushrooms_will_you_give_me"),{L("sevii_tutors.two_tinymushrooms"),L("sevii_tutors.one_big_mushroom")})
        if not choice then return end
        tiny=choice==1
    end
    local fee=tiny and L("sevii_tutors.two_tinymushrooms_2") or L("sevii_tutors.one_big_mushroom_2")
    if Q.ask(L("sevii_tutors.teach_1_for_2", name, fee))~=1 or not mon:IsValid() then return end
    if moves.teach(mon,move,name,function()
        if bag:Remove(tiny and TINY or BIG,tiny and 2 or 1) then return true end
        Q.say(L("sevii_tutors.check_your_bag_again"))
    end) then
        Q.say(L("sevii_tutors.1_remembered_2_thanks_for_the", mon:Name(), name))
    end
end
actors.place {zone=837,id="island-reminder",sprite=24,x=4,z=5,dir=3,talk=reminder}

-- The map already contains the full gallery. The digger blocks its one-tile neck.
actors.place {zone=890,id="path-digger",sprite=64,x=8,z=15,dir=0,
    when=function() return G.NationalDex()~=1 end,
    talk=function() Q.say(L("sevii_tutors.keep_back_im_cutting_through_this")) end}
actors.place {zone=890,id="path-prospector",sprite=64,x=14,z=14,dir=1,
    when=function() return G.NationalDex()==1 end,
    talk=function()
        if state.threeIsleNugget then return Q.say(L("sevii_tutors.i_can_feel_the_sea_breeze")) end
        Q.say(L("sevii_tutors.i_broke_through_to_the_other"))
        if not Q.player:receiveItem(items.nugget) then return Q.say(L("sevii_tutors.come_back_with_room_for_a")) end
        state.threeIsleNugget=true
        Q.reward(items.nugget,L("sevii_tutors.nugget"),L("sevii_tutors.three_isle_path"),items.keyItemJingle)
    end}
