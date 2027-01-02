# Adventure

For trainers, use [Trainer Kit](../trainer-kit/README.md). Each Adventure module loads independently. Declare `adventure` as a dependency. Import only the modules the campaign uses. The encounter picker, checkpoints, rod registry, fishing picker, Safari rules and ticket counters work without Scenario Kit. Field moves, the Repel prompt, step encounters, gift upgrades and Safari battles use `scenario-kit`. Add `battle-kit` to start or attach battles.

- `require("mods.adventure.field_moves")(region, awaitField)` registers a move permission check. The region supplies `contains(zone)` and `permits[move]`, with an optional zero-based `badge` and an optional machine `item`. With that item in the Bag, a party member that can learn the move from a TM or HM can use it without knowing it. A member that learned the move goes first. Use `moves.user(move, slot)` for party selection and `moves.use(mon, slot, name, prompt, onStart)` to play a cut-in. Supply a bounded retry function for the return to the field.
- `require("mods.adventure.repel")()` asks to use another Repel when one wears off. It offers the same kind first, then another kind in the Bag, and stays quiet with none left. It uses `scenario-kit`.
- `require("mods.adventure.encounters")(slots, limits)` draws one species and level from a table with cumulative thresholds. The last threshold is the roll maximum.
- `require("mods.adventure.step_encounters")(spec)` counts eligible steps on one map. Set `minimum` for the grace period and `rate` and `scale` for the chance per step. Entry and a successful roll reset the counter. Return true from `override()` to handle a scripted event before rolling a species. The campaign supplies the tables and `battle(species, level, profile, music, traits)`. The list also reaches search devices; set `known()` to hide it at first.
- `require("mods.adventure.searches")` lets a device such as [NavDex](../navdex/README.md) search encounters that a campaign rolls in Lua. Declare them with `list`, refresh with `publish`, use `rollStep(rate, scale, e)` with the step event to halve the encounter chance during a search and skip the marker tile and start the battle returned by `take(zone)`.
- `require("mods.adventure.safari_visit")(state, stepsField, ballsField)` tracks a ticket in two campaign fields. Include `shop-kit` for this module. It uses the shared money wallet and transaction rollback. `admit(price, steps, balls, enter)` refunds a failed warp. `step()` consumes a step. `expired()` identifies an unfinished exit after a save reload. Call `clear()` once the player is back at the gate.
- `require("mods.adventure.checkpoints")(sites, fallback)` registers visit and recovery destinations.
- `require("mods.adventure.rods")(spec)` registers Bag items, Y shortcuts, archive members and the slot picker.
- `require("mods.adventure.safari")(rules, ballsField, menu, warn)` returns a battle handler for grass and fishing. It checks free storage, tracks the ball counter in the current save and delegates each turn to the supplied rules.
- `require("mods.adventure.safari_rules")` provides `new`, `cost`, `throw`, `flees` and `resolve` for the original Safari catch rates and encounter moods. Override `cost(action)` to change how many balls a turn consumes. Return a nonnegative integer. The handler sends the updated save counter to the battle HUD.
- `require("mods.adventure.upgrade_gift")(received, oldId, newId)` restores or upgrades a unique gift after loading a save. Only call this for a recorded gift. Pass nil for oldId to keep all original items.

Kanto owns the prompts, badge requirements, rod IDs, encounter tables, entry fee, steps and Safari Balls. The engine still executes field moves, fishing commands and battle animations.

See [Visual Effects](../visual-effects/README.md) for water currents and field overlays.

## Checkpoints

[The Kanto configuration](../kanto/systems/field/field_services.lua) reads the campaign’s
[interiors and towns](../kanto/centers.txt). It preserves the saved ID
`0x8000 | interior` for each Center. The recovery tile is (7, 12) in Kanto.
A different layout can select a different tile per interior.

```lua
local register = require("mods.adventure.checkpoints")
register({
    [0x8000] = {zone=430, town=428, x=10, z=6, onVisit=false, nurse=false},
    [0x81b7] = {zone=439, town=434, x=7, z=12, onVisit=true, nurse=true},
}, 0x8000)
```

