# Actors

Declare `actors` to use [Patrol](patrol.lua). The optional [placement](placement.lua) and [movement](movement.lua) helpers also use `scenario-kit`. Each campaign keeps its own actor pool. [Register Patrol](../../eidos/docs/lua-quests.md#register-scenario-services) before loading scenario helpers.

## Dialogue

Use `placement.place` or `placement.onTalk` for direct conversations. Pass the
same speaker helper to `Q.register(speak)` to cover quest interactions.

For a step, a counter or a change of speaker, name the character who addresses
the player. Pass a spawned actor ID, an actor handle or a native quest NPC.
The helper returns the callback's results and restores the pose unless a
movement, a scripted turn or a despawn changed it.

```lua
local speak = require("mods.actors.speaker")
speak("guide", Q.say, "Follow me!")
local answer = speak(map:npc(0), Q.ask, "Ready?")
```

Leave scenery and exchanges between characters under the scene's control.

## Escorts

Start an escort in a running scene. The leader uses relative steps. The player follows an explicit list of absolute field coordinates, which can run beside the leader or around a fence. The campaign owns the path, dialogue and destination.

```lua
local M = require("mods.actors.patrol").Move
local Movement = require("mods.actors.movement")
local ok, why = Movement.escort {
    actor = guide, steps = {M.up(6), M.right(1)}, headStart = 24,
    waypoints = {{7,10}, {7,5}}, timeout = 240,
}
```

Omit `steps` to join a route that is already running. A guide crossing a map boundary must have a valid lease on the new map. Kanto [resumes Oak's existing route](../kanto/zones/pallet/intro.lua) after entering the village. Set `optional = true` only when the player may continue without the guide.

## Simultaneous movement

```lua
local ok, why, index = Movement.parallel({
    {actor = guard, steps = {M.left(2)}},
    {actor = visitor, steps = {M.right(3)}, optional = true},
}, function()
    return Q.player:walkTo(12, 8)
end, 180)
```

Every NPC starts in the same game tick. The optional foreground action then runs in the current scene. Returning false aborts the group. After the action, all remaining routes share one timeout in ticks, 240 by default. A required failure returns false, a reason and the route index. Index zero denotes the foreground action. Optional failures do not abort the others.

Cancellation and failure pause unfinished routes. The caller retains all actor leases. Do not assign new routes to participants until the group returns. Use `actor:Resume()`, `actor:Play(...)` or `actor:Despawn()` to recover as appropriate.

See [the Silph guards](../kanto/zones/saffron/silph_office.lua), [public types](api.luals) and [movement tests](tests/movement.lua).
