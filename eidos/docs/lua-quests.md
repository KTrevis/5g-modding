# Lua quests

Call `Mod.Quest()` during initialization. Every module in the same mod gets the
same manager. Its update runs after NPC movement and before `Mod.OnFrame`.
The original event, actor, storage and frame APIs remain available.

## Declarative quests

Call `Q.define` once per quest. Call `Q.register()` once after loading all
modules. Use stable IDs across releases. Titles and objective text can change
without invalidating progress. The registry checks duplicate IDs, missing
dependencies, cycles, trigger combinations and objective parameters at load.

```lua
local Q = Mod.Quest()
local chen = Q.map(433):npc(0)

Q.define {
    id = "survey", title = "Recenser la région",
    description = "Capture trois espèces différentes et retourne au labo.",
    start = {npc = chen, dialogue = {"Chen : Aide-moi à recenser les Pokémon !"}},
    objectives = {
        {id = "species", kind = "catchSpecies", count = 3, text = "Espèces capturées"},
    },
    turnIn = chen,
    incomplete = {"Chen : Continue tes recherches !"},
    complete = {"Chen : Merci pour ton aide !"},
    reward = {kind = "item", item = 17, count = 2, title = "Potions"},
    failure = {"Chen : Libère une place dans ton sac."},
}
Q.register()
```

- `requires = {"survey"}` unlocks a quest after the listed rewards are committed.
  Use `Q.notCompleted("survey")` as a visibility predicate. The predicate is
  evaluated again on spawn and after the scene releases its actors.
- Start on A with `npc`, on map entry with `zone` and optional `from`, or on a
  tile change with `zone` and `step(event)`. A start scene may return false
  to abort. A successful scene result is passed to the optional phase writer.
  Use `onStarted` for dialogue or movement after committing the change.
- `scene` and `chooseStarter` are single-objective cinematics. The scene
  owns the action and returns after success. Kanto commits the duel after
  healing and before Blue walks out. Other quests can observe trainer events
  directly with `battleTrainer` (either outcome) or `defeatTrainer` (win).
- Combine event objectives with `talkTo` (npc), `visitMap` (zone),
  `catchPokemon` (species), `catchSpecies` (distinct species) and
  `obtainBadge` (badge). They count events while active. Set `count` for a
  target above one. `obtainItem` and `deliverItem` use the live bag quantity.
- All targets must be met. Without a turn-in NPC the quest finishes
  automatically. With one, press A to claim. Ready handovers take precedence
  over reminders. A single interaction runs one scene.
- A quest supports one delivery and one reward (item stack or Pokédex).
  The SDK rechecks inventory after dialogue, grants before consuming, and
  commits before the animation. Failed removal rolls back an item grant.
  The Pokédex unlock is idempotent and cannot be revoked. A failed removal
  leaves the delivery pending for retry. Set `missing` only for a single
  recoverable start gift. This enables replacement on handover if lost.
- Use `start.give` to issue one missing item. `start.dialogue` and
  `start.after` surround its animation. At turn-in, `complete` runs before
  the grant, `granted` before the animation and `after` after the animation.
  See [the parcel definition](../../mods/kanto/parcel.lua) and the
  [LuaLS types](../sdk/lua/types/quest.lua) for all parameters.

### In-game journal

In the one-screen field view, open the X menu and select **JOURNAL** before
**SAVE**. Press A or click the row. Y opens the journal directly from the menu.
The keycaps follow the current input bindings. Use Up and Down or click a row
to select a quest. Switch between **À suivre** and **Terminées** with Left
and Right or click the tabs. Scroll longer descriptions with L and R or
the wheel. B or a right click returns to the X menu.

[journal.lua](../sdk/lua/journal.lua) defines the notebook icon, menu label,
status colors and the ordered text and image blocks. Run `python3 tools/apigen.py`
and rebuild after editing the embedded view. The native menu measures text,
draws each block with the active theme and handles navigation. The extra row
has its own focus and never writes an extra slot into the game's menu.

Mods using `Q.register()` populate the journal automatically. It appears when
at least one unlocked quest exists. The journal opens on **À suivre**. Quests
ready for handover stay there until the reward is committed. Only REWARDED
quests appear in **Terminées**. Both tabs show their quest count.
The detail pane shows the description, objective counters and reward, including
the item or Pokédex icon when available. The UI reads one snapshot per mod
when the field menu opens. Each snapshot has a 64 KiB limit. It lives only
in memory and is discarded on unload or reload. Reopen the menu to refresh.

### Journal data

