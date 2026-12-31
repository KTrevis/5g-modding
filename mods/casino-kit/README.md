# Casino Kit

Declare `casino-kit` and load its [Shop Kit](../shop-kit/README.md) dependency first. All three factories run in the campaign VM. They register no NPC, map callback or save namespace.

1. Build the [rules](rules.lua) with `require("mods.casino-kit.rules")(strips, pictureNames)`. Supply three names and two groups of three reels, `normal` and `bonus`. Each reel has 21 entries. The normal symbol IDs run from 0 to 5. The bonus strips use IDs through 33. The rules implement five lines, free replays, picture rounds and assisted stops.
2. Build the [renderer](screen.lua) with `require("mods.casino-kit.screen")(rules, panel, tiles, painter, labels)`. Supply the cabinet palette and indexed sprites in the [importer's format](../../assets/casino/README.md). The three labels describe the idle cabinet and its two boost modes. You may instead supply your own 384 × 216 indexed screen factory.
3. Build the [machine](slots.lua) with `require("mods.casino-kit.slots")(config)`. The [Kanto adapter](../kanto/systems/casino/slots.lua) shows the sound IDs, music, price, quick-buy pack, retry handler and shared currency wallet. Use `machine.buy(count)` for the cashier and call `machine.play()` from a yieldable scene in the configured zone.

Pass a Shop Kit wallet as `config.wallet`. The cashier and in-game purchase prompt use the same verified exchange from game money. A spin deducts the stake when it starts and credits the award when the third reel stops. Leaving clears the bonus and restores the previous music if the player is still in that zone. Each machine has independent configuration. Kanto retains its Coin Case check, prize exchange, assets and the existing `casinoCoins` and `casinoWelcome` fields.

Run the standalone checks from the repository root with Lua 5.4.

```sh
lua mods/casino-kit/tests/machine.lua
lua mods/kanto/tests/slot_rules.lua
lua mods/kanto/tests/casino.lua
```
