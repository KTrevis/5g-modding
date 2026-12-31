# The look of the field

A mod can light the 3D field: a sun with cast shadows, lamps, glowing textures, mist, light shafts, depth of
field, bloom and colours. The game's own polygons, textures and baked light stay what they are. The player
chooses between them in the settings: **Display > Lighting**, *Original* or *HD-2D* (the default).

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

The opaque polygons are drawn twice: first their depth alone (`eidos_look_depth`), then lit, so that only what is
seen is lit. In a cave this is most of the work saved, and the picture is the same to the pixel. The air and the
depth of field are worked out at a quarter of the window's size.

On desktop, the field renders at 0.75, 1, 1.25, 1.5 or 2 times the window dimensions.
It starts at 1. The aim is 90 frames a second with the pacing off (`EIDOS_NOWAIT=1 EIDOS_FPS=1`), so 60 keeps
a margin. Measure that way: a paced GPU slows its clock and its times mean little.
`eidos_look_time` measures the GPU's time and the time between frames. When frames come late with a busy GPU,
or the GPU takes over 12.5 ms, twice in a row, the size goes one step down until the game restarts. Under
4.5 ms it goes back up, never to a size found slow. `EIDOS_LOOK_LOG=1` prints them, `EIDOS_LOOK_SIZE` keeps a
size.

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
