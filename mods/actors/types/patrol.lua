---@meta

---@class (exact) EidosPatrolStep
---@field dir 0|1|2|3|4 Up, down, left, right or wait, respectively.
---@field run? boolean Use the faster walk animation. Ignored for waits.
---@field count integer Tiles for a walk or game ticks for a wait (1..65535).

---@class (exact) EidosPlayOptions
---@field onBlocked? 'wait'|'stop' Retry the same tile every 15 active game ticks (loop default) or end the route with "blocked" (sequence default).

---@class (exact) EidosRoutePlan
---@field mode 'loop'|'sequence'
---@field actions EidosPatrolStep[]

---@class EidosPatrolMoves
local Move = {}

---Walk up (-Z) at the field avatar's walking speed.
---@param tiles integer Number of tiles (1..65535).
---@return EidosPatrolStep
function Move.up(tiles) end

---Walk down (+Z) at the field avatar's walking speed.
---@param tiles integer Number of tiles (1..65535).
---@return EidosPatrolStep
function Move.down(tiles) end

---Walk left (-X) at the field avatar's walking speed.
---@param tiles integer Number of tiles (1..65535).
---@return EidosPatrolStep
function Move.left(tiles) end

---Walk right (+X) at the field avatar's walking speed.
---@param tiles integer Number of tiles (1..65535).
---@return EidosPatrolStep
function Move.right(tiles) end

---Pause before the next step.
---@param ticks integer Number of game ticks (1..65535).
---@return EidosPatrolStep
function Move.wait(ticks) end

---Repeat the route. The last step must return to the starting tile.
---@param steps EidosPatrolStep[] Nonempty list.
---@return EidosRoutePlan
function Move.loop(steps) end

---Play once per spawn. Hold the final tile until reload or zone exit.
---@param steps EidosPatrolStep[] Nonempty list.
---@return EidosRoutePlan
function Move.sequence(steps) end

---@alias EidosNPCError 'blocked'|'busy'|'stale'|'full'|'moving'|'duplicate'|'zone'|'idle'|'native'|'invalid'
---@alias EidosNPCEvent 'movement.done'|'sequence.done'
---@alias EidosNPCHandler fun(actor:EidosNPC, result:'done'|'blocked', step:integer)

---@class (exact) EidosNPCSpec
---@field id string Unique within the mod, 1..64 bytes.
---@field zone integer Current zone ID (0..65535).
---@field decoration? boolean Non-solid scenery. Pose hides the ground shadow.
---@field nextZone? integer Keep this NPC across one walking boundary to this adjacent zone (0..65535). Warps always release it.
---@field sprite integer Field object code. Zone aliases 162..177 are unsupported.
---@field x integer Absolute tile X (0..32767).
---@field z integer Absolute tile Z (0..32767).
---@field dir? EidosDirection Defaults to down.

---@class EidosNPCInfo
---@field kind 'avatar'|'native'|'decoration'
---@field object integer Field object ID, local to the zone.
---@field zone integer Zone ID.
---@field id? string Mod-local name for controlled actors.
---@field x integer Current grid X in tiles.
---@field y integer Current grid height in tiles.
---@field z integer Current grid Z in tiles.
---@field dir EidosDirection Display direction.
---@field state? 'playing'|'paused'|'idle'|'done'|'blocked' Controlled actors only.
---@field step? integer One-based active action.
---@field completed? integer Finished tiles or wait ticks in the active action.
---@field moving? boolean A tile command is in flight.

---@class EidosNPC
local NPC = {}

---Check the live field record. Stop, zone changes outside nextZone and successful reloads invalidate references.
---@return boolean
function NPC:IsValid() end

---Read a detached snapshot of this actor.
---@return EidosNPCInfo? info
---@return EidosNPCError? reason
function NPC:Inspect() end

---Schedule a route at a tile boundary. Check sequence.done for the final outcome.
---@param plan EidosRoutePlan|EidosPatrolStep[] Plain lists are closed loops.
---@param options? EidosPlayOptions Waiting preserves progress indefinitely and emits no completion event until the action finishes.
---@return boolean accepted
---@return EidosNPCError? reason
function NPC:Play(plan, options) end

---Run once in the specified direction.
---@param direction EidosDirection
---@param tiles integer 1..65535
---@return boolean accepted
---@return EidosNPCError? reason
function NPC:Run(direction, tiles) end

