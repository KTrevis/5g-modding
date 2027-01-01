# Indigo Plateau

Lobby 755 connects the plateau to Lorelei’s room (756). In Red,
`scripts/IndigoPlateauLobby.asm` resets the Elite Four on return in
`IndigoPlateauLobby_Script`. For the layout, see the warp to
`MAP_POKEMON_LEAGUE_LORELEIS_ROOM` in
`pokefirered/data/maps/IndigoPlateau_PokemonCenter_1F/map.json`.

## Red before Lorelei

The player stands at (11, 9), presents eight badges and registers a team.
Red emerges from the door at (11, 7) and stops at (11, 8). Blue reveals
Red’s defeat later in the Champion’s room.

- If the player declines or the battle fails to start, registration stays open.
- After a win, Red turns toward the door, walks around the player and leaves.
- After a loss or draw, Red challenges the player again at the next registration.
- Only a win sets `foughtRedLeague`. Red does not heal the team. The player
  can visit the nurse and must confirm again before the door opens.
- Returning Champions and players already facing the Elite Four skip this scene.

The Pallet Town starter determines [Red’s team](../mods/kanto/zones/mt_silver/red_duel.lua).
See the [lobby tests](../mods/kanto/tests/plateau.lua) and
[Champion tests](../mods/kanto/tests/champion.lua) for the three variants.
