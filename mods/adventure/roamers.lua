-- One route graph per campaign. Save keys are stable across save switches
-- and are independent of the order in which the map displays the icons.
local roamers = {}

function roamers.fields(prefix, count)
    local fields = {[prefix.."Previous"]="number", [prefix.."Older"]="number"}
    for i=1,count do
        local key = i==1 and prefix or prefix..i
        fields[key.."Route"], fields[key.."Done"], fields[key.."Identity"] = "number", "boolean", "string"
    end
    return fields
end

function roamers.register(config)
    local Q, G = require("mods.scenario-kit.quest"), Mod.Game
    local searches = require("mods.adventure.searches")
    local s, zones, links = Q.data, config.zones, config.links
    local prefix = config.prefix
    local older, previous = prefix.."Older", prefix.."Previous"
    local routes, slots = {}, {}
    local encounter = config.encounter or 4
    local jump = config.jump or 16
    assert(#zones >= 2 and #zones == #links and encounter >= 1 and jump >= 1)
    for i, zone in ipairs(zones) do
        assert(not routes[zone], "duplicate roaming zone")
        routes[zone] = i
        for _,n in ipairs(links[i]) do assert(zones[n] and n~=i, "invalid roaming link") end
    end
    for zone, route in pairs(config.aliases or {}) do
        assert(not routes[zone] and zones[route], "invalid roaming alias")
        routes[zone] = route
    end
    for i, mon in ipairs(config.pokemon) do
        local key = mon.prefix or (i==1 and prefix or prefix..i)
        slots[i] = {route=key.."Route", done=key.."Done", identity=key.."Identity", mon=mon}
    end
    local function species(slot)
        local id = slot.mon.species
        if type(id)=="function" then return id(s) end
        return id
    end
    local function active(slot)
        return not s[slot.done] and (not config.enabled or config.enabled(s, species(slot)))
    end
    local function relocate(slot)
        local current = routes[s[slot.route]]
        local pick = math.random(current and #zones-1 or #zones)
        if current and pick >= current then pick = pick+1 end
        s[slot.route] = zones[pick]
    end
    local function move(slot)
        local route = routes[s[slot.route]]
        if not route or math.random(jump)==1 then return relocate(slot) end
        local options = {}
        for _,n in ipairs(links[route]) do
            if n ~= s[older] then options[#options+1] = n end
        end
        if #options==0 then return relocate(slot) end
        s[slot.route] = zones[options[math.random(#options)]]
    end
    local function refresh()
        local pins = {}
        for _,slot in ipairs(slots) do
            if active(slot) then
                if not routes[s[slot.route]] then relocate(slot) end
                if config.visible==nil or config.visible(s, species(slot)) then
                    pins[#pins+1] = {zone=s[slot.route], species=species(slot)}
                end
            end
        end
        assert(Mod.Field.setMapRoamers(pins), "invalid roaming map markers")
    end

    local rolled
    Q.onReady(function()
        -- Earlier saves also retired a slot after a knockout. Bring it back
        -- when the caught bit confirms it was never obtained.
        for _,slot in ipairs(slots) do
            if s[slot.done] and G.DexCaught(species(slot))==0 then s[slot.done] = nil end
        end
        refresh()
    end)
    Q.onReset(function()
        rolled = nil
        Mod.Field.setMapRoamers({})
    end)
    for _,zone in ipairs(config.outdoor or zones) do
        Q.map(zone):onEnter(function(from, reason)
            rolled = nil
            local seam = routes[zone] and routes[zone]==routes[from]
            if reason~="load" and from~=zone and not seam then
                local moved = false
                for _,slot in ipairs(slots) do
                    if active(slot) then
                        if not moved then s[older],s[previous] = s[previous],routes[from] end
                        move(slot)
                        moved = true
                    end
                end
            end
            refresh()
        end)
    end
    Mod.On("encounter.wild",function(e)
        rolled=nil
        if not routes[e.zone] or e.double_~=0 or e.species==0 or searches.active() then return end
        if config.accept then
            if not config.accept(e) then return end
        elseif e.method~=G.ENCOUNTER_GRASS and e.method~=G.ENCOUNTER_SURF then return end
        local candidates = {}
        for _,slot in ipairs(slots) do
            if active(slot) and routes[e.zone]==routes[s[slot.route]] then
                candidates[#candidates+1] = slot
            end
        end
        if #candidates==0 or math.random(encounter)~=1 then return end
        rolled = candidates[math.random(#candidates)]
        e.species, e.level = species(rolled), rolled.mon.level
    end)
    local format = "<I4I4BI2I4"
    Mod.OnRoamer(function(e)
        -- The field can reload during battle. At settlement the engine has
        -- checked the roaming flag, so recover the slot from the species.
        if e.finished==1 then
            for _,slot in ipairs(slots) do
                if s[slot.identity] and species(slot)==e.species and active(slot) then rolled=slot break end
            end
        end
        if not rolled or species(rolled)~=e.species then return end
        local key = rolled.identity
        if e.finished==0 then
            e.roaming=1
            if s[key] then
                e.personality,e.ivs,e.nature,e.hp,e.status=string.unpack(format,s[key])
                return
            end
        end
        s[key]=string.pack(format,e.personality,e.ivs,e.nature,e.hp,e.status)
    end)
    Mod.On("battle.end",function(e)
        local slot=rolled
        rolled=nil
        if not slot or e.wild~=1 then return end
        local identity=s[slot.identity]
        if e.outcome==G.OUTCOME_CAUGHT then
            s[slot.done],s[slot.route],s[slot.identity]=true,nil,nil
        else
            -- A knocked out Pokemon returns elsewhere, healed, as a new individual.
            if e.outcome==G.OUTCOME_WIN or (identity and string.unpack("<I2",identity,10)==0) then
                s[slot.identity]=nil
            end
            relocate(slot)
        end
        refresh()
    end)
    return refresh
end

return roamers --[[@as AdventureRoamers]]
