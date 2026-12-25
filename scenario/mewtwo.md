# Mewtwo in the Cerulean Cave

- After entering the [Hall of Fame](hall-of-fame.md), use Surf to reach the islet in the [cave basement](cerulean-cave.md). Land at (19, 20) and climb the steps. Mewtwo faces south at (19, 17) in zone 765.
- [Mewtwo](../mods/kanto/mewtwo.lua) uses Black's native sprite 4247. Accepting the challenge focuses the camera on the islet. The native field light pulses around Mewtwo. Its cry spreads violet light over the water. The native level 70 battle uses music sequence 1144.
- The permanent `leagueChampion` title unlocks the encounter. Only capture sets `beatMewtwo`. [The shared legendary handler](../mods/kanto/legendary.lua) clears obsolete completion flags when the Pokédex shows that the species was never obtained. Old saves cannot distinguish a trade from a capture when both the flag and the Pokédex entry are already set.
- Escape, knockout, defeat, draw and failed battle launches all allow another attempt. Defeat returns the player to the [last visited Pokémon Center](../mods/kanto/centers.txt) or [home in Pallet Town](pallet-town.md) if no visit was recorded.

## References and Choices Gen V

- Red/Blue, revision `1982c0c` — `data/maps/objects/CeruleanCaveB1F.asm`, position (27,13), level 70. `scripts/CeruleanCaveB1F.asm`, `CeruleanCaveB1FMewtwoText` Call `TalkToTrainer` with `MewtwoTrainerHeader` and `EVENT_BEAT_MEWTWO`. English text in `text/CeruleanCaveB1F.asm` → [`_MewtwoBattleText`](maps/CeruleanCaveB1F.md#mewtwobattletext).
- The mod deliberately allows retries after a knockout or escape. It asks for confirmation before starting the battle.
- FireRed, revision `ce6406d` — `data/maps/CeruleanCave_B1F/map.json`, islet in (7.12), facing south. Position adapted to [plan provided](../maps/plans/cerulean-cave-b1f.json). No Gen III sprite.
- [Eidos](../eidos/sdk/mod_event_battle.c) converts native [battle results](../aletheia/src/game/arm9/btl_setup_types.h) 3 and 4 to escape and 5 to capture. The public Lua constants remain unchanged.

## Checks

- [Current encounter](../build-atlas/refonte/mewtwo/mewtwo.mp4) on a disposable save with the League title and a level 100 Zekrom. The recording starts on the islet.
- [Earlier encounter](../build-atlas/kanto-polish/mewtwo/awakening.mp4) on a disposable save with the League title, a level 100 Crobat and a Master Ball. Mewtwo remains after escape and disappears after capture.
- [Migration test](../build-atlas/kanto-polish/rematches/mewtwo-capture.mp4) with the old flag set and an empty caught entry. Recorded before the new effects.
- [Lua simulation](../mods/kanto/tests/mewtwo.lua) covers unlocking, facing, refusal, rejected launches, battle outcomes and saved state. [Shared tests](../mods/kanto/tests/legendary.lua) check all four encounters.
- [Earlier defeat recording](../build-atlas/vague12/retour/Retour-integral.mp4) with test visits to Cerulean and Vermilion. Losing to Mewtwo returns the player to the Vermilion counter (547) and restores Magikarp to 13 HP. [Map tests](../maps/tests/test_centers.py) cover all eleven Centers.
- The earlier recordings under `build-atlas/vague12/mewtwo/` predate the retry rule. In that version, winning by knockout also removed Mewtwo.
