local L = require("campaign.kanto_text")
local Q, actors = require("mods.scenario-kit.quest"), require("characters.actors")
local s = Q.data
local function host(zone,id,sprite,x,z,talk,when,dir)
    actors.place {zone=zone,id=id,sprite=sprite,x=x,z=z,dir=dir or 1,when=when,
        talk=type(talk)=="function" and talk or function() Q.say(talk) end}
end
local journal = require("systems.field.field_journal")
local notes, interview = journal.notes, journal.interview
for i=1,8 do
    local n = notes[i]
    host(n[1],"journal-"..i,n[3],n[4],n[5],interview(i),n[7],n[8])
end
host(497,"tower-news",21,3,15,L("exploration.a_stranger_offered_me_money_for"),nil,2)
host(497,"tower-pair",28,5,13,L("exploration.in_a_double_battle_check_who"))
host(596,"cycle-dream",26,3,15,L("exploration.i_saved_every_coin_for_a"),nil,2)
host(492,"league-help",26,3,15,function()
    Q.say(s.beatSilphBoss and L("exploration.i_sent_the_elite_four_a")
        or L("exploration.why_havent_the_elite_four_come"))
end,nil,0)
host(625,"park-album",14,3,15,L("exploration.my_pok_dex_had_a_dozen"),nil,2)
host(727,"locked-gym",18,3,15,function()
    Q.say(s.beatBlaine and L("exploration.blaine_finally_had_a_spare_key") or L("exploration.the_gym_door_is_locked_the"))
end,nil,0)
host(727,"link-room",44,5,13,L("exploration.we_used_to_meet_upstairs_and"))
