-- All state belongs to this campaign VM. Nothing is written to Mod.Session.
local G = Mod.Game
local buildChanges = require("mods.campaign-debugger.changes")
local vectors = {[0]={0,-1}, {0,1}, {-1,0}, {1,0}}
local kinds = {scene=true, wait=true, finish=true, cancel=true, error=true, refused=true,
    stall=true, zone=true, area=true, tile=true, talk=true, step=true, sight=true, approach=true, unseen=true}
local function position()
    if G.FieldReady() then return G.GetPlayer().position end
end

local function build(S)
    local D, zones, history = {}, {}, {}
    local pause, frame, breakpoint, hit, stopFrame
    local serial, tick, started = 0, 0, 0

    local sample, changes = buildChanges()
    local source, stalled
    local function origin()
        if not Mod.SourceLocation then return end
        local nearest
        for level=2,10 do
            local location = Mod.SourceLocation(level)
            if location then
                nearest = nearest or location
                local file = location:match("^(.+):%d+$")
                if file~="scene.lua" and file~="interactions.lua" and file~="placement.lua"
                    and file~="trainer.lua" and file~="puzzle.lua" and file~="inspector.lua" then
                    return location
                end
            end
        end
        return nearest
    end

    function D.event(kind, id, detail, location)
        serial = serial + 1
        local zone = G.Zone()
        local data = zones[zone]
        if data and (kind=="scene" or kind=="sight" or kind=="unseen" or kind=="approach" or kind=="area") then
            location = location or data.sources[id]
        end
        if kind=="scene" then started,source,stalled=tick,location or origin(),false end
        if kind=="wait" then stalled=false end
        if kind=="stall" then stalled=true end
        local ending = kind=="finish" or kind=="error" or kind=="cancel"
        if ending then sample(tick,id) end
        local row = {seq=serial, tick=tick, kind=kind, id=id, detail=detail, zone=zone, source=location or source}
        if ending then source,stalled=nil,false end
        history[(serial-1)%128 + 1] = row
        if breakpoint and breakpoint.kind == kind and (not breakpoint.id or breakpoint.id == id) then
            stopFrame = frame()
            hit, breakpoint = row, nil
            pause()
        end
    end
    function D.stopped() return stopFrame ~= nil and stopFrame == frame() end
    function D.tick()
        tick = tick + 1
        sample(tick,S.active())
    end

    function D.register(zone, map)
        local data = {map=map, trainers={}, areas={}, sources={}, handlers={}}
        zones[zone] = data
        map.trackEvent = D.event
        map.trackSource = origin
        function map.trackHandler(kind, index)
            data.handlers[#data.handlers+1]={kind=kind,index=index,source=origin()}
        end
        function map.trackArea(area)
            data.sources[area.name] = origin()
            data.areas[#data.areas+1] = {name=area.name,x=area.x,z=area.z,width=area.width,
                height=area.height,when=area.when,source=data.sources[area.name]}
        end
        function map.trackTrainer(id, x, z, dir, sight, retired, stationary, npc, lane)
            data.sources[id] = origin()
            data.trainers[#data.trainers+1] = {id=id, x=x, z=z, dir=dir, sight=sight,
                source=data.sources[id], retired=retired, stationary=stationary, npc=npc, lane=lane}
        end
    end
    local function current()
        return zones[G.Zone()] or {map={}, trainers={}, areas={}}
    end
    local function scene()
        local s = S.current()
        return {zone=G.Zone(), tick=tick, ready=G.FieldReady(), storageBlocked=S.blocked(),
            active=s ~= nil, name=s and s.name, duration=s and tick-started,
            waiting=s and s.label, waitTicks=s and s.label and s.elapsed,
            source=source, stalled=not not (stalled and s and s.label), interactive=s and s.interactive, breakpoint=breakpoint, hit=hit}
    end
    local function triggers()
        local data, rows = current(), {}
        local map = data.map
        for key, tile in pairs(map.tiles or {}) do
            rows[#rows+1] = {kind="tile", source=tile.source, x=key//32768, z=key%32768, guarded=tile.when ~= nil}
        end
        for id, npc in pairs(map.actors or {}) do
            if npc.talk then rows[#rows+1] = {kind="talk", source=npc.source, object=id, guarded=npc.when ~= nil} end
        end
        for _, area in ipairs(data.areas) do
            rows[#rows+1] = {kind="area", source=area.source, id=area.name, x=area.x, z=area.z,
                width=area.width, height=area.height, guarded=area.when ~= nil}
        end
        return {zone=G.Zone(), entries=#(map.entries or {}), steps=#(map.steps or {}),
            idle=#(map.idle or {}), triggers=rows, handlers=data.handlers or {}}
    end

    local function trainer(spec, p, inspect)
        local patrol = Mod.Loaded["mods.actors.patrol"]
        local actor, pos
        if p then
            if spec.npc then pos = spec.npc:position()
            elseif patrol then
                actor = patrol.GetNPC(spec.id)
                if actor then pos = actor:Inspect() end
            end
        end
        local row = {id=spec.id, source=spec.source, x=pos and pos.x or spec.x, z=pos and pos.z or spec.z,
            dir=spec.dir or (pos and pos.dir), facing=pos and pos.dir, range=spec.sight,
            won=not not Mod.Session[spec.id], present=pos ~= nil, lane=spec.lane}
        if p and row.x and row.z then row.dx, row.dz = row.x-p.x, row.z-p.z end
        if not inspect then return row end
        local v = vectors[row.dir]
        if row.won then row.reason = "defeated"
        elseif not p then row.reason = "field unavailable"
        elseif not pos then row.reason = "absent"
        elseif spec.retired and spec.retired() then row.reason = "inactive"
        elseif spec.sight == 0 then row.reason = "manual only"
        elseif spec.lane and (spec.dir <= 1 and p.x or p.z) ~= spec.lane then row.reason = "outside lane"
        elseif v then
            local dx, dz = p.x-row.x, p.z-row.z
            local distance = dx*v[1] + dz*v[2]
            row.distance = distance
            if dx ~= distance*v[1] or dz ~= distance*v[2] or distance < 1 then
                row.reason = "outside lane"
            elseif distance > spec.sight then row.reason = "out of range"
            elseif spec.stationary then row.reason = "visible"
            else
                local seen, why
                if spec.npc then seen, why = spec.npc:sightDistance(spec.sight, spec.dir)
                else seen, why = actor:SightDistance(spec.sight, spec.dir) end
                row.reason = seen and "visible" or why or "unseen"
            end
        else row.reason = "unknown direction" end
        row.code = row.reason:lower():gsub("[^%w]+","_")
        row.scene = S.active()
        return row
    end

    local function grid(radius)
        local p = assert(position(), "wait for field control")
        local cells, size = {}, 2*radius+1
        local function at(x,z)
            if math.abs(x-p.x) <= radius and math.abs(z-p.z) <= radius then
                return cells[(z-p.z+radius)*size + x-p.x+radius+1]
            end
        end
        for dz = -radius,radius do
            for dx = -radius,radius do
                local x,z = p.x+dx,p.z+dz
                local dir = math.abs(dx)>math.abs(dz) and (dx<0 and 2 or 3) or (dz<0 and 0 or 1)
                local cell = {x=x,z=z}
                if x>=0 and z>=0 and x<=32767 and z<=32767 then cell.mask=G.TileCollision(x,z,dir) end
                cells[#cells+1] = cell
            end
        end
        local data = current()
        for key in pairs(data.map.tiles or {}) do
            local cell = at(key//32768,key%32768)
            if cell then cell.trigger="tile" end
        end
        for _, a in ipairs(data.areas) do
            for z=math.max(p.z-radius,a.z), math.min(p.z+radius,a.z+(a.height or 1)-1) do
                for x=math.max(p.x-radius,a.x), math.min(p.x+radius,a.x+(a.width or 1)-1) do
                    at(x,z).trigger=a.name
                end
            end
        end
        for _, spec in ipairs(data.trainers) do
            local row = trainer(spec,p,false)
            if row.present then
                local cell = at(row.x,row.z)
                if cell then cell.trainer=row.id end
                local v = vectors[row.dir]
                if v and not row.won then
                    for n=1,row.range do
                        local tile = at(row.x+n*v[1],row.z+n*v[2])
                        if tile then
                            if not spec.stationary and tile.mask and tile.mask ~= 0 and
                                (tile.x ~= p.x or tile.z ~= p.z) then break end
                            tile.sight=row.id
                        end
                    end
                end
            end
        end
        return {zone=G.Zone(), x=p.x, z=p.z, size=size, cells=cells}
    end

    local function events(after)
        local list = {}
        for n=math.max(1,serial-127,after+1),serial do list[#list+1]=history[(n-1)%128+1] end
        return list
    end

    local function snapshot()
        local result, p, nearby = scene(), position(), {}
        result.cursor, result.recent = serial, events(serial-5)
        result.steps = #(current().map.steps or {})
        if p then
            result.position = {x=p.x,y=p.y,z=p.z,dir=G.GetPlayerFacing()}
            for _,spec in ipairs(current().trainers) do
                local t = trainer(spec,p,false)
                local distance = t.dx and math.abs(t.dx)+math.abs(t.dz)
                if distance and distance<=12 then
                    nearby[#nearby+1] = {id=t.id,dx=t.dx,dz=t.dz,range=t.range,
                        present=t.present,won=t.won,distance=distance}
                end
            end
            table.sort(nearby,function(a,b)
                if a.distance==b.distance then return a.id<b.id end
                return a.distance<b.distance
            end)
            while #nearby>5 do table.remove(nearby) end
        end
        result.nearby = nearby
        return result
    end

    local function why(key)
        local last
        for n=serial, math.max(1,serial-127), -1 do
            local row = history[(n-1)%128+1]
            if row.id==key and row.zone==G.Zone() then last=row break end
        end
        for _, spec in ipairs(current().trainers) do
            if spec.id==key then
                local row = trainer(spec,position(),true)
                row.kind, row.last = "trainer", last
                return row
            end
        end
        local kit = Mod.Loaded["mods.progression-kit.progression"]
        if kit then
            for _,row in ipairs(kit.inspect()) do
                if row.id==key then
                    local missing = {}
                    for _,check in ipairs(row.conditions) do
                        if not check.met then missing[#missing+1]=check.label end
                    end
                    return {kind="progress",id=key,source=row.source,ready=row.ready,missing=missing,
                        code=row.ready and "ready" or "requirements_unmet"}
                end
            end
        end
        local x,z = key:match("^(%d+),(%d+)$")
        local map = current().map
        local tile = x and (map.tiles or {})[tonumber(x)*32768+tonumber(z)]
        local npc = (map.actors or {})[tonumber(key)]
        local location = tile and tile.source or npc and npc.source
        for _, area in ipairs(current().areas) do if area.name==key then location=area.source end end
        if last then return {id=key,kind=last.kind,last=last,source=last.source or location,
            code=last.detail=="guard" and "guard_rejected" or "observed"} end
        return {id=key,source=location,code="no_evidence"}
    end

    function D.command(args, stop, clock)
        local action, key = args[1] or "snapshot", args[2]
        if action=="diff" or action=="trace" then return changes(args,tick,S.active()) end
        if action=="help" and not key then
            return {kinds=kinds,commands={"diff [mark]","trace on [KEY] | off | [CURSOR]","snapshot","why ID","since CURSOR","until TICKS KIND [ID]",
                "break KIND [ID]","clear","scene","history [COUNT]","triggers","trainer [ID]",
                "progress [ID]","flag KEY","map [RADIUS]"}}
        end
        if action=="snapshot" and not key then return snapshot() end
        if action=="why" and key and #args==2 then return why(key) end
        if action=="since" and #args==2 then
            local cursor = math.tointeger(key)
            assert(cursor and cursor>=0, "since CURSOR (non-negative integer)")
            local reset = cursor>serial
            if reset then cursor=0 end
            return {cursor=serial,reset=reset,truncated=serial-cursor>128,events=events(cursor)}
        end
        if action=="break" then
            assert((#args==2 or #args==3) and kinds[key], "break KIND [ID]")
            assert(stop and clock, "developer bridge required")
            pause, frame, hit = stop, clock, nil
            breakpoint = {kind=key,id=args[3]}
            return breakpoint
        end
        assert(#args<=2, "too many arguments")
        if action=="clear" and not key then breakpoint, hit, stopFrame = nil,nil,nil return true end
        if action=="scene" and not key then return scene() end
        if action=="history" then
            local count = math.tointeger(key or 32)
            assert(count and count>=1 and count<=128, "history [1..128]")
            return events(serial-count)
        end
        if action=="triggers" and not key then return triggers() end
        if action=="trainer" then
            local rows, p = {}, position()
            for _, spec in ipairs(current().trainers) do
                if not key or key==spec.id then rows[#rows+1] = trainer(spec,p,true) end
            end
            if key then return assert(rows[1], "unknown trainer in this zone") end
            return rows
        end
        if action=="progress" then
            local kit = assert(Mod.Loaded["mods.progression-kit.progression"], "no progression registry")
            local rows = kit.inspect()
            if not key then return rows end
            for _,row in ipairs(rows) do if row.id==key then return row end end
            error("unknown progression gate")
        end
        if action=="flag" then
            assert(key and key:match("^[%w][%w_.-]*$"), "flag KEY")
            local value = Mod.Session[key]
            return {key=key, set=value~=nil, value=value}
        end
        if action=="map" then
            local radius = math.tointeger(key or 5)
            assert(radius and radius>=1 and radius<=6,"map [1..6]")
            return grid(radius)
        end
        error("invalid arguments, see debug help")
    end
    return D
end
return build --[[@as CreateInspector]]
