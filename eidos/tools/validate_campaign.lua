-- Run in a fresh Lua 5.4 interpreter, from the repository root.
-- The adapter registers a trusted campaign against offline field primitives.
if ... ~= "eidos.tools.validate_campaign" then
    local root = ... or "mods/kanto"
    return dofile(root .. "/tests/campaign.lua")
end

local function integer(value, low, high, label)
    assert(math.type(value) == "integer" and value >= low and value <= high,
        label .. ": expected " .. low .. ".." .. high .. ", got " .. tostring(value))
end

local function team(party, double, id, limits)
    assert(type(party) == "table", id .. ": missing party")
    integer(#party, double and 2 or 1, 6, id .. " team size")
    for slot in pairs(party) do integer(slot, 1, #party, id .. " team slot") end
    for i = 1, #party do
        local mon, label = party[i], id .. " member " .. i
        assert(type(mon) == "table", label .. ": missing member")
        integer(mon[1], 1, limits.species, label .. " species")
        integer(mon[2], 1, 100, label .. " level")
        integer(mon[3], 1, limits.ability, label .. " ability")
        for key in pairs(mon) do
            if key == "item" then integer(mon.item, 1, limits.item or 65535, label .. " item")
            else integer(key, 1, 7, label .. " field") end
        end
        for j = 4, 7 do
            if j == 4 or mon[j] ~= nil then
                integer(mon[j], j == 4 and 1 or 0, limits.move, label .. " move " .. (j-3))
            end
        end
    end
end

local function unique(set, id, kind)
    assert(type(id) == "string" and id ~= "", "missing " .. kind .. " id")
    assert(not set[id], "duplicate " .. kind .. " id " .. id)
    set[id] = true
end

return function(fields, geography, limits)
    limits = limits or {species=649, ability=164, move=559}
    local actors, trainers, zones, towns = {}, {}, {}, {}
    local report = {actors=0, trainers=0, teams=0, quests=0, fields=0}
    local used = {}
    function report.field(key, kind, source)
        local location = (source or "campaign") .. ": save field " .. tostring(key)
        assert(fields[key], location .. " is undeclared")
        assert(not kind or fields[key] == kind, location .. " must be " .. tostring(kind))
        if not used[key] then report.fields = report.fields+1 end
        used[key] = true
    end
    function report.zone(zone, source)
        assert(zones[zone], (source or "map") .. ": unknown zone " .. tostring(zone))
    end
    for _, zone in ipairs(geography.zones) do
        integer(zone, 0, 65534, "zone id")
        assert(not zones[zone], "duplicate zone " .. zone)
        zones[zone] = true
    end
    report.zone(geography.startZone, "starting map")
    for _, zone in ipairs(geography.outdoor or {}) do report.zone(zone, "outdoor map") end
    for _, town in ipairs(geography.towns or {}) do
        report.zone(town.zone, "town")
        assert(not towns[town.zone], "duplicate town " .. town.zone)
        towns[town.zone] = true
    end
    function report.actor(spec)
        unique(actors, spec.id, "actor")
        report.zone(spec.zone, spec.id)
        report.actors = report.actors+1
    end
    function report.trainer(spec)
        unique(trainers, spec.id, "trainer")
        report.zone(spec.zone, spec.id)
        report.field(spec.id, "boolean", spec.id)
        if spec.leader then report.field(spec.leader, "boolean", spec.id) end
        if spec.reward then report.field(spec.rewardFlag, "boolean", spec.id) end
        integer(spec.class, 1, 104, spec.id .. " class")
        team(spec.party, spec.double, spec.id, limits)
        if spec.rematchParty then team(spec.rematchParty, spec.double, spec.id .. " rematch", limits) end
        report.teams = report.teams + (spec.rematchParty and 2 or 1)
        report.trainers = report.trainers+1
    end

    -- Check static reads as well as writes, even in an unplayed dialogue.
    -- Ignore strings and comments. Dynamic keys need a registration hook.
    function report.source(path, source)
        if not source:find("Q.data", 1, true) then return end
        local aliases = {["Q%.data"]=true}
        local code = source:gsub("%-%-%[(=*)%[.-%]%1%]", " "):gsub("%[(=*)%[.-%]%1%]", " ")
        for raw in (code .. "\n"):gmatch("([^\n]*)\n") do
            local line = raw:gsub("\\.", " "):gsub('"[^"]*"', '""'):gsub("'[^']*'", "''"):gsub("%-%-.*", "")
            local names, values = line:match("^%s*local%s+([%w_,%s]+)%s*=%s*(.*)")
            if names and values:find("Q.data", 1, true) then
                local nextName = names:gmatch("[%w_]+")
                for value in values:gmatch("[^,]+") do
                    local name = nextName()
                    if name and value:match("^%s*Q%.data%s*$") then aliases[name] = true end
                end
            end
            for alias in pairs(aliases) do
                for field in line:gmatch("%f[%w_]" .. alias .. "%s*%.%s*([%w_]+)") do
                    report.field(field, nil, path)
                end
            end
        end
    end
    return report
end
