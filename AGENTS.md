# Game items

- Check whether the base game or a mod created the item.
- Edit mod-created items directly. Keep their existing IDs, including when translating their names or descriptions.
- Never edit a base-game item, including its name, description, icon or properties. If it needs changes, copy it to a free ID and edit only the copy.
- When copying a base-game item, verify that the original is unchanged and that the affected scripts use the new ID.

# Dialogue

- Let the engine wrap Lua dialogue. Use `\n` only for intentional line breaks. Never insert breaks to fit the window width.
- For direct conversations in Kanto, use `actors.place` for added NPCs and `actors.onTalk` for native NPCs. Both turn the NPC toward the player and restore the original pose afterward. Keep movement and facing for automatic scenes in the scene script.
- Test conversations from the side or behind the NPC. Reserve interactions without rotation for scenery and fixed objects.

# Kanto sprites

- Look for NPCs and portraits in the [supplied HGSS library](scenario/sprites/hgss/README.md) first. Overworld catalog numbers are specific to the sheet. Check the sprite code available in Black before integration.
- Keep the playable character's native Gen V sprites, including movement animations and battle views. Never replace them with Red or fan art.
- Prefer Gen IV and V assets for overworld NPCs and battle portraits. If none are available, look for fan art consistent with the DS art direction.
- Compare each overworld candidate with native Black NPCs. Check perspective, head-to-body proportions, outlines, shadows and on-screen size. Exclude generic pixel art that departs from the DS style.
- Use FireRed and LeafGreen only as placement references. Exclude Gen III sprites, even when enlarged.
- Consult the [inventory](scenario/sprites/README.md) and check the result at game scale. Record the artist, source and reuse terms for fan art.

# 3D battle cameras

- Give each zone one fixed camera position and angle for battles in the 3D environment. Use the same framing for wild encounters, trainer battles and scripted fights, regardless of the player's position or facing.
- Set the view in `eidos/engine/world/battle_spots.tsv` and regenerate the built-in table with `python3 eidos/tools/battle_spots.py inc`.
- Check the introduction and command view in Eidos. Keep both combatants visible and avoid foreground obstacles and exposed map edges.

# Eidos tests

- Use `./play-test` for automated tests and captures. Use `./play-test --mods "$mods"` for custom mod paths or `./eidosctl start` for a controlled session. Reserve `./play` for interactive play. For direct binary launches, export `EIDOS_WINDOW_HIDDEN=1 SDL_MAC_BACKGROUND_APP=1` before launch. Only show a window when the user requests it. Include this rule in delegated tasks.
- Run all in-game tests and captures in single-screen mode (`--window --layout one`). Include this rule in delegated tasks.
- Use dual-screen mode only when the user explicitly requests it.

# Kanto scenario videos

- Limit the main edit for each wave to 30 minutes. Prioritize story progression, rewards and important battles. Cut repetitive battles and test variants before speeding up dialogue.
- Keep full mission recordings separately for verification.
- Include these instructions in every delegated task that creates or fixes a scene. Each agent must record their work in Eidos before finishing the task.
- Record the final version of each scene from its trigger through its visible outcome. Show movement, dialogue and any battles and rewards.
- Save the MP4 in a dedicated mission directory under `build-atlas/<wave>/<mission>/`. Verify playback and link to the video in the report.
- Report any sped-up passages, test states and unrecorded scenes. If recording fails, explain the blocker.
