# Roads 5 to 8 · Subterrain and guard

## Two independent routes

| Start | Travel without authorization | Gen I output reference |
| --- | --- | --- |
| Cerulean City, south | Route 5 → North–South underground → Route 6 → [Vermilion](vermilion.md) | `data/maps/objects/UndergroundPathNorthSouth.asm` |
| [Lavender Town](lavender.md), west | Route 8 → underground east–west → Route 7 → [Celadon City](celadon.md) | `data/maps/objects/UndergroundPathWestEast.asm` |

- The trainers of Routes 6 and 8 have their own states in `scripts/Route6.asm` and `scripts/Route8.asm`. Their defeat does not unlock any positions.
- On Route 5, Pension accepts a Pokémon if the player keeps at least one. Upon withdrawal, check the place on the team and the payment. `scripts/Daycare.asm` and `text/Daycare.asm` → [`_DaycareGentlemanOweMoneyText`](maps/Daycare.md#daycaregentlemanowemoneytext).
- At the entrance to the underground side Route 5, `scripts/UndergroundPathRoute5.asm` proposes the optional exchange `TRADE_FOR_SPOT`.

## Only one drink for the four posts

1. In `scripts/Route5Gate.asm`, `Route5GateDefaultScript` checks the passage on the two supervised tiles. Direct interaction with the guard passes through `SaffronGateGuardText`. Without drink, the guard makes the player back.
2. `engine/events/saffron_guards.asm` → `RemoveGuardDrink` remove the first available drink in order of `data/items/guard_drink_items.asm` — `FRESH_WATER`, `SODA_POP`, `LEMONADE`. The roof of the department store provides it. Gen III tea is not part of this list.
3. The valid post `BIT_GAVE_SAFFRON_GUARDS_DRINK`. The scripts `scripts/Route6Gate.asm`, `scripts/Route7Gate.asm` and `scripts/Route8Gate.asm` consult the same bit. The passage is now free from each road.
4. The rescue of [Mr. Fuji](lavender.md) moves another guard in front of the Silph. These states are independent.

**English** — `text/SaffronGates.asm` → [`_SaffronGateGuardGeeImThirstyText`](maps/SaffronGates.md#saffrongateguardgeeimthirstytext), [`_SaffronGateGuardYouCanGoOnThroughText`](maps/SaffronGates.md#saffrongateguardyoucangoonthroughtext), [`_SaffronGateGuardThanksForTheDrinkText`](maps/SaffronGates.md#saffrongateguardthanksforthedrinktext).

## Wave 3 in Eidos

[scripting passages](../mods/kanto/passages.lua) and [persistent fields](../mods/kanto/passages_fields.lua) use the coordinates of matrix 281 outside. Route 5 starts in (160, 96), Route 6 in (128, 192). English dialogues are specific to the mod.

- **Route 5** — The Pension (472) uses the native guard service. The player chooses a partner, then confirms the repository. The withdrawal costs 100 plus 100 per level won. Eidos checks the identity, the place on the team and the payment during the transfer. The backup of the game keeps the pensioner.
- **Underground** — Signs in (183, 130) and (153, 229) indicate the detour. In the north entrance (700), Lina swaps SPOT for a Nidorans of the same level. Only a valid successful exchange `tradedSpot`. In the corridor (701), examine (14, 5) for a Healing and (16, 48) for a Special +. The [two hidden objects](maps/UndergroundPathNorthSouth.md) remain available if the Bag is full. One inhabitant indicates the direction of the port at the south exit (702).
- **Route 6** — The [six teams](maps/Route6.md) have independent victory indicators. Finn and Mia are waiting for an interaction at the turn. Roy is watching four tiles in front of the grasses. Nico is watching the edge of the pond. Tess and Max are watching three tiles each on the way to Vermilion. A defeat allows us to try again.
- **Saffron City** — The north (471) and east (495) accesses use the exterior exits. The south (710) and west (712) accesses use internal posts. The guard refuses the passage and makes the player back without drink. The successful withdrawal of a single native drink (30, 31 or 32, by increasing ID priority) valid `gaveSaffronDrink`. The other posts apply this permission to the entrance. The Silph coin remains independent.

### Checks

- [Lua tests](../mods/kanto/tests/passages.lua) — Width of each access, priority of drinks, refusal of bag, reloading, failure to deposit and withdraw, refusal of exchange, unique gifts and recovery after defeat.
- Eidos — Separate test starts cover the Pension, SPOT, the signposts, the two hidden objects, the north–south crossing in both directions, the six wins and the four posts. The west crossing uses an already acquired test authorization. The complete route from Route 5 to Route 6 and the level gain at the Pension remain to be verified. [Fifth wave](routes-8-7.md) covers the east–west underground in both directions. The distribution of a bottle purchased at Celedon City was checked at the west post on the same temporary profile.

## Gen I reference sheets

[Daycare](maps/Daycare.md) · [Route5](maps/Route5.md) · [Route5Gate](maps/Route5Gate.md) · [Route6](maps/Route6.md) · [Route6Gate](maps/Route6Gate.md) · [Route7](maps/Route7.md) · [Route7Gate](maps/Route7Gate.md) · [Route8](maps/Route8.md) · [Route8Gate](maps/Route8Gate.md) · [UndergroundPathNorthSouth](maps/UndergroundPathNorthSouth.md) · [UndergroundPathRoute5](maps/UndergroundPathRoute5.md) · [UndergroundPathRoute6](maps/UndergroundPathRoute6.md) · [UndergroundPathRoute7](maps/UndergroundPathRoute7.md) · [UndergroundPathRoute7Copy](maps/UndergroundPathRoute7Copy.md) · [UndergroundPathRoute8](maps/UndergroundPathRoute8.md) · [UndergroundPathWestEast](maps/UndergroundPathWeastEast.md)
