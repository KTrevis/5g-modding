# Route 1

- **Optional interaction** — `scripts/Route1.asm` → `Route1Youngster1Text`. The NPC proposes a Potion. This interaction does not condition the [packages](viridian.md#shop).
- **English** — `text/Route1.asm` → [`_Route1Youngster1MartSampleText`](maps/Route1.md#route1youngster1martsampletext), [`_Route1Youngster1GotPotionText`](maps/Route1.md#route1youngster1gotpotiontext), [`_Route1Youngster1AlsoGotPokeballsText`](maps/Route1.md#route1youngster1alsogotpokeballstext).
- **Bag full** — The original game sets `EVENT_GOT_POTION_SAMPLE` before checking the Bag. Kanto sets `route1Potion` only after adding the Potion. A failed transfer leaves the sample available.
- **Presentation** — The merchant stays at (42, 235) because sprite 77 lacks walking frames. The first successful gift shows the Potion and plays the item jingle (1302), matching `sound_get_item_1` in `scripts/Route1.asm`. Further visits give shopping advice. The boy near the ledges still walks horizontally.
- **Tests** — [Merchant simulation](../mods/kanto/tests/viridian.lua) checks a full Bag and a repeat visit after reloading. [Eidos recording](../build-atlas/route-1/potion/potion.mp4) shows the first gift from a test save.

See [Oak's warning and escort](pallet-town.md) and the [Route 1 reference sheet](maps/Route1.md).
