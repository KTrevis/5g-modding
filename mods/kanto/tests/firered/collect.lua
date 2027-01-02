-- Load map registrations with inert field APIs. No scene or battle is started.
local root = "mods/kanto/"
package.path = root .. "?.lua;" .. package.path
local classes = dofile(root.."data/classes.lua")
package.preload["data.classes"] = function() return classes end
local noop = {}
setmetatable(noop, {__index=function(_,k) if type(k)~="number" then return noop end end, __call=function() return noop,noop end,
    __concat=function() return "" end, __add=function() return 0 end, __sub=function() return 0 end})
local function read(path)
    local f = assert(io.open(path))
    local src = f:read("a")
    f:close()
    return src
end

-- Some scenes pass parties through local registration helpers instead of Trainer.place.
local helpers = {
    blaine={"station","i","name","party"}, hideout={"trainer","n",'"Rocket"',"party"},
    saffron={"karate","index","name","party"}, tower_fuji={"guard","n",'"Rocket"',"team"},
    sevii_ember={"guard","id",'"Rocket"',"party"},
}
local function collect(file, src, record)
    local state, listener = {}, nil
    local _, nativeCalls = src:gsub(":battle%s*%(", "")
    assert(nativeCalls == ((file=="blue" or file=="champion") and 1 or 0), file.." unaccounted native fight")
    local quest = setmetatable({data=state,active=function() return file=="blue" and "blue" or "maitre" end},getmetatable(noop))
    local trainer = {watch=noop,place=function(spec)
        record(spec.id,spec.name,spec.party,spec)
        return noop,noop
    end}
    local modules = {["campaign.kanto_text"]=require("campaign.kanto_text"),["data.classes"]=classes,["data.trainer_rows"]=function(row) return row end,["systems.travel.ferry_boarding"]=function() return noop,nil,0,0 end,["systems.trainers.trainer"]=trainer, ["mods.scenario-kit.quest"]=quest,
        ["data.rival_sprites"]=dofile(root.."data/rival_sprites.lua"), ["characters.rocket"]=dofile(root.."characters/rocket.lua"), kenon_npcs=dofile(root.."kenon_npcs.lua"),
        ["zones.pallet.intro"]={rival=function() return "Blue" end},["systems.field.field_journal"]={notes={},interview=noop}}
    local env = setmetatable({record=record,require=function(name) return modules[name] or noop end,
        Mod={Game=noop,On=function(event,fn) if event=="battle.trainer_mon" then listener=fn end end}}, {__index=_G})
    if file=="blue" then modules["zones.pallet.starter"]=assert(load(read(root.."zones/pallet/starter.lua"),"@starter","t",env))() end
    if file=="elite_four" then
        modules["zones.league.league"]={round=function() return function() return true end,function() return false end end}
        modules["characters.actors"]={onEnter=noop,place=function(spec)
            for i=1,2 do
                state.leagueChampion,state.seviiComplete=i==2,i==2
                trainer.fight=function(_,name,_,party) record(name..i,name,party) return false end
                spec.talk(noop)
            end
        end}
    end
    if file=="sevii_tower" then
        -- Exercise the real floor selection and max-level rule. Stop at the
        -- last party submission, before the course timer and rewards.
        modules["zones.sevii.sevii_courses"]=dofile(root.."zones/sevii/sevii_courses.lua")
        env.Mod.Game={GetParty=function()
            return {{level=24,hp=1,isEgg=0},{level=53,hp=1,isEgg=0},{level=90,hp=0,isEgg=1}}
        end}
        modules["characters.actors"]={onEnter=noop,place=function(spec)
            local mode,round=spec.id:match("^trial%-(%d+)%-(%d+)%-1$")
            if not mode then return end
            state.towerMode,state.towerWins=tonumber(mode),tonumber(round)-1
            local leg=0
            trainer.fight=function(_,name,_,party,options)
                leg=leg+1
                assert(options.id=="trial-"..mode.."-"..round.."-"..leg)
                record("course"..mode..round..leg,name,party)
                return leg < #modules["zones.sevii.sevii_courses"][state.towerMode][tonumber(round)]
            end
            spec.talk()
        end}
    end
    local helper=helpers[file]
    local handled=0
    if helper then
        local fn,id,name,party=table.unpack(helper)
        local prefix = file=="sevii_ember" and "" or file
        src=src:gsub("(local function "..fn.."%b())","%1 record('"..prefix.."'.."..id..","..name..","..party..")")
        handled=1
    end
    -- Evaluate inline fight arguments in their module's lexical scope, including
    -- the starter selection and the assembled late and early Route 22 parties.
    local extra={}
    local function append(code) extra[#extra+1]=code end
    local function variants(key,code)
        append("for i=1,3 do state.starterChoice1g=i "..code.." record('"..key.."'..i,'Blue',party) end")
    end
    if file=="route22" then
        local code=assert(src:match("(local team = teams%[state.starterChoice1g%].-)local won = Trainer.fight"))
        for _,late in ipairs({"false","true"}) do variants(late=="true" and "route22Late" or "route22Early","local late="..late.." "..code) end
        handled=1
    elseif file=="eon_museum" then
        append("record('museum-steven','Steven',team)")
        handled=1
    elseif file=="sevii_lostelle" then
        append("for i,party in ipairs(teams) do record('lostelle'..i,names[i],party) end")
        handled=1
    elseif file=="sevii_sapphire" then
        for name,id,party in src:gmatch('duel%(actor, (L%b()), [^,]+, "(%w+)",%s*(%b{})') do
            append("record('"..id.."',"..name..","..party..")")
        end
        handled=1
    elseif file=="sevii_ember" then
        append("record('ice-poacher','Rocket',"..assert(src:match('"ice%-poacher", (%b{})'))..")")
    elseif file=="silph_office" then
        append("record('silph-executives','Executives',squad)")
        handled=1
    elseif file=="red_duel" or file=="elite_four" or file=="sevii_tower" then handled=1 end
    for args in src:gmatch("Trainer%.fight%s*(%b())") do
        local name,expr=args:match("^%([^,]+,%s*([^,]+),[^,]+,%s*(.*)")
        local party=expr:match("^%b{}") or expr:match("^team%b()")
        if party then
            handled=handled+1
            if name=="name" then
                local selectTeam=src:match("local team = teams%[state.starterChoice1g%]") or ""
                variants(file,selectTeam.." local party="..party)
            else
                append("record('"..file.."-'.."..name..","..name..","..party..")")
            end
        end
    end
    local _,calls=src:gsub("[%w_]+%.fight%s*%(","")
    assert(calls==handled,file.." unaccounted fight")
    local result=assert(load(src.."\n"..table.concat(extra,"\n"),"@"..file,"t",env))()
    if file=="red_duel" then
        for _,stage in ipairs({"forest","ship","mansion"}) do
            for choice=1,3 do
                state.starterChoice1g=choice
                trainer.fight=function(_,name,_,party) record("red-"..stage..choice,name,party) return true end
                assert(result(stage,noop,noop))
            end
        end
    end
    if file=="editor_actors" then result.place() end
    if file=="sevii_tower" then result(noop,noop) end
    if listener then
        -- The suffix in pret names the rival’s starter. The player chooses
        -- Bulbasaur, Charmander or Squirtle in that order in Kanto.
        for round=1,file=="blue" and 1 or 2 do
            for choice=1,3 do
                state.starterChoice1g=choice
                state.seviiComplete,state.leagueChampion=round==2,round==2
                local party={}
                for i=0,5 do
                    local e={trainer_id=file=="blue" and 53 or 591,index=i}
                    listener(e)
                    if e.species then party[i+1]={e.species,e.level,e.ability,e.move1,e.move2,e.move3,e.move4,item=e.item} end
                    if file=="blue" then break end
                end
                record(file..round..choice,"Blue",party)
            end
        end
    end
end

return function(record)
    local files=assert(io.popen("find mods/kanto -name '*.lua' ! -path '*/tests/*'"))
    for path in files:lines() do
        local file=path:match("([^/]+)%.lua$")
        local src=read(path)
        if file~="rematches" and file~="rematch_teams" and file~="oak_team" and file~="oak_challenge" and not file:match("^vs_")
            and (src:find([=[require%s*%(?%s*["']systems%.trainers%.trainer["']]=]) or src:find(":battle%s*%(") or src:find("battle.trainer_mon",1,true)) then
            collect(file,src,function(id,name,party,spec) record(file,id,name,party,spec) end)
        end
    end
    files:close()
end
