# Trainer Kit

Declare `trainer-kit`, `actors`, `scenario-kit` and `battle-kit` as campaign dependencies. [Register patrol and combat](../../eidos/docs/lua-quests.md#register-scenario-services) before loading Trainer Kit. Register each trainer ID as a boolean in the campaign's save schema. Load the placements before `Q.register()`.

```lua
local Trainer = require("mods.trainer-kit.trainer")({})
Trainer.place {
    id = "lin", zone = 61, sprite = 11, x = 9, z = 5, dir = 2, sight = 3,
    name = "Lin", class = 3, party = {{21,14,51,64}, {10,7,19,33}},
    before = "Ready?", defeat = "Well played!", after = "Let's train again.",
}
```

A party row contains the species, level, ability ID and one to four moves. The kit registers a temporary native record once per ID. The active battle supplies the exact ability and moves. Use `ai` (0..7) and `moneyRate` (0..255) to override the class defaults. Use `intro` when another native class holds the versus screen and music. The game pays prize money.

- A zero or omitted `sight` enables manual challenges only. A positive value also watches the facing lane. The actor checks visibility and approaches before a fight. Set `stationary = true` only for an unobstructed lane where the actor should stay in place.
- To make trainers look around, pass `looks = {lin = {dirs={1,2}, sight=2}}` to the builder. Directions are 0 up, 1 down, 2 left and 3 right. The trainer turns every 32 to 128 field ticks and only notices the player in its current direction. Turning can reveal a player who stands still. Running within range draws attention. Walking and cycling do not. Set `spin = true` to follow the list in order every 48 ticks.
- A look can also move the trainer. `walk = "R3 D2 L3 U2"` repeats a round that ends at the post. `area = {".o.", "oHo"}` wanders on the marked tiles around the post `H`. A blocked trainer turns back after three attempts. Every look sends the trainer back to its post after an automatic battle. Choose tiles that leave a way past. Kanto checks its own with [trainer_routes.py](../../maps/trainer_routes.py).
- The optional `onSight(sprite, class)` hook runs before an automatic approach, including stationary challenges. Return a cleanup function to run after the challenge or an interrupted approach. Native NPCs pass their class when no sprite is supplied. For custom challenges, pass the sprite after `stationary` in `Trainer.watch`.
- Use `npc = Q.map(zone):npc(index)` in place of a spawned sprite and coordinates to bind an existing NPC. An optional `lane` filters steps by column for vertical sight or row for horizontal sight. Direct conversation turns the speaker and restores the original pose.
- Set `double = true` for one opposing trainer with at least two Pokémon. The player needs two conscious non-egg party members. The default is a single battle.
- A win sets the declared boolean. A first-win `reward` stays pending until its receipt is recorded. `onVictory(rematch)` runs after each win. A loss or draw calls `onDefeat()` or the default whiteout handler. Use `fieldText = true` to deliver the defeat line on the field.
- Automatic challenges stop after victory. A later conversation can start a rematch when `rematch()` returns true. Supply `rematchParty` to use a separate roster. The optional `leader` save key retires the trainer when set. `when()` controls presence.

Story scripts can call `Trainer.watch` with a custom challenge or `Trainer.fight(npc, name, class, party, profile)` inside an active scene. A profile with an ID creates a custom record. An omitted ID or `native = true` calls the campaign's `resolve` callback. Use `Game.CopyTrainer` to keep a special introduction and give the duel its own record and speech. [Kanto](../kanto/systems/trainers/trainer.lua) supplies its own row selection, class defaults and placement hooks.

See [the public types](api.luals) and [the standalone test](tests/trainer.lua) and the [look-around](tests/looks.lua) and [walking](tests/walks.lua) tests.

## Pending first-win rewards

Declare a second boolean, for example `linPaid`, in the same save schema as the victory. Configure the placement with these fields.

```lua
rewardFlag = "linPaid",
reward = function()
    return Q.player:receiveItem(17)
end,
onPending = function() Q.say("Make room in your Bag and talk to me again.") end,
onReward = function() Q.reward(17, "Potion", "A gift from Lin") end,
```

The win is recorded before dialogue. A missing receipt takes priority over rematches on the next conversation, even after reloading the save. The grant runs synchronously. Returning false or nil, throwing an error or yielding before commitment leaves the grant pending. Returning true records delivery. A committed grant is never called again, including after an interrupted presentation.

For a custom operation with additional fallible steps, accept `commit` as the grant's argument. Call `commit()` immediately after the irreversible change. A callback that mutates state and then fails before recording success must be idempotent on retry. Split multi-item grants into operations with independent receipts, or use one atomic inventory operation. Keep dialogue, movement and reward cards in `onReward` or `onPending`. The receipt covers delivery, so an interrupted animation does not replay.

See [the interruption and recovery test](tests/claims.lua).
