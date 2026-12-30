# Kanto residents and trainers

Open the Kanto mod folder as a project. In a zone, choose **Add → Lua person** and click a free tile. For a working example, open Viridian Forest (442) and select any of the two residents or three Bug Catchers in **On this map → Lua people**. The editor switches to the flat map when placing someone. Select the character sprite, facing and role.

- **Resident** supports dialogue, standing still, turning, pacing along one axis and wandering. Walkers can travel one to four tiles from their starting tile.
- **Trainer** supports a class, name, three lines of dialogue, sight range and one to six Pokémon. Set sight to zero for a trainer who only battles when spoken to. Each Pokémon needs a species, level, ability and at least one move. The four move slots match the battle engine. Leaders and rivals use scripted introductions and are excluded from this picker.

Choose **Save**. Click the marker or its entry in **On this map → Lua people** to edit or delete the person. Drag the marker to move it. Moves are saved immediately. Restart the mod in Eidos to load changes.

The editor manages only the records in `kenon_npcs.lua`. Kanto loads them through `editor_actors.lua`. Native people still use the **Person** tool. Kenon checks terrain, native people, warps, other residents and scripted positions in the optional `kenon-actors.json` reservation list. It reads data only, including when you open a third-party project.

Eidos shares 16 simultaneous avatar slots between the editor layer, scripted actors, ground items and other mods. The Add panel displays the total reserved slots. The editor checks the latest reservations again when saving. Kanto counts alternative actors once, reserves their possible spawn cells and leaves a slot for temporary appearances. Other mods and moving actors can still occupy a tile at runtime.

Kenon converts local map tiles to absolute matrix coordinates. Each record keeps its identifier when moved, allowing the game to track trainer victories. Keep the module in the generated format. Kenon refuses to rewrite hand-edited Lua it cannot round-trip safely. The tool is hidden for projects without this module.


## Refresh Kanto reservations

From the repository root, run `python3 maps/actors.py` after changing scripted placements. This command loads the trusted local Kanto modules with a simulated field. Do not run it on untrusted scripts. The scanner follows `actors.place` during initialization. Add explicit reservations in `maps/actors.py` for direct spawns, temporary scenes and mutually exclusive variants. Validate with `python3 -m unittest maps.test_integrity`. The test also checks trainers’ first sight tiles against published collisions.
