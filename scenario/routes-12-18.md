# To Fuchsia City · Roads 12 to 18

## Two independent Snorlaxes

The Poké Flute obtained from Mr. Fuji serves on both roads. In `engine/items/item_effects.asm`, `ItemUsePokeFlute` selects the nearby Snorlax. Each road has its own state.

| Road | Request for combat | Meeting completed | English text |
| --- | --- | --- | --- |
| 12 | `EVENT_FIGHT_ROUTE12_SNORLAX` | `EVENT_BEAT_ROUTE12_SNORLAX` | `text/Route12.asm` → [`_Route12SnorlaxWokeUpText`](maps/Route12.md#route12snorlaxwokeuptext) |
| 16 | `EVENT_FIGHT_ROUTE16_SNORLAX` | `EVENT_BEAT_ROUTE16_SNORLAX` | `text/Route16.asm` → [`_Route16SnorlaxWokeUpText`](maps/Route16.md#route16snorlaxwokeuptext) |

In `scripts/Route12.asm` and `scripts/Route16.asm`, the script hides the sprite before level 30 combat. The return after capture avoids the starting message. The defeat path resets the script before setting the end state. Separately check the visibility of the sprite after defeat and after leakage.

### Eighth wave in Eidos

- [Awakening](../mods/kanto/fuchsia.lua) on Route 12 in (268, 258) and on Route 16 in (53, 203). On the pontoon, Snorlax occupies columns 268 and 269 and rows 257 and 258. The four tiles trigger the same interaction and are released together. On Route 16, the bushes limit the passage to a tile. Without the flute, without team or in case of refusal, the passage remains closed.
- On confirmation, the camera focuses on Snorlax during the [HeartGold radio Poké Flute](music/README.md#poké-flute). Snorlax turns toward the player and cries before the level 30 encounter. The script restores the route music for the return from battle.
- Route 12 uses the same [battle camera](../eidos/engine/world/battle_spots.tsv) for wild encounters, Snorlax and Trainers. The view looks north from the pier at (269, 263), clear of the tall grass and signs.
- Snorlax stays visible until the battle transition covers the field. Winning, catching Snorlax or fleeing opens only the current road. After a defeat, the return to the map restores Snorlax. Both states persist separately. The flute remains in the Bag.
- [Lua tests](../mods/kanto/tests/fuchsia.lua) of the exits and reloading. In the [Route 12](../build-atlas/refonte/snorlax/route-12.mp4) and [Route 16](../build-atlas/refonte/snorlax/route-16.mp4) test recordings, the player wakes Snorlax and flees. Each disposable save starts with a level 75 partner and the Poké Flute.
- Details of the course by [pontoons](docks.md) or [Cyclable Track](cycling-road.md).

## Gatehouse views

- The [mounted binoculars](../mods/kanto/lookout.lua) render the outdoor maps in real time using the current season and time of day. The camera pans over the terrain. Water uses the map’s own animation. The Route 15 sighting plays Articuno’s cry. The player stays on the same tile. Seeing a Pokémon here does not add a Pokédex entry.
- In gatehouse 523, the [Route 11 binoculars](detour.md) overlook Route 12 and Diglett's Cave. The binoculars in 715 show an angler and Pokémon Tower. The binoculars in 717 show a blue bird and an island.
- The [Cycling Road](cycling-road.md) binoculars show Celadon Department Store and Cycling Road in 718, then Pallet Town and swimmers in 720.
- The script places local sprites over the view. Remote NPC scripts and triggers stay inactive. Hosts without GPU support show the caption alone.
- Run `lua mods/kanto/tests/lookout.lua` to check the eleven views, including the two states of Route 12, and the controls for closing the screen.

## East by the pontoons

- Join Route 12 from Lavender Town or Route 11. The post office offers the TM39 (`scripts/Route12Gate2F.asm`). The fisherman's house offers the Mega Canne (`scripts/Route12SuperRodHouse.asm`).
- After Snorlax, follow the pontoons and then Routes 13, 14 and 15 until [Fuchsia City](fuchsia.md). Road fighting is independent of the western route. See `scripts/Route13.asm`, `scripts/Route14.asm` and `scripts/Route15.asm`.
- Upstairs of the Highway 15 post, the assistant checks 50 species owned for the Multi Exp. `scripts/Route15Gate2F.asm` laying `EVENT_GOT_EXP_ALL` after distribution.

## West by the Cyclable Track

- From Celadon City, distinguish the accessible northern branch with Cut and the south runway. The house to the north offers Fly, `EVENT_GOT_HM02` in `scripts/Route16FlyHouse.asm`. See `text/Route16FlyHouse.asm` → [`_Route16FlyHouseBrunetteGirlReceivedHM02Text`](maps/Route16FlyHouse.md#route16flyhousebrunettegirlreceivedhm02text). Without combat, Fly requires the Lightning Badge according to `engine/menus/start_sub_menus.asm`.
- Free the passage of Route 16. Routes 16 and 18 stations control the bicycle with `Route16Gate1FIsBicycleInBagScript` in `scripts/Route16Gate1F.asm` and `scripts/Route18Gate1F.asm`. Descend Route 17 and then reach Fuchsia City to the east. Runway fighting is in `scripts/Route17.asm`.

## Gen V checks

Compare the [access to Route 16](../maps/docs/route-16.md) and [Route 18 post](../maps/docs/route-18.md). Test each trip leaving the other Snorlax intact. Check both directions without bicycle, the exit of the bike mode, the independent access to Fly and the threshold of the Multi Exp to 49 and then 50 species.

## Gen I reference sheets

[Route12](maps/Route12.md) · [Route12Gate1F](maps/Route12Gate1F.md) · [Route12Gate2F](maps/Route12Gate2F.md) · [Route12SuperRodHouse](maps/Route12SuperRodHouse.md) · [Route13](maps/Route13.md) · [Route14](maps/Route14.md) · [Route15](maps/Route15.md) · [Route15Gate1F](maps/Route15Gate1F.md) · [Route15Gate2F](maps/Route15Gate2F.md) · [Route16](maps/Route16.md) · [Route16FlyHouse](maps/Route16FlyHouse.md) · [Route16Gate1F](maps/Route16Gate1F.md) · [Route16Gate2F](maps/Route16Gate2F.md) · [Route17](maps/Route17.md) · [Route18](maps/Route18.md) · [Route18Gate1F](maps/Route18Gate1F.md) · [Route18Gate2F](maps/Route18Gate2F.md)
