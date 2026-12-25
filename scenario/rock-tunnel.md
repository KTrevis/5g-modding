# Route 11, Diglett's Cave and the Rock Tunnel

The mod resumes this course in three stages. See [the detour from Vermilion](detour.md), [Routes 9 and 10](routes-9-10.md) and [the two levels of the Rock Tunnel](rock-tunnel-crossing.md).

## Turn off for Flash

- East of [Vermilion](vermilion.md), Route 11 joins Route 12. Upstairs of the post, `scripts/Route11Gate2F.asm` checks 30 species owned for the Search'Object. Twins change text according to `EVENT_BEAT_ROUTE12_SNORLAX`. English in `text/Route11Gate2F.asm` → [`_Route11Gate2FOaksAideItemfinderDescriptionText`](maps/Route11Gate2F.md#route11gate2foaksaideitemfinderdescriptiontext).
- From Route 11, the Diglett's Cave leads to the isolated part of Route 2. See `scripts/DiglettsCaveRoute11.asm`, `data/maps/objects/DiglettsCave.asm` and `scripts/DiglettsCaveRoute2.asm`. The crossing does not involve any staged duel.
- Use Cut to join the assistant. In `scripts/Route2Gate.asm`, `Route2GateOaksAideText` asks for 10 species owned. Only the result `OAKS_AIDE_GOT_ITEM` pose `EVENT_GOT_HM05`. English in `text/Route2Gate.asm` → [`_Route2GateOaksAideFlashExplanationText`](maps/Route2Gate.md#route2gateoaksaideflashexplanationtext).
- Both assistants count the species already obtained, including those absent from the team. Rewards are independent.

## Roads 9 and 10

1. East of Cervean City, cross the tree with Cut and cross Route 9 to the northern part of Route 10. Local fighting is `scripts/Route9.asm` and `scripts/Route10.asm`.
2. From the Centre, enter the Rock Tunnel. `scripts/RockTunnel1F.asm` and `scripts/RockTunnelB1F.asm` manage the trainers. Flash illuminates the course. Crossing remains possible in the dark.
3. The south exit joins [Lavender Town](lavender.md). Land permits are in `engine/menus/start_sub_menus.asm` — Cerulean City badge for Cut, Fewter City badge for Flash, Fuchsia City badge for Surf.

## Optional central

- Return to Route 10 North with Surf and follow the river. The Power Plant is optional.
- In `data/maps/objects/PowerPlant.asm`, eight fake capsules trigger six Voltorb level 40 and two Electrode level 43. The five real objects follow another interaction.
- In `scripts/PowerPlant.asm`, `ZapdosTrainerHeader` identifies the fixed level 50 meeting by `EVENT_BEAT_ZAPDOS`. English in `text/PowerPlant.asm` → [`_PowerPlantZapdosBattleText`](maps/PowerPlant.md#powerplantzapdosbattletext).

### Power Plant in Eidos

- The [field 511 script](../mods/kanto/plant.lua) uses the existing plan. The positions and the five rewards are specific to the mod. The real capsules give a Full Restore, a Thunder Stone, a Rare Candy, an Elixir and an Escape Rope. If the Bag refuses the object, the capsule stays on site.
- The real Poké Ball sprite stays on its tile until the field light changes. [Voltorb](../build-atlas/refonte/voltorb/voltorb.mp4) or [Electrode](../build-atlas/refonte/electrode/electrode.mp4) turns toward the player and cries. Black supplies sprites 110, 4197 and 4198 and the sound effects.
- Capture, victory or escape removes that capsule. A draw, loss or rejected launch leaves it available.
- [Zapdos](../build-atlas/refonte/zapdos/zapdos.mp4) waits in the northwest room. The room darkens, two discharges light it up, and the bird cries. Only capture retires Zapdos. [Save tests](../mods/kanto/tests/plant.lua) cover both behaviors and all four approach directions for the capsules.
- The three recordings use disposable saves, a level 100 Zekrom with Rock Slide and a warp to each encounter.
- The Eidos tests start inside with a test team. Both exits take you back to Route 10. The arrival by Surf remains to be checked when the capacity will be accessible.

**Controls Gen V** — Check the thresholds 9/10 and 29/30, a bag full and the return after backup. Test the two senses of [gallery](../maps/plans/digletts-cave-tunnel.json), the scales of [1F](../maps/plans/rock-tunnel.json) and [subsoil](../maps/plans/rock-tunnel-b1f.json). At [Central](../maps/plans/power-plant.json), check the two exits and distinguish capture, K.O., escape and defeat before deciding when to hide the encounter.

## Gen I reference sheets

[DiglettsCave](maps/DiglettsCave.md) · [DiglettsCaveRoute2](maps/DiglettsCaveRoute2.md) · [DiglettsCaveRoute11](maps/DiglettsCaveRoute11.md) · [PowerPlant](maps/PowerPlant.md) · [RockTunnel1F](maps/RockTunnel1F.md) · [RockTunnelB1F](maps/RockTunnelB1F.md) · [RockTunnelPokecenter](maps/RockTunnelPokecenter.md) · [Route9](maps/Route9.md) · [Route10](maps/Route10.md) · [Route11](maps/Route11.md) · [Route11Gate1F](maps/Route11Gate1F.md) · [Route11Gate2F](maps/Route11Gate2F.md)
