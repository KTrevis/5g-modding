# Repository language

- Write new repository text in English, including documentation, comments, interface text, release notes, and Git commit subjects and bodies. Keep chat replies in the user's language.
- Preserve proper names, original game data and intentional localization resources.

# Git workflow

- Never merge branches or pull requests unless the user explicitly requests that specific merge. This includes local and fast-forward merges.
- When the user requests a merge without specifying a target, use `dev`.
- Always create pull request branches from the latest `dev` and set `dev` as the base branch for every pull request.

# Black's original content

- Never overwrite any content of Black: text, dialogue, trainers, parties, pictures, items, maps, scripts, sounds or tables. The original must stay intact while a mod is active. Add a new slot after the game's own and point the mod to it. If the engine has no room, extend the engine.
- Before replacing a numbered file or a text line, check that its number is past the end of the game's own. Include this rule in delegated tasks.

# Game items

- Check whether the base game or a mod created the item.
- Edit mod-created items directly. Keep their existing IDs, including when translating their names or descriptions.
- Never edit a base-game item, including its name, description, icon or properties. If it needs changes, copy it to a free ID and edit only the copy.
- When copying a base-game item, verify that the original is unchanged and that the affected scripts use the new ID.

# Trainer pictures

- Never replace a trainer picture, versus banner or class name of Black. Give each new trainer a class of its own in `mods/kanto/eidos/tables/trainer_classes.txt` and [classes.lua](mods/kanto/data/classes.lua). Its pictures and names use the numbers after the game's. See [the table's format](eidos/docs/game-tables.md#trainer_classestxt).

# Dialogue

- Let the engine wrap Lua dialogue. Use `\n` only for intentional line breaks. Never insert breaks to fit the window width.
- For direct conversations in Kanto, use `actors.place` for added NPCs and `actors.onTalk` for native NPCs. Both turn the NPC toward the player and restore the original pose afterward. Keep movement and facing for automatic scenes in the scene script.
- Test conversations from the side or behind the NPC. Reserve interactions without rotation for scenery and fixed objects.

# Interface fonts

- Use only the game's standard font for all new interface text, including labels, numbers, key hints and mockups. This is font 0 (12x15) of the archive `a/0/2/3`. Never use the small fonts 1 (10x10) and 2 (11x13), even where the [UI kit](eidos/docs/ui-kit.md) suggests them. If the text does not fit, change the layout.

# Local ROM resources

- Run `./scripts/assets/game-assets prepare` in a new worktree before direct Cargo builds or asset tests. The Kanto launcher and `./scripts/maps/kenon-map` already do this.
- Run `./scripts/assets/game-assets catalog` to attach or build the shared offline catalogs. Search both with `./scripts/assets/game-assets catalog --find cycle_bike`. Inspect the returned `preview` paths and [catalog guide](assets/heartgold/README.md).
- Each game has `extract/{black,heartgold}/catalog/index.html`, `index.json`, numbered sheets and individual PNGs. Use the archive and member in `sources`. A contact sheet number is not a game ID. Confirm that a proposed HGSS ID is registered in Kenon before using it.
- Treat the shared cache as read-only. Track recipes and patches. Never force-add ignored ROM outputs.
- Any new or changed resource derived from a ROM and shipped to players must be produced by a WebAssembly generator in `updates/generators`. Never rely on a change to Kenon or the native import recipe alone. Include this rule in delegated tasks.

# Kanto sprites

- Look for NPCs and portraits in the [local HGSS catalog](assets/sprites/hgss/README.md) first. Overworld catalog numbers are specific to the sheet. Check the sprite code available in Black before integration.
- Keep the playable character's native Gen V sprites, including movement animations and battle views. Never replace them with Red or fan art.
- Prefer Gen IV and V assets for overworld NPCs and battle portraits. If none are available, look for fan art consistent with the DS art direction.
- Compare each overworld candidate with native Black NPCs. Check perspective, head-to-body proportions, outlines, shadows and on-screen size. Exclude generic pixel art that departs from the DS style.
- Use FireRed and LeafGreen only as placement references. Exclude Gen III sprites, even when enlarged.
- Consult the [inventory](assets/sprites/README.md) and check the result at game scale. Record the artist, source and reuse terms for fan art.

# 3D battle cameras

- Give each zone one fixed camera position and angle for battles in the 3D environment. Use the same framing for wild encounters, trainer battles and scripted fights, regardless of the player's position or facing.
- Set Kanto views in `mods/kanto/eidos/tables/battle_spots.txt`. The active campaign supplies these rows at startup. Keep Black's built-in table intact.
- Check the introduction and command view in Eidos. Keep both combatants visible and avoid foreground obstacles and exposed map edges.

# Eidos tests

- Wait for an observable event or state, never a fixed delay. Fail on timeout with the expected and observed state. Apply this to disposable capture scripts and delegated tasks too.

- Do not play through battles to test them. The battle engine is known to work. For a battle, the only thing to check is that the team holds the right Pokémon. Compare the species, levels, abilities, moves and items in the data with the intended team, then stop. Include this rule in delegated tasks.
- Use `./scripts/game/play-test` for automated tests and captures. Use `./scripts/game/play-test --mods "$mods"` for custom mod paths or `./scripts/game/eidosctl start` for a controlled session. Reserve `./scripts/game/play` for interactive play. For direct binary launches, export `EIDOS_WINDOW_HIDDEN=1 SDL_MAC_BACKGROUND_APP=1` before launch. Only show a window when the user requests it. Include this rule in delegated tasks.
- Run all in-game tests and captures in single-screen mode (`--window --layout one`). Include this rule in delegated tasks.
- Use dual-screen mode only when the user explicitly requests it.

# Campaign debugging

- Use the ID from your own hidden `./scripts/game/eidosctl start` session. Run `./scripts/game/eidosctl --session "$id" --mod kanto-lab debug` for a compact JSON snapshot. Change the namespace for other campaigns.
- Append `why ID` for a trainer or prerequisite, `since CURSOR` for new events, or `until 300 KIND [ID]` for a bounded run. Check `result.matched`. The game stays paused after `until`.
- Use `debug diff mark` before an action and `debug diff` afterward. Use `debug trace on [KEY]` and `debug trace off` for sampled changes. Read `source` for the registration line. Catch a long non-interactive wait with `debug until 900 stall`.
- Use `debug help` for event kinds. See the [debugger guide](mods/campaign-debugger/README.md) for codes and optional map output.
