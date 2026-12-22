# Lavender Town · Lavender Town

## First visit

- Since [Rock Tunnel](rock-tunnel.md)At the shelter, Mr. Fuji's absence alters the dialogues of the `scripts/MrFujisHouse.asm`. English in `text/MrFujisHouse.asm` → [`_MrFujisHouseSuperNerdMrFujiIsntHereText`](maps/MrFujisHouse.md#mrfujishousesupernerdmrfujiisntheretext).
- The rival can be faced **before** the detour by [Celadon City](celadon.md). In `scripts/PokemonTower2F.asm`, two positions of approach change his exit. A defeat allows a new attempt. The victory sets `EVENT_BEAT_POKEMON_TOWER_RIVAL`.
- Teams 4 to 6 of `Rival2Data` in `data/trainers/parties.asm` include Pidgeotto 25, Kadabra 20 and the advanced starter of the rival at level 25. With Wartortle, he has Growlithe and Exeggcute. With Ivysaur, Gyarados and Growlithe. With Charmeleon, Exeggcite and Gyarado's. Both partners are respectively at levels 23 and 22.
- English in `text/PokemonTower2F.asm` → [`_PokemonTower2FRivalWhatBringsYouHereText`](maps/PokemonTower2F.md#pokemontower2frivalwhatbringsyouheretext), [`_PokemonTower2FRivalHowsYourDexText`](maps/PokemonTower2F.md#pokemontower2frivalhowsyourdextext).

## Pokémon Tower

The numbers below follow the names of the Gen I maps. The ground floor corresponds to 1F.

| Level | Reference behaviour |
| --- | --- |
| 3F–4F | The exorcists are trainers. `IsGhostBattle` in `engine/battle/core.asm`. The game checks the Scope in the Bag. |
| 5F | In `scripts/PokemonTower5F.asm`, the four tiles of the purified area treat the team at the entrance and suspend the encounters. `EVENT_IN_PURIFIED_ZONE`. |
| 6F | `scripts/PokemonTower6F.asm` triggers `RESTLESS_SOUL` The Scope reveals Marowak. The capture is forbidden in the `engine/items/item_effects.asm`. In case of an ordinary leak, the player retreats. After the victory, `EVENT_BEAT_GHOST_MAROWAK` Free the way. |
| 7F | In `scripts/PokemonTower7F.asm`, each of the three defeated grunts pronounces his last text, walks and then disappears. We still have to talk to Mr. Fuji. |

**Special case Gen I** — `PokemonTower6FMarowakBattleScript` tests the result of the fight. `ItemUsePokeDoll` leaves the fight by a different way than the ordinary leak. Check separately this bypass of the Scope before deciding whether to keep it.

**English** — `text/PokemonTower6F.asm` → [`_PokemonTower6FGhostWasCubonesMotherText`](maps/PokemonTower6F.md#pokemontower6fghostwascubonesmothertext). In `text/PokemonTower7F.asm` → [`_PokemonTower7FMrFujiRescueText`](maps/PokemonTower7F.md#pokemontower7fmrfujirescuetext).

## Rescue and flute

1. `PokemonTower7FMrFujiText` sets `EVENT_RESCUED_MR_FUJI` and `EVENT_RESCUED_MR_FUJI_2`. Mr. Fuji reappears at the shelter. Objects `TOGGLE_SAFFRON_CITY_E` and `TOGGLE_SAFFRON_CITY_F` move the guard in front of [Silph](saffron.md). The player returns to the shelter.
2. Talk to Mr. Fuji again. `scripts/MrFujisHouse.asm` pose `EVENT_GOT_POKE_FLUTE` Only after the successful donation. A full bag does not remove any effect from the rescue. `text/MrFujisHouse.asm` → [`_MrFujisHouseMrFujiPokeFluteNoRoomText`](maps/MrFujisHouse.md#mrfujishousemrfujipokeflutenoroomtext), [`_MrFujisHouseMrFujiReceivedPokeFluteText`](maps/MrFujisHouse.md#mrfujishousemrfujireceivedpokeflutetext).
3. The flute makes it possible to awaken the two Snorlax of the [Routes 12 and 16](routes-12-18.md). Each block its own road. The entrance to Saffron City remains subject to [post guards](passages.md).

**Controls Gen V** — The [Project](../maps/README.md) places the Tower in 502–508 and the refuge in 498. Check the return after beating the rival without Scope, the care at each new entrance on the carpet, the defeat in front of the staircase and the reloading after each grunt. Test the Silph's guard between the rescue and reception of the flute.

## Sixth Wave in Eidos

- The [entry and the rival](tower-entrance.md), [Exorcists and Care](tower-floors.md) and [Rescue](tower-fuji.md) have their own modules. The English texts have been adapted for the mod.
- [Scope module](../mods/kanto/tower_scope.lua) checks the presence of object 639 in the Bag. The flag of the den is not enough. From 3F to 7F, the first five steps after arrival are safe. Probabilities and levels are adapted to the mod maps. Scripted encounters use Eidos' wild fights and do not consult the Remousse. On the four purified tiles, no encounters start.
- Without Scope, a menu simulates the encounter. The Pokémon refuses to fight, the player cannot aim and the escape finishes the scene. No unknown Pokémon joins the Pokédex. With the Scope, the player can meet Gastly, Spectrum and Cubone. The script gives priority to trainers and the stairman.
- In 507, arriving in (11, 18) triggers the scene. Without Scope or after a leak, the player retreats in (11, 17). The fight against Marowak level 30 blocks the capture by `catch.attempt`. Only the win sets `beatGhostMarowak` and opens the tile (12, 18) towards 7F. No bypass by the Poké Doll.
- If a loss to the 2F to 7F floors brings the player back to Black's house, the mod waits for the end of the native scene before joining the Lavender Town Centre. The other recovery points remain unchanged.
- In Saffron City, the guard leaves (32, 48) for (33, 48) as soon as the rescue occurs. The door in (32, 47) becomes accessible without the flute. The Poké Flute is a duplicate of the Flute Azur (455) with the new ID 644.
- [Scope tests](../mods/kanto/tests/tower_scope.lua) — Bag, capture, leak, duel results, persistence, guard and carpet. Eidos captures use temporary copies, separate departures and accelerated fighting. The draw of both ordinary encounters is forced for the video. Leak and refusal of capture are verified in Lua only.

## Gen I reference sheets

[LavenderCuboneHouse](maps/LavenderCuboneHouse.md) · [LavenderMart](maps/LavenderMart.md) · [LavenderPokecenter](maps/LavenderPokecenter.md) · [LavenderTown](maps/LavenderTown.md) · [MrFujisHouse](maps/MrFujisHouse.md) · [NameRatersHouse](maps/NameRatersHouse.md) · [PokemonTower1F](maps/PokemonTower1F.md) · [PokemonTower2F](maps/PokemonTower2F.md) · [PokemonTower3F](maps/PokemonTower3F.md) · [PokemonTower4F](maps/PokemonTower4F.md) · [PokemonTower5F](maps/PokemonTower5F.md) · [PokemonTower6F](maps/PokemonTower6F.md) · [PokemonTower7F](maps/PokemonTower7F.md)
