---@meta

---@alias EidosDirection 0|1|2|3 Up (-Z), down (+Z), left (-X), right (+X).

---Register once per zone at mod load. Runs once the map is loaded on each
---visit, before the entrance fade and door animation, and after save loads
---and hot reloads in the same zone. FieldReady may still be false: spawned
---actors, barriers and props work, but routes start when the event ends.
---Return false to retry on the next ready tick. Undo partial setup first.
---@param zone integer Zone ID (0..65535).
---@param callback fun(zone:integer):boolean? Receives the current zone ID.
function Mod.Game.OnZoneEnter(zone, callback) end

---Low-level, mod-scoped actor operation. Coordinates are in tiles.
---@param operation 'spawn'|'native'|'next'|'read'|'step'|'face'|'teleport'|'stop'|'despawn'|'despawnNative'|'scene'|'openDoor'|'sight'|'alert'|'guest'
---@param key integer Sprite, object ID, actor cursor or mod-owned token.
---@param direction? integer Direction 0..3, or sight range 1..255.
---@param flags? integer Spawn next-zone ID plus one (0x20000 stays in view, 0x40000 roams), guest zone, run flag or sight direction 0..4.
---@param x? integer
---@param z? integer
---@return integer status, integer token, integer object, integer facing, integer x, integer y, integer z
function Mod.Game.Actor(operation, key, direction, flags, x, z) end
