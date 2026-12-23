-- Two independent cursors. Diff compares against an explicit mark. Trace
-- observes the flat campaign session only while the agent requests it.
local function capture()
    local snapshot = {}
    for key,value in pairs(Mod.Session) do
        if type(key)=="string" and key:sub(1,1)~="_" then snapshot[key]=value end
    end
    return snapshot
end

local function changes(before, after)
    local list = {}
    local function add(key)
        local old, new = before[key], after[key]
        list[#list+1] = {key=key,before=old,after=new,
            op=old==nil and "add" or new==nil and "remove" or "update"}
    end
    for key,value in pairs(before) do if value~=after[key] then add(key) end end
    for key in pairs(after) do if before[key]==nil then add(key) end end
    table.sort(list,function(a,b) return a.key<b.key end)
    return list
end

local function build()
    local mark, previous, filter
    local ring, cursor = {}, 0
    local function sample(tick, scene)
        if not previous then return end
        local function record(key, before, after)
            cursor = cursor+1
            ring[(cursor-1)%128+1] = {seq=cursor,tick=tick,zone=Mod.Game.Zone(),scene=scene,
                key=key,before=before,after=after,op=before==nil and "add" or after==nil and "remove" or "update"}
            previous[key] = after
        end
        if filter then
            local value = Mod.Session[filter]
            if previous[filter]~=value then record(filter,previous[filter],value) end
            return
        end
        for key,value in pairs(Mod.Session) do
            if type(key)=="string" and key:sub(1,1)~="_" and previous[key]~=value then
                record(key,previous[key],value)
            end
        end
        for key,value in pairs(previous) do
            if Mod.Session[key]==nil then record(key,value,nil) end
        end
    end
    local function state(tick)
        local G = Mod.Game
        local p = G.FieldReady() and G.GetPlayer().position
        return {tick=tick,flags=capture(),field={zone=G.Zone(),x=p and p.x,z=p and p.z,
            money=G.Money(),party=G.PartyCount()}}
    end
    local function command(args, tick, scene)
        local action, key = args[1], args[2]
        if action=="diff" then
            assert(#args==1 or (#args==2 and key=="mark"), "diff [mark]")
            local now = state(tick)
            if key then mark=now return {marked=true,tick=tick} end
            assert(mark, "run debug diff mark first")
            return {from=mark.tick,to=tick,field=changes(mark.field,now.field),flags=changes(mark.flags,now.flags)}
        end
        if key=="on" then
            assert(#args<=3 and (not args[3] or args[3]:match("^[%w][%w_.-]*$")), "trace on [KEY]")
            previous, filter, ring, cursor = capture(), args[3], {}, 0
        else
            assert(#args<=2, "trace on [KEY] | off | [CURSOR]")
            sample(tick,scene)
            if key=="off" then previous=nil end
        end
        local after = 0
        if key and key~="on" and key~="off" then
            after=assert(math.tointeger(key),"invalid trace cursor")
            assert(after and after>=0 and after<=cursor,"invalid trace cursor")
        end
        local rows = {}
        for n=math.max(after+1,cursor-127),cursor do rows[#rows+1]=ring[(n-1)%128+1] end
        return {active=previous~=nil,key=filter,cursor=cursor,truncated=cursor-after>128,changes=rows}
    end
    return sample, command
end
return build --[[@as BuildCampaignChanges]]
