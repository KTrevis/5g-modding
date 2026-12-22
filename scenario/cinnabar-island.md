# Cinnabar Island · Cinnabar Island

## Two arrivals

- From Pallet Town, take Route 21 to the south with Surf. `scripts/Route21.asm` manages the trainer of the route. This approach does not imply the crossing of the [Seafoam Islands](seafoam-islands.md)s.
- From Route 20, reach the island east. In both cases, `CinnabarIslandDefaultScript` in `scripts/CinnabarIsland.asm` search `SECRET_KEY` Without a key, the player moves back from a tile in front of the gym. `text/CinnabarIsland.asm` → [`_CinnabarIslandDoorIsLockedText`](maps/CinnabarIsland.md#cinnabarislanddoorislockedtext).

## Manor

1. The statues command a common state, `EVENT_MANSION_SWITCH_ON`. The scripts `scripts/PokemonMansion1F.asm` and `scripts/PokemonMansion2F.asm` switch the doors. The return to the external card resets this state.
2. In `scripts/PokemonMansion3F.asm`, `PokemonMansion3FDefaultScript` distinguishes the falls around 1F and 2F. Use the fall to 1F to reach the stairs of the basement. The Secret Key is a pick-up object of `data/maps/objects/PokemonMansionB1F.asm`.
3. The four newspapers document the discovery of Mew and the experiences on Mewtwo. Their reading remains optional. `text/PokemonMansion2F.asm` → [`_PokemonMansion2FDiary1Text`](maps/PokemonMansion2F.md#pokemonmansion2fdiary1text) and [`_PokemonMansion2FDiary2Text`](maps/PokemonMansion2F.md#pokemonmansion2fdiary2text), `text/PokemonMansion3F.asm` → [`_PokemonMansion3FDiaryText`](maps/PokemonMansion3F.md#pokemonmansion3fdiarytext), `text/PokemonMansionB1F.asm` → [`_PokemonMansionB1FDiaryText`](maps/PokemonMansionB1F.md#pokemonmansionb1fdiarytext).

## Gym

- The six `engine/events/hidden_events/cinnabar_gym_quiz.asm` questions each command a door. A good answer helps avoid the fight. A bad answer is the trainer to face. In `scripts/CinnabarGym.asm`, follow `CinnabarGymOpenGateScript` after the victory.
- In `data/trainers/parties.asm`, `BlaineData` line Caninos 42, Ponyta 40, Galopa 42 and Arcanin 47. Distinguish `EVENT_BEAT_BLAINE` and `EVENT_GOT_TM38`. See `text/CinnabarGym.asm` → [`_CinnabarGymBlaineReceivedVolcanoBadgeText`](maps/CinnabarGym.md#cinnabargymblainereceivedvolcanobadgetext).
- Return to [Viridian City](viridian.md) with the first seven badges. In `scripts/ViridianCity.asm`, `ViridianCityCheckGymOpenScript` checks all badges except the Earth Badge before placing `EVENT_VIRIDIAN_GYM_OPEN`.

## Optional laboratory

- In `engine/events/cinnabar_lab.asm`, `GiveFossilToCinnabarLab` accepts a Dome Fossil (Kabuto), Helix Fossil (Omanyte) or Old Amber (Aerodactyl). A deposit sets `EVENT_GAVE_FOSSIL_TO_LAB` and `EVENT_LAB_STILL_REVIVING_FOSSIL`.
- Passing through the outside map of Cinnabar Island erases the waiting. `scripts/CinnabarLabFossilRoom.asm`, the researcher puts the Pokémon back to level 30. The cycle ends after a successful donation. `text/CinnabarLabFossilRoom.asm` → [`_CinnabarLabFossilRoomScientist1FossilIsBackToLifeText`](maps/CinnabarLabFossilRoom.md#cinnabarlabfossilroomscientist1fossilisbacktolifetext).
- The laboratory exchanges appear in `scripts/CinnabarLabTradeRoom.asm` and `scripts/CinnabarLabFossilRoom.asm`. The TM35 is independent of the repository in `scripts/CinnabarLabMetronomeRoom.asm`.

## Wave 9 · Integration into Black

- [Route 21](../maps/plans/route-21.json) and [island](../maps/plans/cinnabar-island.json) share matrix 255 with Pallet Town. Origins are respectively (32.288), (32.384) and (32.256). Route 20 West (747) begins in (64.384). Tiles 13 to 16 on the east side of the island overlook the sea.
- To open the water, declare `"surfable": true` in the Kenon plan and use `water`. The other planes keep their water blocked. Kenon writes the native land 0x3D with the indicators 0x56. The engine manages the mount, the movement and the landing. In zones 428 to 765, [field_moves.lua](../mods/kanto/field_moves.lua) filter `move.known` for Surf (57). It takes a known capacity and the Soul Badge (index 4). No Lua inscription per bank. In Pallet Town, follow the channel south in local column 14.
- The four fishermen respond to an interaction. The five swimmers can also spot the player. The teams follow `data/trainers/parties.asm` (Fisher, Swimmer, CueBall) and the detection distances follow `scripts/Route21.asm`. The engine uses line 434 for the group of six Magikarp. The nine wins are independent.
- The doors of 726, in the order of indices 0 to 4, lead to the Centre 727 (native block 489), the Shop 728, the Laboratory 729, the Manoir 735 and the Gym 739. The Centre retains its reception and native care. The shop offers four articles. The three stairs of the laboratory serve the exchanges 730, the techniques 731 and the restoration 732.
- [island.lua](../mods/kanto/island.lua) removes one sample after confirmation. `islandFossil` stores 1 for the Dome Fossil, 2 for the Helix Fossil or 3 for Old Amber. Entering Cinnabar Island (726) sets `islandReady`. The scientist keeps the specimen if the party and PC are both full. Successful delivery clears both fields before the scene starts.
- According to `data/events/trades.asm`, Raichu gives Electrode (DORIS), Mimitoss gives Saquedeneu (CRINKLES) and Ponyta gives Otaria (SAILOR). Each exchange passes through `mon:Trade` and becomes final after success. Kanto's TM35 (Metronome, Capacity 118) uses the internal machine TM118 and the new object 657, duplicated since 354. The 28 compatible species follow Gen I data. The donation remains available if the Bag is full.
- The English plans and dialogues are original. Building silhouettes and stairs use the Gen V catalogue. The coast, islets and furniture differ from the Gen III markers. The west and south sides of the island use spaced rocks to stay in the loading capacity of Block 1376.

## Gen V checks

- [Lua tests](../mods/kanto/tests/island.lua) for prerequisites, refusals, recoveries, storage, unique exchanges, TM35 and nine combats. Kenon tests check the origins, continuity of passages and maintenance of collisions by default.
- Eidos confirmed the refusal without badge, the two senses of Route 21, the arrival to the east in 747, the sight fight on the mount, the care, the shopping, the stairs and the validation of the repository on the return to the island. The restitution tests use prepared states. The catches are in `build-atlas/vague9/ile/`.
- For the other lots, compare the basement to `data/maps/PokemonMansion_B1F/map.json` Gen III side. Test the falls and the two states of each door, a keyless exit, a successful quiz then missed, the resumption of the TM with the free bag and two successive deposits. Distinguish the return to the laboratory corridor from a real exit on the island.

### Eidos reward presentation

The camera pans to the shaking tank. At the flash, the restored Pokémon appears with its cry, steps forward and turns to the scientist. The reward panel shows the level 30 Pokémon and plays the partner fanfare. The scientist confirms whether it joined the party or went to the PC.

Single-screen Eidos recordings use disposable saves and normal playback speed. [Kabuto](../build-atlas/kanto-polish/fossils/kabuto.mp4) includes the deposit and scripted travel outside and back. [Omanyte](../build-atlas/kanto-polish/fossils/omanyte.mp4) starts with a ready sample and a full party. [Aerodactyl](../build-atlas/kanto-polish/fossils/aerodactyl.mp4) starts with a ready sample and an open party slot.

## Gen I reference sheets

[CinnabarGym](maps/CinnabarGym.md) · [CinnabarIsland](maps/CinnabarIsland.md) · [CinnabarLab](maps/CinnabarLab.md) · [CinnabarLabFossilRoom](maps/CinnabarLabFossilRoom.md) · [CinnabarLabMetronomeRoom](maps/CinnabarLabMetronomeRoom.md) · [CinnabarLabTradeRoom](maps/CinnabarLabTradeRoom.md) · [CinnabarMart](maps/CinnabarMart.md) · [CinnabarPokecenter](maps/CinnabarPokecenter.md) · [PokemonMansion1F](maps/PokemonMansion1F.md) · [PokemonMansion2F](maps/PokemonMansion2F.md) · [PokemonMansion3F](maps/PokemonMansion3F.md) · [PokemonMansionB1F](maps/PokemonMansionB1F.md) · [Route21](maps/Route21.md)
