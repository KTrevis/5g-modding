# Shop Kit

Declare `shop-kit`. Build a shop with `local Shop = require("mods.shop-kit.shop")(Q)`. The adapter supplies `choose` for field menus, `say` for counter responses and optionally `catalog` for the native Poké Mart. Direct purchases also work with an empty adapter.

```lua
local Shop = require("mods.shop-kit.shop")(Q)
local clerk = Shop.counter {
    prompt = "Choose a bundle.",
    offers = {{item=17, label="Potion", price=550, count=2}},
    success = "Here you go!", funds = "You need more money.", failed = "Check your Bag.",
}
actors.onTalk(npc, clerk)
```

- `Shop.open(prompt, offers, wallet?)` returns the purchased index or nil and a reason. The standard wallet uses the native catalog for up to 40 single-item offers priced 1..99,999. It reports the first increased stack in catalog order. Other offers use the field menu. The price covers the entire bundle.
- `Shop.buy(offer, wallet?)` buys one bundle without a menu. It returns success or false and a reason. With no wallet, payment uses game money. A custom wallet implements `balance()` and `set(value)`. Both run synchronously. A setter returns true on success and must allow restoration of the previous balance. The kit verifies payment, refunds a refused delivery and raises an error if it cannot verify the refund.
- `Shop.buy({item=17, price=2}, Shop.items(23))` exchanges two units of item 23 for one unit of item 17. On success, set any unique purchase flag before displaying dialogue.
- `Q.shop(prompt, offers)` requires [shop registration](../../eidos/docs/lua-quests.md#register-scenario-services) before loading quests. Native `Q.openShop()` and other dialogues work without it.

See [Celadon](../kanto/zones/celadon/celadon.lua), [Indigo Plateau](../kanto/zones/league/plateau.lua), [the public types](api.luals) and [the isolated test](tests/counter.lua).

## Transactions and currencies

`require("mods.shop-kit.economy")` works without a scene or a menu. The wallet `Economy.money` reads the game's money. `Economy.items(id)` reads an inventory stack. `Economy.currency(state, key, limit?)` binds a nonnegative integer to a campaign save field. Declare the key in the save schema. The optional limit rejects an excessive credit instead of truncating it.

```lua
local Economy = require("mods.shop-kit.economy")
local tokens = Economy.currency(Q.data, "tokens", 9999)
local bought, why = Economy.exchange(Economy.money, 1000, tokens, 50)
local destination, reason = Economy.transaction(tokens, 20, function()
    return Mod.Game.GivePokemon(129, 5)
end)
```

`Economy.credit(wallet, amount)` verifies the resulting balance. `Economy.exchange(source, price, destination, amount)` requires distinct balances. It refunds the source if the destination refuses the credit. Use `Economy.transaction(wallet, price, deliver)` for a synchronous grant. The full price is reserved before delivery. A truthy result commits and is returned unchanged. False, nil, an exception or an unexpected yield refunds the payment. A failed restore raises an error.

Keep the delivery to a single operation. The kit can restore the currency, but it cannot undo arbitrary side effects inside the callback. Return success immediately after granting the item or Pokémon. Do any dialogue, animation and save-flag updates after success. Both wallet methods must be synchronous and the balance reader must be reliable.

See [the Magikarp seller](../kanto/zones/moon/moon.lua), [the shared casino wallet](../kanto/systems/services/wallet.lua) and [the isolated tests](tests/economy.lua).
