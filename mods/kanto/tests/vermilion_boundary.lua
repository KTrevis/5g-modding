-- Returning north from the shared port can leave city actors visible while
-- their object slots are still being handed back to the city.
local function cross(x, failure)
    -- The player reaches z=287 before the engine switches from port to city.
    local zone = 650
    local guests, slots, bindings = {}, {}, {}
    local pending = true
    local game, update, field = assert(loadfile("eidos/sdk/lua/objects.lua"))({
        Zone=function() return zone end,
        PlayerPos=function() return x, 0, 287 end,
        WatchZones=function() end,
        Actor=function(op, key, dir, flags, ax, az)
            if op == 2 then return 3 end -- No native actors.
            if op == 24 then -- Guest
                assert(flags == 545)
                guests[ax] = true
                return 0
            end
            if op == 0 then -- Spawn
                if ax == 139 and pending then return failure end
                assert(not slots[ax], "duplicate spawn")
                slots[ax] = {dir=dir, z=az}
                key = ax
            else
                assert(op == 3) -- Read
            end
            local slot = assert(slots[key])
            return 0, key, key, slot.dir, key, 0, slot.z
        end,
    }, {}, setmetatable)
    Mod = {Game=game, Field=field}
    package.loaded["mods.scenario-kit.quest"] = {map=function(id)
        bindings[id] = bindings[id] or {}
        return {npc=function(_, object)
            local npc = bindings[id][object] or {}
            function npc:onTalk(talk, when) self.talk, self.when = talk, when end
            bindings[id][object] = npc
            return npc
        end}
    end}
    package.loaded["mods.actors.patrol"] = nil
    package.loaded["mods.actors.speaker"] = nil
    package.loaded["mods.actors.placement"] = nil
    local actors = require("mods.actors.placement")
    local function talk() end
    actors.place {zone=650, id="boarding-officer", sprite=12571, x=137, z=298, dir=0, talk=talk}
    actors.place {zone=545, id="verm-sailor", sprite=12571, x=140, z=280, dir=2, talk=talk}
    actors.place {zone=545, id="verm-ferry", sprite=12571, x=139, z=273, dir=1, talk=talk}
    update()
    assert(bindings[650][137].when())
    assert(guests[139] and guests[140])
    zone = 545
    update()
    assert(not bindings[650][137].talk and not bindings[650][137].when)
    assert(bindings[545][140].when() and not bindings[545][139])
    pending = false
    update()
    for _, object in ipairs({139, 140}) do
        assert(bindings[545][object].talk and bindings[545][object].when())
    end
end

for _, x in ipairs({129, 130}) do
    cross(x, 4) -- full
    cross(x, 3) -- stale
end
print("Vermilion port: city actors recover at both crossings OK")