Read `Q.journal()` on the ready field when opening or refreshing a journal.
Each call returns fresh tables in declaration order. It starts no dialogue,
consumes no input and exposes no actor handles or callbacks. Use the mod ID
and quest ID together as a stable UI key. Use objective IDs to reconcile rows
when their order changes. The built-in menu uses the same snapshots.

| Q.status(id) | Journal behavior |
| --- | --- |
| LOCKED | Hidden until all prerequisites are rewarded |
| AVAILABLE | Show description and start map or NPC |
| ACTIVE | Show objective text and current/total progress |
| COMPLETED | All targets met, show turn-in map and NPC |
| REWARDED | Archive with full counters, even after consuming items |

```lua
for _, entry in ipairs(Q.journal()) do
    print(entry.id, entry.title, entry.status)
    for _, objective in ipairs(entry.objectives) do
        print(objective.text, objective.current, objective.total)
    end
end
```

With no explicit state declaration, registration creates the save schema.
A custom `Q.state` must declare each phase (string keyed by quest ID) and
event counter (number keyed by `questId.objectiveId`, string for distinct
species). Use paired `read` and `write` adapters to map phases to legacy
fields. Kanto keeps its original bytes. Only ACTIVE and REWARDED are stored.
The other statuses derive from inventory, counters and prerequisites.

## Regional Pokédex

Kanto configures the catalog when the field becomes ready. Chen grants the
device only when the parcel quest succeeds. The existing `delivered` marker,
party registration and species records remain valid. A previous National
unlock stays in the save and does not unlock Unova in this campaign.

`Mod.Game.SetPokedexRegions` takes the ordered list of available catalogs.
It selects the first one. Select cycles through the list outside search
results. Unknown or repeated keys return false without replacing the list.
The call requires a live field and does not grant the device. Call it in
`Q.onReady` and again when a quest changes the available regions. Persist
the unlocking quest in the normal mod state.

For example, a campaign with a saved `unovaUnlocked` field can use

```lua
local function refreshDex()
    local regions = {"kanto"}
    if Q.data.unovaUnlocked then regions[2] = "unova" end
    assert(Mod.Game.SetPokedexRegions(regions))
end
Q.onReady(refreshDex)
```

Kanto uses numbers 001–151. Unova uses the game table and overrides from
`regional_dex.txt`, with Victini hidden until seen. The lists, search,
numbering and counts use the same mapping. Add a mapping and labels to
`regions` in `sdk/dex_data.c` and extend `EidosDexRegion` in LuaLS to support
another catalog. Campaigns that omit this call keep the game's original
Unova and National views.

## Sequential scenes

```lua
local Q = Mod.Quest()
local player = Q.player
local quest = Q.state {fields = {duelOver = "boolean", delivered = "boolean"}}
local lab = Q.map(433)
local chen, blue = lab:npc(0), lab:npc(1)
local PARCEL = 627

blue:visibleWhen(function() return not quest.duelOver end)

chen:onTalk(function()
    if not player:hasItem(PARCEL) then
        chen:say("Mon colis t'attend à Jadielle !")
        return
    end
    if not player:receivePokedex(true) or not player:handOverItem(PARCEL) then
        chen:say("Repasse me voir un peu plus tard.")
        return
    end
    quest.delivered = true
    chen:say("Merci beaucoup !")
    Q.reward("pokedex", "Pokédex de Kanto", "Région de Kanto", 1303)
end, function() return quest.duelOver and not quest.delivered end)
```

This example needs a mod that provides item 627. The complete
[Kanto scripts](../../mods/kanto/main.lua) include the original save format,
starter setup and both duel outcomes.

## Field lifecycle

- Register map and NPC callbacks at load time. References identify a zone and
  native object ID, including zero. They never hold a game pointer. Call
  `npc:position()` for a fresh tile or `nil, "absent"` on a ready map.
  A different or busy map returns `nil, "unavailable"`.
- `map:onEnter(function(previous, reason) ... end)` receives a route change
  or the first ready map after loading, reloading or starting a game.
  The previous zone can be nil. Start a scene with `Q.run("arrival", fn)`.
  `Q.onReady(fn)` runs once per load or new game for repairs such as a
  missing legacy item. `map:onStep(fn)` reports tile changes outside scenes.
  The initial tile and turns in place do not count as steps.
- Keep visibility and talk guards synchronous and free of side effects.
  The visibility predicate runs before the game adds map headers and before
  restored records are drawn. A false result also removes an existing idle
  actor after a scene. True allows the next native spawn. It does not create
  a missing actor or override a native event flag.
- A on the selected NPC starts the talk callback as a scene. An optional
  second function returning false leaves the interaction to the game.
  While a scene runs, repeated interactions on registered targets are
  consumed. The first accepting quest wins. The low-level `npc.talk`
  search hook retains its original refusal semantics and runs first.

