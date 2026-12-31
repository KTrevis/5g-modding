# Puzzle Kit

Declare `puzzle-kit` in the consuming mod's dependencies. Teleporters also
use [World Kit](../world-kit/README.md). Other puzzles run independently.
Each binding uses the caller's map and scene callbacks. No save keys are
registered by this kit.

## Step triggers and teleporters

This example uses Scenario Kit as the field adapter. Declare `puzzle-kit`,
`world-kit` and `scenario-kit`, then supply a map, a scene name and a tile or rectangular area.

```lua
local Q = require("mods.scenario-kit.quest")
local kit = require("mods.puzzle-kit.puzzle")
local puzzle = kit.bind(Q)
puzzle.teleporter({name="tunnel", zone=12, x=6, z=9, width=2},
    {zone=20, x=4, z=3, dir=0}, function()
        return Q.ask("Go through the tunnel?") == 1
    end)
```

- `puzzle.area(area, action)` runs the action on each matching step while
  the scheduler is free. The first tile is included. Width and height default
  to one. An optional `when(event)` guard runs before the scene starts.
- `puzzle.teleporter(area, destination, before?)` allows a yielding callback.
  Return `false` to cancel. A message without a return value permits the warp.
  Facing defaults to 1. Native map connections remain under engine control.
- An adapter supplies `map(zone)`, `active()` and `run(name, callback)`.
  Use the optional second argument of `kit.bind` to install a zone-entry
  callback that can retry a rejected collision update.

## Gates and switches

A gate binds one collision tile to its inspection prompt. The closed
predicate controls both. The movement callback receives the previous and
next opening fractions, from 0 (closed) to 1 (open).

```lua
local circuit = puzzle.switch(Q.data, "bridgeOpen")
circuit.add(12, 4, 8, true)
circuit.add(12, 6, 8, false)
local animate = require("mods.cutscene-kit.cutscene").animate
Q.map(12):onInteract(5, 6, function()
    kit.slide(circuit.toggle(12), 15, animate)
end)
```

Declare the boolean in the campaign's save schema and include `cutscene-kit`
for this example. The fourth argument to `add` specifies which switch value
opens the gate. Optional movement and inspection callbacks follow.
`nearest(zone, x, z)` selects the closest gate in declaration order on ties.
`toggle(zone)` updates the shared flag and returns the gates on this floor.
Other floors restore their positions on entry. `slide` changes collisions
after the last animation tick. It returns false if any collision update fails.

For a separate latch use `puzzle.gate(zone, x, z, closed, move?, inspect?)`.
See [the mansion](../kanto/zones/cinnabar/mansion.lua) for moving multi-panel doors.

## Pushable objects

`puzzle.push(actor, spec)` requires a field adapter with `player:position()`
and `walk(actor, steps, timeout)`. Give the destination `x, z`, a cardinal
unit delta `dx, dz`, movement `steps`, and optionally `timeout`, `allow()`
and `remove=true`. The player must stand behind the object. The actor must
occupy the expected source tile. A rejected ability check, failed walk,
incorrect landing or failed removal returns false and a reason. Commit the
save key only after success.

`kit.group(state, keys, goal)` reads a shared live save table.
`solved()` checks every key against the goal. `resetIncomplete()` removes only
unfinished group progress. [Seafoam](../kanto/zones/seafoam/seafoam.lua) combines two
independent groups, current regions and floor-to-floor teleporters.
