# Viridian City · Viridian City

## Shop

- **Gen I** — In `scripts/ViridianMart.asm`, `ViridianMartDefaultScript` calls the player and moves him from two tiles up and one to the left. The engine reads the list of directions in the opposite direction (`home/overworld.asm`, lines 1844–55). `ViridianMartOaksParcelScript` waits for the end of the movement, gives the parcel and sets up `EVENT_GOT_OAKS_PARCEL`. The script then goes to the inactive state.
- **English Dialogue** — See `text/ViridianMart.asm`, labels [`_ViridianMartClerkYouCameFromPalletTownText`](maps/ViridianMart.md#viridianmartclerkyoucamefrompallettowntext), [`_ViridianMartClerkParcelQuestText`](maps/ViridianMart.md#viridianmartclerkparcelquesttext) and [`_ViridianMartClerkSayHiToOakText`](maps/ViridianMart.md#viridianmartclerksayhitooaktext).
- **After delivery** — `ViridianMartCheckParcelDeliveredScript` selects the second dialogue table according to `EVENT_OAK_GOT_PARCEL`. Receiving the parcel alone is not enough. See [the laboratory](pallet-town.md#delivery).
- **Placement** — Compare `data/maps/objects/ViridianMart.asm` and `data/maps/ViridianCity_Mart/map.json`. After the first rival duel, the [Gen V quest](../mods/kanto/parcel.lua) starts when the player enters the Pokémon Center (zone 439). The clerk calls out at the door. The player walks to (9, 16) before the clerk hands over Oak’s Parcel. If the Bag is full, make room and re-enter the Center.
- **Tests** — [Parcel tests](../mods/kanto/tests/parcel.lua) cover entry before and after the duel, a full Bag, retry, save reload and repeat visits before and after delivery.

## North passage

- **Gen I** — In `scripts/ViridianCity.asm`, `ViridianCityCheckGotPokedexScript` pushes the player back into (19, 9) without `EVENT_GOT_POKEDEX`. These coordinates are specific to Gen I. The dialogue of the girl also changes.
- **English Dialogue** — `text/ViridianCity.asm` → [`_ViridianCityOldManSleepyPrivatePropertyText`](maps/ViridianCity.md#viridiancityoldmansleepyprivatepropertytext).
- **To be checked** — Compare the passage and the two states of the old man before and after the Pokédex, even if the player does not own the Card.
- The [FireRed and LeafGreen map](https://github.com/pret/pokefirered/blob/master/data/maps/ViridianCity/map.json#L135-L162) places a Potion immediately west of a Cut tree. In zone 434, face west from (42, 164) to cut the tree at (41, 164). Step west to collect the Potion at (40, 164). The game saves each action separately.

## Demonstration and bifurcation

- In `scripts/ViridianCity.asm`, `ViridianCityOldManText` offers a choice. The second answer launches a catch demonstration against Weedle Level 5. The first one retains the player's control. The demonstration remains optional.
- See `text/ViridianCity.asm` → [`_ViridianCityOldManHadMyCoffeeNowText`](maps/ViridianCity.md#viridiancityoldmanhadmycoffeenowtext). In `scripts/ViridianCity.asm`, `ViridianCityOldManStartCatchTrainingScript` selects `BATTLE_TYPE_OLD_MAN` and Weedle.
- After parcel delivery, speak to the man at (42, 163) in zone 434. Answer No. The [scene](../mods/kanto/viridian.lua) uses the native capture demonstration with a direct throw. The old man stays in the battle scene. No partner enters and the Bag stays closed. The demo has its own ball and party.
- The [supplied HGSS sheet](sprites/hgss/overworld/sprites/21-elderly-man.png) extracted by Dragoon contains field poses only. The new head and green jacket match Black's field NPC 69. [Texture 49](../mods/kanto/a/0/7/3/49) and [palette 55](../mods/kanto/a/0/7/3/55) use the player's male throw rig in a separate skin slot. The player’s files are unchanged.
- [Scene tests](../mods/kanto/tests/viridian.lua) cover skipping, repeating and a rejected lesson. In Eidos, talk from (42, 164) facing north. Check that the old man throws once and returns to idle. His hand must stay out of view during the shakes and capture message. After returning to the field, check the party, Poké Ball count and Weedle's caught flag.
- After the Pokédex, the player can search for [West rival](route-22-early.md) before continuing north towards [Pewter City](pewter.md).

## Gen I reference sheets

[ViridianCity](maps/ViridianCity.md) · [ViridianMart](maps/ViridianMart.md) · [ViridianNicknameHouse](maps/ViridianNicknameHouse.md) · [ViridianPokecenter](maps/ViridianPokecenter.md) · [ViridianSchoolHouse](maps/ViridianSchoolHouse.md)