### Grid interactions, sight and barriers

Use the field's grid coordinates, including the zone origin. Register one
handler per cell. On a grid A press, NPCs take priority. A guard may decline
to let another mod, the native sign or the underlying tile answer. Once a
scene accepts, no other handler runs for that press. The guard cannot yield.
Rail movement does not produce grid interactions.

```lua
local Q = Mod.Quest()
local map = Q.map(391)
map:onInteract(9, 4, function(e)
    Q.say("The path is closed.")
end, function(e) return e.dir == 0 end) -- facing north

local guard = map:npc(12)
map:onStep(function()
    if guard:sightDistance(6) then
        Q.run("guard", function() Q.say("I saw you!") end)
    end
end)
```

`sightDistance(range, dir?)` tests the native NPC's current facing or a
direction override, with the game's trainer height, obstacle and encounter
checks. A positive result counts tiles up to the player. A miss returns
`nil, "unseen"`. An absent actor or busy field returns `nil` with
`"absent"` or `"unavailable"`. Check victory flags in the mod and use one
ordered loop for overlapping sight lines. This example samples on steps,
so it does not detect a turn while the player stands still.

Call `Mod.Game.SetTileBlocked(x, z, true)` on the idle field to add a solid
grid cell in this zone. Use `false` to remove only this mod's barrier.
Native walls and other mods' barriers remain. The overlay affects movement
and sight at all heights. It changes no graphics. The operation returns
`true` on success or `false` with `"busy"` or `"full"` (256 entries shared).
Repeat calls are idempotent. Save the puzzle state and reapply on the first
idle frame after a warp, save load or mod reload. A walking zone boundary
keeps entries scoped to their original zone.

## Scene operations

Only one scene runs per mod. `Q.run(name, fn)` returns false when occupied.
Inside the callback use ordinary sequential Lua. Each operation resumes after
its engine event finishes. Avoid raw yields. Use `Q.active()` in low-level
hooks to customize the current starter or trainer.

- `player:walkTo(9, 16)`, `chen:walkTo(player)` and `player:walkTo(chen)`
  use grid cells. They traverse Z then X and stop one tile short of an actor.
  Supply intermediate tiles for obstacles. Check the returned boolean and
  reason. A blocked NPC route or 90 ticks without player progress returns
  `false, "blocked"`. `chen:face(1)` turns down.
- `chen:say(text)` and `Q.say(text)` display the supplied text verbatim.
  `Q.ask(text)` waits for its own ticket (1 yes, 0 no). `Q.starter()` returns
  slot 1..3. `blue:battle(1, "Blue", 103)` waits for the matching trainer and
  field return. Compare with `Mod.Game.OUTCOME_WIN`. Use `player:heal()` after
  a defeat if needed.
- `receiveItem(id)` adds one, `handOverItem(id)` removes one and
  `receivePokedex(true)` enables the National Dex. Check each boolean.
  Pass optional title, caption and jingle after the first argument to wait
  for a reward. Use `Q.reward` separately to insert dialogue. Inventory and
  Dex writes are immediate. Cancellation does not roll back completed writes.
  Update the quest stage before the next yielding operation.
- On completion, errors, route changes, new games, save loads or
  `Q.cancel()`, the manager releases NPC control, menu suppression and
  automatic reload deferral. Native UI already opened can finish normally.
  Mechanical waits fail after 1800 ticks. Interactive waits log the scene,
  zone and operation every 1800 ticks and keep waiting for the user.
  These are game ticks, independent of display refresh or fast-forward.

### Field menus and text entry

```lua
Q.run("visitor", function()
    local index = Q.choose("Where would you like to go?", {"Lobby", "Office", "Roof"}, 2)
    if not index then return end
    local name = Q.textInput("Your name?", 7)
    if not name then return end
    Q.say("Welcome, " .. name .. "!")
end)
```

- `Q.choose(prompt, options, cursor?)` returns the one-based index. B or a
  display failure returns `nil`. Use a dense list of 1..32 nonempty labels.
  The initial selection defaults to 1. Six rows fit before scrolling.
  The prompt and each label accept at most 128 game characters. The entire
  request fits 513 UTF-8 bytes including one terminator per string. Each
  label must fit one row in the 30-tile field window. The engine wraps the
  prompt. Use `Mod.Game.Choose` on a ready field for the raw ticket. Poll
  `Mod.Game.TakeChoice(ticket)` each frame until it returns an index or 0
  for cancellation. Consume the answer before opening another list in the
  same mod. Unknown, pending and consumed tickets return `nil`.
