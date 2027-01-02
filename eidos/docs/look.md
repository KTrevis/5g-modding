# The look of the field

Choose **Original** or **HD-2D** at first launch or under **Display > Lighting**.
Original keeps the game's baked lighting and painted shadows. HD-2D is the default.
It lets a mod add cast shadows, lamps, glowing textures, mist, light shafts, depth of
field, bloom and colours. Both modes keep the ground shadows under battle sprites.
Changing lighting leaves the frame rate and VSync settings alone.

The profile keeps its existing `look = original` or `look = hd-2d` value.
The old `shadows = sharp` and `shadows = soft` settings cannot start a second shadow pass.

On supported outdoor battle sprites, **Glow** lights the Pokémon carrying a flame
or lamp. It is most visible at night. The [sprite data](sprite-shading.md) covers
Unova species. Bloom depends on the brightness of the image and the campaign's
`bloom` and `bloomThreshold` values. Glow adds no light source to the ground.

Kanto's looks are in `mods/kanto/systems/field/ambiances.lua`. The Lua library is `mods/visual-effects/look.lua`, described
in [its README](../../mods/visual-effects/README.md).

| Part | File |
| --- | --- |
| The numbers of a look, and what travels to the renderer | `engine/g3d/look.h` |
| Fades, lamps found in the frame, normals, the camera | `sdk/field_look.c` |
| Shaders and passes | `engine/platform/plat_gl_look.c` |
| Where they join the 3D renderer | `engine/platform/plat_gl3d.c` (`look_on`, `render_with_aa`) |
| The service | `Mod.Game.SetLook` (`sdk/lua/bind_field.c`) |

## Where it works

- The OpenGL presenter on computers and OpenGL ES 3 on Android. Android uses the window resolution (1×)
  and falls back to the original lighting if the shaders, shadow map or RGBA16F render target fail to initialize.
  The `Native` renderer, iOS and the Vita keep the original picture. `Mod.Game.LookShown()` tells a mod.
- The field, whole. A battle on the real map takes the light of the place it is fought in: sun, shadows, leaves or
  window panes, lamps, shafts, mist, water glints, glowing textures, sprite rims and the finish with its depth of
  field, at the same spots of the map as in the field. The formulas are the same source (`GLSL_SHADE`). The light is put
  on the finished picture from its depth (`k_fs_light`), with a shadow map drawn once per battle map. Water writes no
  depth, so the map's own program works out the light of the water and of the glowing textures (`k_map_glsl`) into
  `GlFb.sign`, which that pass adds. The texture rules find a battle map's pictures by the same keys, and its lamps are
  added to those the field found (`battle_rules`, `battle_lamps`). A picture the engine makes for a remade model, such
  as a Pokemon Center's sides, has a key of its own and needs its own rule. Three things differ: a Pokemon's
  light is held just over the bloom's threshold, as a large white one would shine like a lamp; the water takes
  the sky's colour as seen from the field's height, as the battle's low camera would wash it out; and the mist and
  halos are worked out at a quarter of the size. Its menus and text, the other menus and the 2D scenes keep theirs.