---Position scenery relative to its anchor in 1/256 tiles.
---@param direction EidosDirection
---@param dx integer
---@param dy integer
---@param dz integer
---@param animate? boolean Play the native movement cycle.
---@return boolean ok
---@return EidosNPCError? reason
function NPC:Pose(direction, dx, dy, dz, animate) end

---Turn at a tile boundary.
---@param direction EidosDirection
---@return boolean ok
---@return EidosNPCError? reason
function NPC:Face(direction) end

---Check native trainer visibility, including obstacles and height.
---@param range integer Maximum distance in tiles (1..255).
---@param direction? EidosDirection Defaults to the actor's facing.
---@return integer? distance
---@return string? reason
function NPC:SightDistance(range, direction) end

---Yield through the alert, approach and player turn. Requires a stationary actor.
---@param range integer Maximum distance in tiles (1..255).
---@param direction? EidosDirection
---@return boolean success
---@return string? reason
function NPC:ApproachPlayer(range, direction) end

---Start the native trainer alert above this actor without moving it.
---@return boolean started
---@return EidosNPCError? reason
function NPC:Alert() end

---Open a native building door immediately north of a stationary, north-facing
---spawned NPC. After opening, walk up one tile to hide the NPC and close
---the door. Despawn after closing to release the door animation.
---The NPC does not warp. Returns blocked if there is no door in front.
---@return boolean ok
---@return EidosNPCError? reason
function NPC:OpenDoor() end

---Stage the actor behind the door to its north. Walk down one tile to emerge.
---@return boolean ok
---@return EidosNPCError? reason
function NPC:ExitDoor() end

---Check the destination and cancel the route on success.
---@param x integer Absolute tile X (0..32767).
---@param z integer Absolute tile Z (0..32767).
---@return boolean ok
---@return EidosNPCError? reason
function NPC:Teleport(x, z) end

---Finish the current tile and suspend route progression.
---@return boolean ok
---@return EidosNPCError? reason
function NPC:Pause() end

---Continue the paused route.
---@return boolean ok
---@return EidosNPCError? reason
function NPC:Resume() end

---Remove an avatar or release a native actor to the game.
---@return boolean ok
---@return EidosNPCError? reason
function NPC:Stop() end

---Remove this actor from the current field at a tile boundary. A native NPC
---returns when the map reloads. Success invalidates this reference.
---@return boolean ok
---@return EidosNPCError? reason
function NPC:Despawn() end

---Replace the listener for an event. Movement fires per action, including waits.
---Sequence fires once on completion or a blocking stop. Cancellation is silent.
---@param event EidosNPCEvent
---@param callback EidosNPCHandler
function NPC:On(event, callback) end

---Encode one avatar at a tile boundary. No automatic storage or route serialization.
---@return string? bytes Pass to Mod.Storage.Store or include in the mod payload.
---@return EidosNPCError? reason
function NPC:Snapshot() end

---@param direction EidosDirection
---@param tiles integer 1..65535
---@return EidosPatrolStep
function Move.run(direction, tiles) end

---@class ActorPatrol
---@field Watch fun(spec:table)
---@field Move EidosPatrolMoves
local Patrol = {}

---@param name string Unique actor identifier.
---@param id integer Native object ID.
---@return EidosNPC? actor
---@return EidosNPCError? reason
function Patrol.control(name, id) end

---Create an avatar from a live callback or console command on a quiet field.
---@param spec EidosNPCSpec
---@return EidosNPC? actor
---@return EidosNPCError? reason
function Patrol.SpawnNPC(spec) end

---Acquire an idle native actor. A game event can interrupt control.
---@param id string Mod-local name, 1..64 bytes.
---@param object integer Object ID from ListNPCs. Player and rail objects excluded.
---@return EidosNPC? actor
---@return EidosNPCError? reason
function Patrol.ControlNPC(id, object) end

---Remove an idle native NPC from the current map, even while movement is paused.
---Call after FieldReady(). A new visit recreates the NPC. Moving or controlled
---actors return busy. Missing objects, the player and rail objects return stale.
---@param object integer Zone-local object ID (0..32767).
---@return boolean ok
---@return EidosNPCError? reason
function Patrol.DespawnNPC(object) end

---Look up a live actor controlled by this mod.
---@param id string
---@return EidosNPC? actor
function Patrol.GetNPC(id) end

---Inspect current native grid actors and this mod's avatars without taking control.
---@return EidosNPCInfo[]
function Patrol.ListNPCs() end

---Respawn an idle avatar from Snapshot in its original zone.
---@param bytes string
---@return EidosNPC? actor
---@return EidosNPCError? reason
function Patrol.RestoreNPC(bytes) end
