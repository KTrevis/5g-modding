local Q, actors = require("mods.scenario-kit.quest"), require("actors")
local s = Q.data
local function host(zone,id,sprite,x,z,talk,when,dir)
    actors.place {zone=zone,id=id,sprite=sprite,x=x,z=z,dir=dir or 1,when=when,
        talk=type(talk)=="function" and talk or function() Q.say(talk) end}
end
local journal = require("field_journal")
local notes, interview = journal.notes, journal.interview
for i=1,8 do
    local n = notes[i]
    host(n[1],"journal-"..i,n[3],n[4],n[5],interview(i),n[7],n[8])
end
host(497,"tower-news",21,3,15,"A stranger offered me money for a Cubone skull. I told the police where to find him.",nil,2)
host(497,"tower-pair",28,5,13,"In a Double Battle, check who your move will hit. Your partner might be in range!")
host(596,"cycle-dream",26,3,15,"I saved every coin for a Bicycle. Now I need the courage to ride down that hill!",nil,2)
host(492,"league-help",26,3,15,function()
    Q.say(s.beatSilphBoss and "I sent the Elite Four a letter about you. They should know who saved our city!"
        or "Why haven't the Elite Four come to help? I can see the guards from here.")
end,nil,0)
host(625,"park-album",14,3,15,"My Pokédex had a dozen empty pages before I went on safari. Bring a little patience!",nil,2)
host(727,"locked-gym",18,3,15,function()
    Q.say(s.beatBlaine and "Blaine finally had a spare key made!" or "The Gym door is locked. The old lab kept a spare key.")
end,nil,0)
host(727,"link-room",44,5,13,"We used to meet upstairs and swap stories about our teams. I still come here on Sundays.")
