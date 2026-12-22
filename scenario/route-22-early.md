# Route 22 · First optional duel

## Availability window

- In `scripts/OaksLab.asm`, `OaksLabRivalLeavesWithPokedexScript` activates `EVENT_1ST_ROUTE22_RIVAL_BATTLE` and `EVENT_ROUTE22_RIVAL_WANTS_BATTLE` after [Delivery](pallet-town.md#delivery).
- In `scripts/Route22.asm`, `Route22DefaultScript` The entry point determines the exit of the rival. The team depends on the starter of the laboratory. See `data/trainers/parties.asm` → `Rival1Data`, Pidgey level 9 then start level 8.
- A defeat resets the script without validating the duel. A win poses `EVENT_BEAT_ROUTE22_RIVAL_1ST_BATTLE`. Upon release, the rival disappears and both activation states are erased.
- Even if the player ignores this duel, [Brock](pewter.md) permanently closes this first window. The end-of-game duel depends on `EVENT_2ND_ROUTE22_RIVAL_BATTLE`.

## Impact on the laboratory

In `scripts/OaksLab.asm`, `OaksLabOak1Text` can offer five Poké Balls after this win if the player has recorded less than two species obtained and does not wear any ordinary Poké ball. The script tests and poses `EVENT_GOT_POKEBALLS_FROM_OAK` before the donation. Check the Bag full and the subsequent return to the laboratory.

- **English** — `text/Route22.asm` → [`_Route22RivalBeforeBattleText1`](maps/Route22.md#route22rivalbeforebattletext1), [`_Route22RivalAfterBattleText1`](maps/Route22.md#route22rivalafterbattletext1).
- **Mod Gen V** — The [Route 22](route-22.md) is connected. Upon return to the laboratory, Oak offers five Poké Balls in one operation. Field `oakBalls` is recorded after successful completion to allow a new trial if the Bag is full. The evaluation uses the species obtained, without counting the species seen.

## Gen I reference sheets

[Route22](maps/Route22.md)
