# Fuchsia City · Fuchsia City

The [two routes](routes-12-18.md) converge here. The Gym and the Safari Zone can be visited in both orders.

## Eighth wave in Eidos

- [City and gym](../mods/kanto/fuchsia.lua). The signs of the zoo describe the residents. The choice of Fossile Dome at Mt. Moon makes Amonita appear, that of Fossil Nautile makes Kabuto appear. Without choice, the panel announces a future exhibition. Signs use text without opening the Pokédex sheet. Two side tiles welcome sprites near the water.
- In [pond house](maps/FuchsiaGoodRodHouse.md), the fisherman proposes the Super Cane. A refusal or a full bag allows a new attempt. The gift is unique.
- In [Gym](maps/FuchsiaGym.md), follow the right, cross the row from the bottom, go down to (11, 11) and reach the carpet from the left. [Kenon test](../kenon/core/src/bin/kenon-map/main.rs) runs this route with the eight characters in place. The jugglers and Domptors use Clown and Ranger's Gen V appearances. The third juggler's range stops on the wall, three tiles.
- The six wins remain, a victory over Koga disables the remaining challenges. The distribution of the Soul Badge (index 4) and then the TM06 takes over without a second duel in case of failure. The [Lua tests](../mods/kanto/tests/fuchsia.lua) cover these recoveries.
- [Field capacity](../mods/kanto/field_moves.lua). During the controls displayed by Eidos, Fly, Surf and Strength respectively require the Lightning, Soul and Prism badges as well as the corresponding CS. The control does not give any capacity to the Pokémon. The [field capabilities](field-moves.md) describe the destinations of Fly and the Surf controls.
- [Safari Zone and Guardian](safari.md). The office and the houses take over the roles of the reference sheets in the available interiors. The English dialogues are adapted to the plan and the engine.

## Safari Zone

1. In `scripts/SafariZoneGate.asm`, the goalkeeper proposes the entry for 500. A refusal or insufficient balance returns the player to the exit. After payment, the script arm `EVENT_IN_SAFARI_ZONE`, assigns 30 Safari Balls and initializes `wSafariSteps` to 502. Measure the steps forced to the door before transposing this meter.
2. To reach the west on foot, travel the center, the east and then the north. In `data/maps/objects/SafariZoneWest.asm`, the Dent of Or (`GOLD_TEETH`) is on the ground and the Secret House is a separate passage.
3. In `scripts/SafariZoneSecretHouse.asm`, the distribution of valid Surf `EVENT_GOT_HM03`. See `text/SafariZoneSecretHouse.asm` → [`_SafariZoneSecretHouseFishingGuruReceivedHM03Text`](maps/SafariZoneSecretHouse.md#safarizonesecrethousefishinggurureceivedhm03text). A full bag allows you to return.
4. Distinguish a voluntary exit attempt from the end of the game reported by `EVENT_SAFARI_GAME_OVER`. The findings and rewards already obtained remain acquired.

## Custodian and gym

- Make the Gold Teeth in `scripts/WardensHouse.asm`. `EVENT_GAVE_GOLD_TEETH` memorizes the removal of the object. `EVENT_GOT_HM04` indicates that Strength has been distributed. The goaltender can resume in the second step. See `text/WardensHouse.asm` → [`_WardensHouseWardenReceivedHM04Text`](maps/WardensHouse.md#wardenshousewardenreceivedhm04text).
- Cross the invisible walls of the Gym. In `data/trainers/parties.asm`, `KogaData` contains Smogo 37, Grotadmorv 39, Smogo37 and Smogo 43. `scripts/FuchsiaGym.asm` Distinguishes victory (`EVENT_BEAT_KOGA`) of the distribution of TM06 (`EVENT_GOT_TM06`) See `text/FuchsiaGym.asm` → [`_FuchsiaGymKogaReceivedSoulBadgeText`](maps/FuchsiaGym.md#fuchsiagymkogareceivedsoulbadgetext).
- In `engine/menus/start_sub_menus.asm`, Surf requires the Soul Badge and Strength the Prism Badge. Having a HM is not enough. With Surf, the [Route 21](cinnabar-island.md) avoids the [Seafoam Islands](seafoam-islands.md).
- Optional detour at the fisherman for the Super Canne in `scripts/FuchsiaGoodRodHouse.asm`.

## Gen V checks

Check the [porte](../maps/plans/fuchsia-gate.json), [Sector West](../maps/plans/safari-west.json) and [guardian's house](../maps/plans/fuchsia-warden.json). Test 499 then 500, the last Ball, the last step and a second entrance. Recover Surf and the Gold Teeth on two different visits. Check each capacity before and after its badge.

## Gen I reference sheets

[FuchsiaBillsGrandpasHouse](maps/FuchsiaBillsGrandpasHouse.md) · [FuchsiaCity](maps/FuchsiaCity.md) · [FuchsiaGoodRodHouse](maps/FuchsiaGoodRodHouse.md) · [FuchsiaGym](maps/FuchsiaGym.md) · [FuchsiaMart](maps/FuchsiaMart.md) · [FuchsiaMeetingRoom](maps/FuchsiaMeetingRoom.md) · [FuchsiaPokecenter](maps/FuchsiaPokecenter.md) · [SafariZoneCenter](maps/SafariZoneCenter.md) · [SafariZoneCenterRestHouse](maps/SafariZoneCenterReastHouse.md) · [SafariZoneEast](maps/SafariZoneEast.md) · [SafariZoneEastRestHouse](maps/SafariZoneEastReastHouse.md) · [SafariZoneGate](maps/SafariZoneGate.md) · [SafariZoneNorth](maps/SafariZoneNorth.md) · [SafariZoneNorthRestHouse](maps/SafariZoneNorthReastHouse.md) · [SafariZoneSecretHouse](maps/SafariZoneSecretHouse.md) · [SafariZoneWest](maps/SafariZoneWeast.md) · [SafariZoneWestRestHouse](maps/SafariZoneWeastReastHouse.md) · [WardensHouse](maps/WardensHouse.md)