- `Q.textInput(title, limit?, kind?)` returns UTF-8 text or `nil` for a
  cancelled or empty entry. The game shows the first 63 units of the title.
  The limit is 1..10 units, default 10. Kind 0 is a name, 1 retains ASCII
  letters and digits, 2 accepts links. The default is 0. For raw access,
  match the ticket from `Mod.Game.TextInput` to `text_input.done`, check
  `cancelled == 0` and read `units[1]` through `units[count]`. The caller
  decides whether to persist the result. No Pokémon or player is renamed.
- Both scene helpers raise on rejected requests. Raw requests return `nil`
  on service rejection. Invalid arguments can raise. Cancelling a scene
  discards its continuation. An already opened native screen can still
  finish. Check the selection before changing game state.

## Persistence and checks

Declare at most one explicit `Q.state` per mod. Fields are optional booleans, numbers or
strings in `Mod.Session`. Unset fields are nil. Only declared keys enter
the default length-prefixed Q1 payload. The storage limit is 64 KiB.
For an existing namespace supply both `decode(bytes)` and `encode(data)`.
Empty bytes mean a new game. Hot reload keeps the current session.
Kanto retains `kanto-lab`, including unprefixed saves and the old
`waiting`, `done`, `carrying` and `delivered` markers.

Run `lua eidos/tests/quest_registry.lua` and `lua mods/kanto/tests/parcel.lua`
at the repository root. Both also run in CTest with Lua 5.4. See the
[SDK test commands](../engine/lua_ui/README.md) for native and LuaLS checks.
Regenerate the embedded libraries with `python3 tools/apigen.py` from Eidos.

For the opt-in game test, use a desktop Lua build, extracted data and the
empty-party demo save in zone 391. The runner copies the save and Kanto into
a temporary directory. It sets fast-forward to 2× and drives the duel, the
counter, A on Chen and the Kanto Pokédex reward.

```sh
python3 tests/lua_quest.py --game "$GAME" --save "$SAVE" --data "$DATA"
```

To check the journal separately, the following runner uses a temporary copy
of the save, sets up three archived quests and the available parcel quest,
then captures the field, menu, selected journal button, journal, selection
change, tab navigation, return to menu and Y shortcut. Use `--state new` or
`--state finished` to test an empty tab. Use `--state pokedex` to verify that
the old National flag does not enable switching, or `--state regions` to
simulate a second unlock and check Select in both directions.

```sh
python3 tests/lua_journal.py --game "$GAME" --save "$SAVE" --data "$DATA" --output "$SHOTS"
```

### Gifts, purchases and battles

- Call `Mod.Game.GivePokemon(species, level)` on an idle field. It returns
  `"party"`, `"box"` or `nil`. A full party redirects the gift to storage.
  The service registers a successful gift as caught and does not unlock the
  Pokédex screen. Mark the gift claimed on either success before yielding.
  `AddPartyMember` retains its existing party-only behavior.
- `Q.wildBattle(species, level)` waits for a wild result and returns its
  outcome code or `nil` if no battle took place. Handle capture, escape and
  victory separately. A whiteout that changes zones cancels the scene.
  For asynchronous use see `Mod.Game.StartWildBattle` and `battle.end`.
- `Q.choosePokemon(prompt, label, box?)` shows the party or a single PC box.
  `label(mon, slot)` supplies a short label or nil to hide a slot. The result
  is a validated Pokémon reference and its original one-based slot, or nil
  and a reason. Check the reference again after yielding. This menu neither
  withdraws nor releases the selected member.
- `Q.shop(prompt, offers)` displays one field menu. The displayed price is
  the total for the bundle. A selects and immediately buys it. B cancels.
  It returns the selected index on success, otherwise nil and a reason.
  A rejected grant refunds the payment. A failed refund raises an error.
  This helper uses the bag and money services directly. It does not fire
  the native shop purchase hook, sell items or open the 5G shop interface.
- `obtainBadge` records absence when the objective starts. On idle frames
  it rechecks the badge so that a grant from the same mod counts even when
  the dispatcher skips its busy callback. Previously owned badges and
  older saves with no baseline still require an acquisition event.

```lua
local Q = Mod.Quest()
Q.map(391):npc(0):onTalk(function()
    local bought, why = Q.shop("Choose a bundle to buy.", {
        {item=17, label="Potion", price=300},
        {item=17, label="Potion", price=550, count=2},
    })
    if bought then Q.say("Thank you!")
    elseif why == "funds" then Q.say("You need more money.")
    elseif why == "inventory" then Q.say("Check your bag.") end
end)
```