Choose stable IDs in 32768..65535. Each visit-enabled interior must be
unique. The optional fallback applies before the first recognized visit.
Omit it to preserve the original recovery destination. The native nurse
script runs for `nurse=true`. With `false`, the campaign handles healing
and arrival. The house in this example never replaces a saved Center.

## Rods and shortcuts

Kenon supplies [archive member indices](../kanto/fishing_rods.txt) and
[weights](../kanto/fishing_weights.txt) keyed by `rod * 65536 + zone`.
Zone 65535 marks an alternate rod usable from the Bag. The native Super Rod
uses the current zone’s archive data. The [shortcut table](../kanto/fishing_shortcuts.txt)
maps stable Y codes 26 and 27 to items 665 and 666. Neither code changes on
reload. Codes 0..25 and 255 remain reserved.

```lua
require("mods.adventure.rods")({
    native = 447,
    members = assert(Mod.ReadTable("kanto_rods")),
    weights = assert(Mod.ReadTable("kanto_weights")),
    shortcuts = assert(Mod.ReadTable("kanto_shortcuts")),
    pick = require("mods.adventure.fishing"),
})
```

The standard picker reads the first four percentages from successive
seven-bit fields, starting at the low bits. The fifth slot gets the
remainder. Custom pickers set `cast.slot` to 0..4 and reuse `cast.roll`
(0..99), including for a reroll. Leaving the slot unset uses the native
distribution. [Table exports](../../eidos/docs/mod-tables.md) are replaced
only when the new campaign instance loads successfully.

## Scripted turns

`resolve(action, remaining, caught, flee)` returns a ball item (0 to skip capture, 1..16 for standard Balls) and an escape side (0 continue, 1 player leaves, 2 opponent leaves). A successful capture ends the turn before escape. Adventure uses item 5 on a throw and ends a visit after the last failed throw.

The campaign passes a [Battle Kit](../battle-kit/README.md) menu factory to the handler. Adventure supplies the save counter and catch result. The [campaign profile](../kanto/systems/trainers/battles.lua) provides commands, labels and animation timing. Both grass and fishing use a new profile for every encounter.

## Roaming Pokémon

Declare dependencies on `adventure`, `scenario-kit` and `regions`. Publish a regional map with a marker for each zone in the graph. Use stable zone IDs and a unique species per save slot. Register one graph per campaign after installing the quest state.

```lua
local roamers = require("mods.adventure.roamers")
-- Merge these into the campaign's flat save schema before Q.state.
local fields = roamers.fields("lake", 1)
-- After Q.state, install the graph and its battle handlers.
local refresh = roamers.register {
    prefix="lake", pokemon={{species=481, level=50}},
    zones={901,902,903}, links={{2},{1,3},{2}},
    enabled=function(s) return s.lakeOpen end,
    encounter=2, jump=16,
}
```

Call `refresh()` when the story changes eligibility. Loading a save, entering an outdoor zone and ending a roaming battle update the icons automatically. A fleeing Pokémon keeps its HP, status, IVs, nature and personality. A knocked out Pokémon returns on another route as a new individual with full HP. Only a capture retires its slot. Loading an older save restores a slot retired by a knockout if the Pokédex has no capture of that species. Keep slot order stable across releases.

- `links` and `aliases` refer to one-based indices in `zones`. Use `aliases={[904]=2}` for another map of route 2. Include both halves and any cities that should trigger movement in `outdoor`.
- `encounter` and `jump` are denominators. Defaults are 4 and 16. A shared route gets one roll, then a uniform choice among its occupants. The optional `accept(event)` replaces the grass and Surf filter.
- `enabled(state, species)` controls movement, encounters and icons for each species independently. A Pokémon with its own `prefix` needs separate `Route`, `Done` and `Identity` fields under that prefix. All slots share the graph’s route history.
- `visible(state, species)` can hide individual icons. Use `Mod.Field.setMapRoamers({{zone=901,species=481}})` directly only for a campaign that manages its own roaming logic. This replaces the campaign's full list of up to 16 icons. An empty list clears them.

See [Kanto](../kanto/zones/sevii/sevii_roamer.lua) for a starter-dependent migration and a split route.
