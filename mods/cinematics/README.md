# Cinematics

This optional data mod supplies the new-game camera track. [Kanto](../kanto/new-game-flyover.txt) supplies the destination, temporary field and three X/Z anchors relative to the field spawn. Keep offsets between −31 and 31 tiles. The destination must match [new-game.txt](../kanto/new-game.txt).

The engine plays the track only when starting a new game with both files available and valid. Without the track, the campaign keeps its starting location and skips the flyover. Continue and debug warps bypass the track.

The track holds several shots. Each one eases between two poses and the next one cuts in. NPCs placed by Lua mods, such as `actors.place` in Kanto, appear during the flyover. Scenes, dialogue and idle movement stay off until the campaign starts.

Edit `SHOTS` in [build_track.py](build_track.py) to change the timing, anchor weights, distance scale, yaw and pitch of each shot. The same file sets the fade effects and player visibility. Run `python3 mods/cinematics/build_track.py` from the repository root and include the updated [track](new-game-camera.txt). The game reads the compiled file directly. Run `python3 eidos/tests/test_new_game_camera.py` to check the shots and track validation.

A campaign can override the file through the normal mod loading order. The first line is `CAM2 sample_count fade_in fade_out hide_player`. The count includes the pose shown during the opening fade. Use 2 to 1801 samples, fade effect 0 or 1, and 1 to hide the player or 0 to leave the player visible. Each field update advances one sample after the opening fade.

Each remaining line is `weight_a weight_b weight_c distance_scale yaw pitch`:

- three nonnegative weights that sum to 1
- a distance scale between 0.25 and 4
- a yaw between −180 and 180 degrees and a pitch between −90 and 90, both relative to the field camera. Positive yaw moves the camera east of its target. Negative pitch lowers it. The engine keeps the final pitch between about 6 and 84 degrees.

`CAM1` tracks leave out both angles and keep the usual field angle.

## Field camera

The optional [field profile](field-camera.txt) controls Kenon camera areas. The map places the orbit center (`ORBT`), the roof rectangle (`TILT`) or the boarding tile (`PLAT`). It still owns collisions and traversal.

| Key | Unit | Valid range |
| --- | --- | --- |
| 1 | Ticks to return from the orbit to the player's tile | 1–120 |
| 2 | Roof transition width in sixteenths of a tile | 1–512 |
| 3 | Maximum pitch in 1/65536 turns | 1–16384 |
| 4 | Turn toward the train in 1/65536 turns | 0–16384 |
| 5 | Platform pitch in 1/65536 turns | 0–16384 |
| 6 | Viewing distance in sixteenths of a tile | 32–512 |
| 7 | Northward framing offset in sixteenths of a tile | 0–128 |
| 8 | Vertical framing offset in sixteenths of a tile | 0–128 |

Another mod can register a `field_camera` table to override individual keys. The last explicit value wins. Orbit requires key 1. Roof tilt requires both keys 2 and 3. The platform view uses built-in defaults for missing keys and blends over six tiles. Maps without a camera area keep their normal camera.
