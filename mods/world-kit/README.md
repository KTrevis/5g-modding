# World Kit

Declare `world-kit` as a campaign dependency and import
`local World = require("mods.world-kit.world")`. It needs no other library.
The campaign supplies maps, actors, save fields and dialogue.

## Request a warp

```lua
local travel = World.warp {
    zone=12, x=7, z=8, dir=0,
    accepted=function() state.rescued = true end,
}
if not travel() then Q.say("The path is blocked.") end
```

Build the travel function once. Call it in a scene. The result is the native
acceptance flag and optional refusal reason. `accepted` runs synchronously
only after acceptance. Use a connection callback for work that requires
arrival. The optional `y` is a signed height. Omit it to use the map's
default. Calling `travel(dir)` overrides the facing for one trip.

By default the request runs once. For a busy field supply a retry policy,
such as `retry=require("mods.cutscene-kit.cutscene").retry(30)` when the
campaign declares Cutscene Kit. The policy receives the native warp and its
arguments. Stop on a permanent `"destination"` error. The [Safari
gate](../kanto/zones/fuchsia/safari.lua) preserves the paid ticket while the exit is busy.

## Native connections and map groups

`World.connection(Q, from, to, arrive)` binds an entry callback to the
destination. It runs only when the previous map matches the source. This
lets the [ship](../kanto/zones/ship/ship.lua) respond to a disembarkation without
triggering when the player enters the same dock from town. Existing map
connections remain in the native map data.

`World.group(zones, outside)` returns a membership predicate. The optional
callback runs on every route change to a map outside the group, including
a reload with no known origin. Use it to clear temporary progress while
keeping [tunnel lighting](../kanto/zones/routes/tunnel.lua) across floors.

## Doors and passages

`World.door(spec, place, find)` places an opening of one to sixteen actors
with IDs `prefix-1` through `prefix-width`. They share the boolean
`spec.state[spec.key]`. The prefix defaults to the key. Set `vertical=true`
to extend along Z. The campaign supplies `zone`, `x`, `z`, `sprite`, optional
`dir`, and an `allow()` callback. When it returns true the kit unlocks the
door, reacquires and removes each marker, then calls `opened()` if supplied.
See [Silph Co.](../kanto/zones/saffron/silph.lua) for the Card Key policy.

`World.passage(gate, dx, dz, before)` returns a function for an adjacent
interaction. Pass the player's position to it. The cardinal offset points
to the permitted side. From there the passage crosses to the opposite tile
and preserves facing. The first result indicates whether the prompt was
handled. The remaining results are the native warp result and reason.

[Puzzle Kit](../puzzle-kit/README.md) handles area triggers and switches.
Its teleporter uses the same World Kit destinations. See
[Victory Road](../kanto/zones/league/victory.lua) for both forms of travel.

Run `lua mods/world-kit/tests/world.lua` from the repository root.

## Field barriers

Use `World.block(x, z, closed, retry)` for a single write. The retry policy
is optional. For a live gate, build a refresh callback once and register it
with the actor placement service.

```lua
local refresh = World.line(63, 46, 2, true, function() return not allowed() end)
actors.onEnter(zone, refresh)
```

A vertical line advances along Z. A horizontal line advances along X.
For irregular layouts use `World.barrier({{1,2}, {4,5}}, closed)`.
Each pass reads the condition once. A failed write returns false so the
placement service can retry. Earlier tiles remain applied. The caller owns
the active zone and the rule that opens the gate.