- Signs to the player keep the game's own pixels: no light, shadow, blur, bloom or colours. They are the marks over a
  head ("!", "?", "...", the note) and all that is drawn with a camera other than the field's, such as the VS band,
  the badge, item and field move cut-ins, their sparks and the encounter effects. `is_sign` in `sdk/field_look.c`
  tells them apart: by projection, by a captured picture, or because the game draws them between `g3d_hw_signs(1)` and
  `g3d_hw_signs(0)`, as `FLD3D_CI_DrawEffect` does (its camera can have the field's own angle).
- The DS-size picture the game reads back takes the colours only, without shadows or blur.

## Size and speed

The renderer draws depth before lighting opaque polygons. Consecutive solid surfaces
can share a depth draw even when they have different textures. Cut-outs such as
leaves still use the original alpha test. HD-2D has its own shadow map and skips
the field's extra preparation for the other shadow renderer.

On desktop, the field renders at 0.75, 1, 1.25, 1.5 or 2 times the window dimensions.
It starts at 1, or 2 for a small window of at most 1.1 million pixels. The
budget tracks the selected frame rate, from 16.67 ms at 60 Hz to 8.33 ms at
120 Hz. The GPU timer covers only the 3D pass. The renderer also checks the
interval between frames. Above 60 Hz it tries 1.25 when native drawing
uses less than 55% of the budget and the frame interval is within 10% of
the target. It reduces supersampling first. The 0.75 fallback still uses
the original 60 Hz thresholds. The UI keeps its full resolution.

The renderer ignores late measurements from other sizes and resets its
decisions after a resize or rate change. `EIDOS_LOOK_LOG=1` prints the timings
and current size. `EIDOS_LOOK_SIZE` pins a size for comparisons. On macOS
the desktop host enables multithreaded OpenGL when the driver supports it.

Battles are measured apart and have a size of their own. The first one starts no higher than the field's.
A battle drawn smaller takes one sample a pixel. In fast forward at 2x to 4x, a slow picture is caught up by
showing fewer pictures, for up to 67 ms, so the game keeps its speed.

## Three parts

`Mod.Game.SetLook(part, data, frames)` replaces one part. Everything is little endian.

| Part | Records |
| --- | --- |
| 0 | One float for each number of `LOOK_PARAMS`, in its order. The change fades over `frames`, except behind a door or a warp: a fade that began out of sight is over when the place opens. |
| 1 | Up to 128 lights standing in the map: position, radius, colour, halo (8 floats). |
| 2 | Up to 1024 texture rules of 48 bytes (`TexRule` in `sdk/field_look.c`). |

`LOOK_PARAMS` and the `order` table of `look.lua` are the same list. `tests/test_look.py` compares them.

The second number of a texture rule is a set of bits. 2 is water. 8 is a window pane, which the sun shines through:
the shadow pass leaves its polygons out, so the frame around it draws the panes on the floor. Rooms have no ceiling in
the game's maps. `room` and `ceiling` in part 0 stand for one, and keep out the sun that would come from above. Panes
are not used in battles. `shafts` blurs into a haze when many windows stand in a row, so `beams` draws one upright
sheet of light for each window instead, cut by the shadow map.

A texture rule needs no position. It names a texture by its size and texels, so every map and prop that uses
the texture glows, casts light or ripples. Polygons of one texture that face the same way are one lamp when closer than a tile
and a half, or two and a half for a light that reaches five tiles.
A lamp stays known for up to ten seconds after it leaves the frame. Moving to a different map matrix group
clears these lamps, even when two floors use the same coordinates. The 24 lights nearest the player are drawn.

## Android comparison build

Set `EIDOS_ANDROID_HD2D=OFF` when building the Android client
to force original lighting and hide **Display > Lighting**. This leaves saved
preferences intact. Omit the variable to build with HD-2D support again.

## Find a texture's name

Run with `EIDOS_LOOK_DUMP=<folder>` and visit a place that has a look, or start a battle there. Each texture is written once as
`<KEY>.pam`, with the zone and place where it was first seen in the file's comment. Use `0x<KEY>` in
`look.texture`.

`EIDOS_LOOK=0` leaves the look out for the run, whatever the setting says.

## Test HD-2D lighting

CTest's `test_look` checks the Lua/C parameter layout and shader macro collisions.
It does not run the GPU. For a desktop smoke test, prepare the local game assets
and demo save and run this from the repository root.

```sh
uv run eidos/tests/test_look_render.py
```

The test uses nine hidden, single-screen sessions. The first checks the initial
chooser, both Pokémon's shadows, Glow on Litwick and the saved choice.
The other sessions set the same `look` option, check `LookShown()`, the in-game
clock and the shader log. They compare Original and HD-2D in a city, a forest,
a house, on the piers and in Oak's lab at
noon and at 23:00. It checks the colour of both Pokédex lids, the light on
the lab window frame and the change in outdoor light at night. Two sessions load
the Pallet Town battle environment directly from the demo save. The command
camera sees a glowing window after dark, even if the field has never used
HD-2D. This checks the renderer without starting a fight. Two forest sessions
verify that the legacy Soft override skips the classic shadow pass and that
the explicit Sharp test override still activates it.

## Measure performance in Kanto

Prepare the local game assets and the zone 391 demo save. Run one benchmark at
a time. Each process uses a disposable profile with the same campaign, clock,
route and single-screen window. The player walks in Pallet Town. The other
stops sample the lab, Saffron City, Viridian Forest and the water on Route 12.

```sh
python3 eidos/tests/bench_kanto.py --rate display --output display.json
python3 eidos/tests/bench_kanto.py --rate display --look original --output original.json
python3 eidos/tests/bench_kanto.py --rate display --look original --shadows sharp --output sharp-shadows.json
python3 eidos/tests/bench_kanto.py --rate 120 --uncapped --output throughput.json
python3 eidos/tests/bench_kanto.py --game /path/to/eidos --rate 60 --scale 100 --uncapped
```

The default is `--look hd-2d`. Use `--look original` to disable HD-2D. The
benchmark waits for `Mod.Game.LookShown()` to match and checks it on every
sampled tick. Original lighting defaults to the game's painted shadows.
Soft shadows are intentionally disabled because of their cost on large maps.
The diagnostic override `--shadows sharp` measures dynamic outdoor shadows
with original lighting. It is only available to tests.
The benchmark leaves the player's settings intact.

By default the window is 1024 × 576 points. On a 2× display this gives a
2048 × 1152 framebuffer. `--scale` controls the HD-2D pass. `--resolution`
controls the DS 3D scale. The full-screen world follows the window.

Use the first command for paced presentation intervals. Use `--uncapped`
to measure available throughput. It removes waiting and disables VSync in
the temporary profile before startup. Use `--no-vsync` alone to keep the
game clock paced. To compare throughput with 0.3.0, use `--rate 60 --uncapped`
on both builds. For HD-2D, also set `--scale 100` on both. For original
lighting, use `--look original` on both. Use `--shadows original` to pin the
shadow style on older 0.3.1 builds that defaulted to Soft.
The 0.3.0 field has one presentation per tick.
At 120 Hz, 0.3.1 requests two and can skip a late picture. Simulation ticks,
the displayed frame rate and uncapped throughput therefore differ.

The host records intervals between returns from window swaps. A driver may
queue frames, so these numbers measure the application's output, not the
physical panel. Use `--engine-profile phases.json` for the engine's per-tick
timings in JSON and CSV, including startup and travel between stops.
The benchmark discards the first quarter of each stop and reports frames per
elapsed second and the 95th percentile of the remaining intervals. Older hosts
without `EIDOS_FPS=trace` only support a throughput estimate from complete
groups of 120 presentations.
