# Cutscene Kit

Declare `cutscene-kit` in the consuming mod's dependencies. Load
`local cut = require("mods.cutscene-kit.cutscene")` at initialization.
The kit installs no global callbacks and owns no save data. Run yielding
operations in a field scene or another coroutine.

## Timed operations

- `cut.wait(frames)` holds movement for the requested number of ticks.
- `cut.animate(frames, update)` calls `update(tick, previous, current)`
  before each yield. Ticks start at 1. The fractions cover 0 to 1 in equal
  intervals. Return false to stop before the current yield.
- `cut.retry(attempts)` returns a function accepting an action and its
  arguments. It waits one tick between refusals and stops immediately on
  success or a permanent `"destination"` error. Use it only when a refused
  action has no side effects.
- `cut.camera(x, z, frames, onEnd?)` returns a camera handle or nil when
  unavailable. Use `camera.pan(x, z, frames)` for a new target and
  `camera.release()` to resume player tracking. Releasing twice is safe.

## Camera shots and cues

The caller supplies a frame renderer. This example also declares
`scenario-kit` and `visual-effects` and uses their existing callbacks.

```lua
local scene = require("mods.scenario-kit.scene")
local field = require("mods.visual-effects.field")
local cut = require("mods.cutscene-kit.cutscene")

local function showGate()
    local player = Mod.Game.GetPlayer().position
    cut.shot({
        frames=60, render=field.run, onEnd=scene.onEnd,
        clear=function() Mod.Game.FieldOverlay("") end,
        focus={x=12, z=9, frames=16},
        back={x=player.x, z=player.z, at=44},
        cues={[22]=function() Mod.Game.PlaySound(1365) end},
    }, function(t, rect, focused)
        if focused and t >= 22 and t < 32 then
            rect(190, 96, 4, 4, 0xffffff, 255)
        end
    end)
end
```

Call `showGate` from a running scene. An optional `sound` plays at startup.
Each cue runs before its frame is drawn. Camera refusal leaves timed cues
and drawing active, with `focused=false`. The renderer handles normal
cleanup and reports whether it ran. Supply `onEnd` and a non-yielding
`clear` callback to release an interrupted overlay and camera on cancellation,
errors and warps. A normal return releases the camera immediately.

[Kanto's renderer adapter](../kanto/scene_fx.lua) keeps graphics in the
campaign. [Seafoam](../kanto/seafoam.lua) and [the Power Plant](../kanto/plant.lua)
supply their own sound cues, durations and drawing callbacks.
