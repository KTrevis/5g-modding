# Cinematics

This optional data mod supplies the new-game camera track. [Kanto](../kanto/new-game-flyover.txt) supplies the destination, temporary field and three X/Z anchors relative to the field spawn. Keep offsets between −31 and 31 tiles. The destination must match [new-game.txt](../kanto/new-game.txt).

The engine plays the track only when starting a new game with both files available and valid. Without the track, the campaign keeps its starting location and skips the flyover. Continue and debug warps bypass the track.

Edit [build_track.py](build_track.py) to change the timing, easing, anchor weights, distance scale, fade effects or player visibility. Run `python3 mods/cinematics/build_track.py` from the repository root and include the updated [track](new-game-camera.txt). The game reads the compiled file directly. Run `python3 eidos/tests/test_new_game_camera.py` to check the original Kanto motion and track validation.

A campaign can override the file through the normal mod loading order. The first line is `CAM1 sample_count fade_in fade_out hide_player`. The count includes the pose shown during the opening fade. Use 2 to 1801 samples, fade effect 0 or 1, and 1 to hide the player or 0 to leave the player visible. Each remaining line is `weight_a weight_b weight_c distance_scale`. Supply three nonnegative weights that sum to 1 and a distance scale between 0.25 and 4. Each field update advances one sample after the opening fade.

## Field camera

The optional [field profile](field-camera.txt) controls Kenon camera areas. The map places the orbit center (`ORBT`) or the roof rectangle (`TILT`). It still owns collisions and traversal.

| Key | Unit | Valid range |
| --- | --- | --- |
| 1 | Ticks to return from the orbit to the player's tile | 1–120 |
| 2 | Roof transition width in sixteenths of a tile | 1–512 |
| 3 | Maximum pitch in 1/65536 turns | 1–16384 |

Another mod can register a `field_camera` table to override individual keys. The last explicit value wins. Orbit requires key 1. Roof tilt requires both keys 2 and 3. Missing or invalid keys disable the corresponding effect. Maps without either area keep their normal camera.
