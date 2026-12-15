---@meta

---@class (exact) EidosPatrolStep
---@field dir 0|1|2|3|4 Up, down, left, right or wait, respectively.
---@field count integer Tiles for a walk or game ticks for a wait (1..65535).

---@class (exact) EidosRoutePlan
---@field mode 'loop'|'sequence'
---@field actions EidosPatrolStep[]

---@class (exact) EidosPatrol
---@field zone integer Zone ID (0..65535).
---@field sprite integer Field object code. Zone aliases 162..177 are unsupported.
---@field x integer Starting tile coordinate (0..32767).
---@field z integer Starting tile coordinate (0..32767).
---@field steps EidosRoutePlan|EidosPatrolStep[] Plain lists are closed loops.

---@class EidosPatrolMoves
Mod.Game.Move = {}

---Walk up (-Z) at the field avatar's walking speed.
---@param tiles integer Number of tiles (1..65535).
---@return EidosPatrolStep
function Mod.Game.Move.up(tiles) end

---Walk down (+Z) at the field avatar's walking speed.
---@param tiles integer Number of tiles (1..65535).
---@return EidosPatrolStep
function Mod.Game.Move.down(tiles) end

---Walk left (-X) at the field avatar's walking speed.
---@param tiles integer Number of tiles (1..65535).
---@return EidosPatrolStep
function Mod.Game.Move.left(tiles) end

---Walk right (+X) at the field avatar's walking speed.
---@param tiles integer Number of tiles (1..65535).
---@return EidosPatrolStep
function Mod.Game.Move.right(tiles) end

---Pause before the next step.
---@param ticks integer Number of game ticks (1..65535).
---@return EidosPatrolStep
function Mod.Game.Move.wait(ticks) end

---Repeat the route. The last step must return to the starting tile.
---@param steps EidosPatrolStep[] Nonempty list.
---@return EidosRoutePlan
function Mod.Game.Move.loop(steps) end

---Play once per spawn. Hold the final tile until reload or zone exit.
---@param steps EidosPatrolStep[] Nonempty list.
---@return EidosRoutePlan
function Mod.Game.Move.sequence(steps) end

---Build a route for one temporary avatar per mod.
---The route ignores obstacles and other actors.
---Pass the result to Mod.OnFrame or call it once per frame from your handler.
---@param spec EidosPatrol
---@return fun(tick: integer) update
function Mod.Game.Patrol(spec) end
