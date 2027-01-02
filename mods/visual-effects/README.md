# Visual Effects

Declare `visual-effects` in the campaign's dependencies and load
`local effects = require("mods.visual-effects.field")` at initialization.

- `map:onIdle(effects.particles{count=24, color=0xfff594, dx=.19, dy=.09})` draws a deterministic layer. Speeds are in 384 × 216 viewport units per tick. The layer leaves the controls active and stops when callbacks stop. Use one layer per frame.
- `map:onIdle(effects.ambient{{shape="petal", count=12, colors={0xffb7cf}, dx=.42, dy=.24, time="day"}})` draws layers of `petal`, `leaf`, `firefly`, `mote`, `snow`, `ember`, `sand` or `mist` particles that stay in place in the world while the player walks. `time` limits a layer to day or night (20:00 to 5:00 on the game clock). `where(x, z)` limits it to a part of the map, from the matrix tile at the center of the view, with a fade at the border. The layers fade in again after a dialogue or a battle. Pass every layer of a map in one call. `mist` layers stay out while the field is drawn with a look, which has its own mist.
- `effects.radialLight{radius=36, falloff=41, edge=0x101b33}` sets the clear radius and transition width in DS pixels. Their sum must be at most 255. The outer tint blends at 80% opacity. Set `glow=true` to tint the center instead. `offsetX` and `offsetY` shift the center in DS pixels (−256 to 255, positive right and down). Call `effects.radialLight()` to clear it. A map change also clears it.
- `effects.current{x=15, z=4, width=2, height=24, dir=1, period=3}` scrolls a texture on the water. Use a width of zero to stop it. The period is 1–255 ticks per texel and defaults to 4. Movement rules belong to the campaign.
- `effects.run(frames, draw)` calls `draw(tick, rect)` in a scene coroutine and captures input while drawing. Use `rect(x,y,w,h,rgb,alpha)`, `effects.star` or `effects.ring` with a total of up to 512 rectangles per frame.

Supply an optional `water-current.rgba` in the campaign root. Use row-major RGBA8 with the horizontal axis pointing downstream. The default sheet is 32 × 16 pixels. Set `sheetWidth` and `sheetHeight` to 8, 16, 32 or 64 to match another sheet. A missing or malformed sheet uses the fallback ripple.

## Ambiences

`local look = require("mods.visual-effects.look")` lights whole places: sun, cast shadows, lamps, mist, depth of field, bloom and colors. It needs the OpenGL renderer. The player can choose the original picture under **Display > Lighting**.

```lua
look.define("day", {sun={from=312, height=46}, sunColor={0xffe9c4, .95}, shadow=.9, bloom=.5})
look.define("dusk", {extends="day", sun={from=296, height=28}, sunColor={0xffb066, 1.7}})
look.define("forest", {extends="day", cookie=.85, cookieSize=52, cookieLeaves=1, shafts=.26, mist=.25})

look.zones({428, 434}, {day="day", dusk="dusk"})  -- by hour
look.zones({442}, "forest")                       -- the same all day
look.area(815, function(x, z) return z >= 170 end, "dusk")
look.start()
```

- An ambience names only what it changes from the one it `extends`. [The types](api.luals) list every setting with its unit.
- The phases are dawn (5:00), day (8:00), dusk (17:00) and night (20:00). Without `dawn`, dusk serves. Without `dusk` or `night`, day does. Places fade into each other in one second, and hours in fifteen.
- `look.zones(zones, {hours=names})` takes one ambience for each hour, 0 to 23, so the sun can move through the day. Pokémon Centers use it.
- For a scene, `look.hold("dusk", 90)` holds an ambience and `look.release(90)` gives the place its own back.
- `look.texture({0x743EA104}, {emit={0xffc870, 1.6}, radius=4, halo=.5})` makes a texture glow and light what is round it, wherever a map uses it. `from` and `range` keep the glow to the texels near one color. `keep` mixes in the texel's own color. `water=true` makes a texture glint. `pane=true` lets the sun through the glass, so that only the window frame throws a shadow. [The engine's guide](../../eidos/docs/look.md) explains how to find a texture's name.
- `look.texture(keys, spec, "bright")` holds only in that ambience, over the texture's usual rule. Laboratories and offices use it for windows that are blue by day and warm in the evening.
- `room={west, north, east, south}` and `ceiling=height`, in 1/16 tile, close a room over. The sun then enters only through its `pane` textures and the sides where the map has no wall. `beams` shows its light in the air, as one beam for each window of the west or east wall. `beamAt` and `beamStep` place them along z.
- `look.lamp(zone, {x=10, y=2, z=8, radius=5, color=0xffc870})` stands a light where no texture shows one.

## Field transitions

Call `effects.doors{openAt=1, closedAt=2.5, travel=1536, smooth=true}` once during campaign initialization. Distances are in tiles, from 0 to 16. The fully open distance must be smaller than the fully closed distance. Travel is in model units (0–4096). The mod samples the curve every 1/256 tile into `door_travel`. The renderer reads the resulting offsets for Kenon SLID panels only. Missing samples leave the door closed. Leave out `smooth` for linear movement.

For radial lighting, `opacity` sets the edge alpha (0–255, default 205). Set `smooth=false` for linear alpha interpolation in squared distance. The mod supplies a 257-byte ramp once when the light changes.

For direct SDK calls, pass all eight arguments to `Mod.Game.SetWaterCurrent`, including the period and sheet dimensions. Supply the alpha ramp to `Mod.Game.SetRadialLight` or pass an empty string when clearing it. The helpers above supply these values.
