# Lavender Town · Return of Mr. Fuji

The [Lua module](../mods/kanto/tower_fuji.lua) manages the inhabitants, the last room of the [Pokémon Tower](lavender.md), the rescue and the gift. The [five backup indicators](../mods/kanto/tower_fuji_fields.lua) are independent. An earlier backup starts with the three grunts present and without flute.

## From refuge to the Tower

- In [city](../maps/plans/lavender.json), the origin of the matrix is (256, 160). Three inhabitants and four signs point the player. The girl asks if the player believes in ghosts. Both answers have separate dialogues.
- At [refuge](../maps/plans/lavender-rest-house.json), the two volunteers spoke about the absence of Mr. Fuji. Their texts changed as soon as he returned. Psychickwak (4151), Nidorino (4130) and the magazine on the table remained visible.
- At [7F](../maps/plans/lavender-tower-7.json), the three lines of sight cover the five tiles of the driveway. Talking to a grunt also triggers the fight. Valid victory `towerRocket1`, `towerRocket2` or `towerRocket3`. The grunt pronounces its last text, bypasses the player and then disappears to the stairs. The defeat allows another attempt.

| Case and direction | Team | Land/class |
| --- | --- | --- |
| (12, 13) is | Two Zubats and one Nosferalto, niv. 25 | 109 / 39 |
| (16, 11) West | Smogo and Soporifik, niv. 26 | 112 / 77 |
| (12, 9) is | Zubat, Rattata, Rattatac and Zubat, niv. 23 | 109 / 39 |

The uniforms and portraits come from the [HGSS library](sprites/hgss/README.md). The central team uses the women's outfit as in the den. The abilities and talents are adapted to Black. The catalog does not provide a board dedicated to Mr. Fuji. The mod uses the old man in green of Black, code 69. The player retains his native sprites.

## Rescue and donation

1. After the three wins, talk to Mr. Fuji in (14, 7). Marowak's lock falls within the 6F. Successful transfer to the shelter in (7, 8) validates `rescuedFuji`. In case of refusal of transfer, the player can speak to Mr.
2. This only indicator changes the dialogues of the refuge, moves Mr. Fuji towards (5, 5) and serves to release the entrance of [Silph](saffron.md). The Poké Flute remains to be obtained.
3. Talking to Mr. Fuji at the shelter. If the Bag refuses object 644, the player can start again. Once the flute is in the Bag, `gotPokeFlute` prevents a second donation. Both Snorlax belong to [Southern roads](routes-12-18.md).

## References and verifications

Checked local revisions against [the increase](walkthrough.md). The mod's English dialogs are original. The logic and text references come from pokered files `scripts/` and `text/`.

- [LavenderTown.asm](maps/LavenderTown.md) — `LavenderTownLittleGirlText`, `_LavenderTownLittleGirlDoYouBelieveInGhostsText` and indicator panels.
- [PokemonTower7F.asm](maps/PokemonTower7F.md) — `PokemonTower7FEndBattleScript`, `PokemonTower7FNPCCoordMovementTable`, `PokemonTower7FMrFujiText`, `_PokemonTower7FMrFujiRescueText`. The teams come from `data/trainers/parties.asm`, `RocketData` 19 to 21.
- [MrFujisHouse.asm](maps/MrFujisHouse.md) — `MrFujisHouseMrFujiText`, `_MrFujisHouseMrFujiPokeFluteNoRoomText`, `_MrFujisHouseMrFujiReceivedPokeFluteText` and volunteer variants.
- Placement after `data/maps/<zone>/map.json` of pokefirered for `LavenderTown`, `PokemonTower_7F` and `LavenderTown_VolunteerPokemonHouse`. The inhabitants are fixed. The shelter takes into account the chairs and table of the Gen V plan.
- The [Lua test](../mods/kanto/tests/tower_fuji.lua) simulates both responses, defeat, grunt exits, reloading, refused transfer, a full bag and single donation. Eidos captures use a temporary profile, separate starting points and a Mewtwo test for duels.
