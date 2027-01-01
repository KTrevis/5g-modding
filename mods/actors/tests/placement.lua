-- Talk bindings release the actors of the previous zone and return on entry.
local enter, npcs, spawned = {}, {}, {}
Mod = {Game={OnZoneEnter=function(zone, fn) enter[zone] = fn end}}
package.loaded["mods.scenario-kit.quest"] = {map=function(zone) return {npc=function(_, id)
    local key = zone .. ":" .. id
    npcs[key] = npcs[key] or {onTalk=function(self, talk, when) self.talk, self.when = talk, when end}
    return npcs[key]
end} end}
package.loaded["mods.actors.patrol"] = {
    GetNPC=function(id) return spawned[id] end,
    SpawnNPC=function(spec)
        local actor = {}
        function actor:Inspect() return {object=7, x=spec.x, z=spec.z, dir=1} end
        function actor:IsValid() return spawned[spec.id] == self end
        spawned[spec.id] = actor
        return actor
    end,
}
local patrol = package.loaded["mods.actors.patrol"]
local spawn = patrol.SpawnNPC
local actors = require("mods.actors.placement")
local talk = function() end
actors.place {id="pier", zone=650, sprite=11, x=4, z=5, talk=talk}
for _, reason in ipairs({"full", "stale", "zone", "busy", "blocked"}) do
    patrol.SpawnNPC = function() return nil, reason end
    assert(enter[650]() == false and not spawned.pier)
end
patrol.SpawnNPC = function() return nil, "invalid" end
assert(not pcall(enter[650]))
patrol.SpawnNPC = spawn
assert(enter[650]() and npcs["650:7"].talk)
spawned = {}
for zone = 1, 2 do actors.place {id="npc" .. zone, zone=zone, sprite=11, x=4, z=5, talk=talk} end
assert(enter[1]() and npcs["1:7"].talk)
assert(enter[1]() and npcs["1:7"].talk)
spawned = {}
assert(enter[2]() and npcs["2:7"].talk and not npcs["1:7"].talk and not npcs["1:7"].when)
-- Another script can take over a slot. Keep its binding.
local other = function() end
npcs["2:7"].talk = other
spawned = {}
assert(enter[1]() and npcs["1:7"].talk and npcs["1:7"].when() and npcs["2:7"].talk == other)
print("Actor placement: talk bindings released between zones OK")
