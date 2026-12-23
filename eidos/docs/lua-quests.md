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
local oak = Q.map(433):npc(0)

Q.define {
    id = "survey", title = "Survey the Region",
    description = "Catch three different species and return to the lab.",
    start = {npc = oak, dialogue = {"Oak: Help me survey the Pokémon here!"}},
    objectives = {
        {id = "species", kind = "catchSpecies", count = 3, text = "Species caught"},
    },
    turnIn = oak,
    incomplete = {"Oak: Keep up your research!"},
    complete = {"Oak: Thank you for your help!"},
    reward = {kind = "item", item = 17, count = 2, title = "Potions"},
    failure = {"Oak: Make room in your Bag."},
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
  the grant. After commit, the optional `onGranted()` scene and `granted`
  lines run before the animation. The `after` lines follow the animation.
  See [the parcel definition](../../mods/kanto/parcel.lua) and the
  [LuaLS types](../sdk/lua/types/quest.lua) for all parameters.

### In-game journal

In the one-screen field view, open the X menu and select **JOURNAL** before
**SAVE**. Press A or click the row. Y opens the journal directly from the menu.
The keycaps follow the current input bindings. Use Up and Down or click a row
to select a quest. Switch between **Current** and **Completed** with Left
and Right or click the tabs. Scroll longer descriptions with L and R or
the wheel. B or a right click returns to the X menu.

[journal.lua](../sdk/lua/journal.lua) defines the notebook icon, menu label,
status colors and the ordered text and image blocks. Run `python3 tools/apigen.py`
and rebuild after editing the embedded view. The native menu measures text,
draws each block with the active theme and handles navigation. The extra row
has its own focus and never writes an extra slot into the game's menu.

Mods using `Q.register()` populate the journal automatically. It appears when
at least one unlocked quest exists. The journal opens on **Current**. Quests
ready for handover stay there until the reward is committed. Only REWARDED
quests appear in **Completed**. Both tabs show their quest count.
The detail pane shows the description, objective counters and reward, including
the item or Pokédex icon when available. The UI reads one snapshot per mod
when the field menu opens. Each snapshot has a 256 KiB limit. It lives only
in memory and is discarded on unload or reload. Reopen the menu to refresh.

### Journal data

Use `Q.journal(id)` for a single registered quest. It returns a detached
one-entry array, an empty array for a locked quest, or an error for an unknown ID.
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

Kanto configures the catalog when the field becomes ready. Oak grants the
device only when the parcel quest succeeds. The existing `delivered` marker,
party registration and species records remain valid. A previous National
unlock stays in the save and does not unlock Unova in this campaign.

`Mod.Game.SetPokedexRegions` takes the ordered list of available catalogs.
It selects the first one. Select cycles through the list outside search
results. Unknown or repeated keys return false without replacing the list.
The call requires a live field and does not grant the device. Call it in
`Q.onReady` and again when a quest changes the available regions. Persist
the unlocking quest in the normal mod state.

When using the region registry, set each descriptor’s `dex` field instead.
The built-in keys are `kanto` (001–151) and `unova` (the cartridge table
with overrides from `regional_dex.txt`). They select catalogs independently
of map IDs. Campaigns without a catalog retain the original game views.

For another catalog, put `<key>.dex` in the mod root. The first two lines
are its short label (up to 23 UTF-8 bytes) and title (up to 63). List
species IDs in regional order on subsequent lines, separated by whitespace.
Numbering starts at 1. Empty lists, unavailable species and duplicate IDs
are rejected before the active catalog changes. For example, `island.dex`
could contain

```text
ISLAND
ISLAND POKÉDEX
25 7 1
```

## Sequential scenes

```lua
local Q = Mod.Quest()
local player = Q.player
local quest = Q.state {fields = {duelOver = "boolean", delivered = "boolean"}}
local lab = Q.map(433)
local oak, blue = lab:npc(0), lab:npc(1)
local PARCEL = 627

blue:visibleWhen(function() return not quest.duelOver end)

oak:onTalk(function()
    if not player:hasItem(PARCEL) then
        oak:say("My parcel is waiting for you in Viridian City!")
        return
    end
    if not player:receivePokedex(true) or not player:handOverItem(PARCEL) then
        oak:say("Come back a little later.")
        return
    end
    quest.delivered = true
    oak:say("Thank you very much!")
    Q.reward("pokedex", "Kanto Pokédex", "Kanto Region", 1303)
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
  `map:onIdle(fn)` runs on ready field ticks outside scenes. Keep it
  synchronous. For ambient NPCs, check the current tile and schedule one
  short step at a time. Avoid starting another step next to the player.
- Keep visibility and talk guards synchronous and free of side effects.
  The visibility predicate runs before the game adds map headers and before
  restored records are drawn. A false result also removes an existing idle
  actor after a scene. True allows the next native spawn. It does not create
  a missing actor or override a native event flag.
- For a spawned actor, use its current `actor:Inspect().object` with
  `map:npc(id):onTalk`. Guard against slot reuse with `actor:IsValid()`.
  Use the actor handle for movement and sight. Visibility predicates require native IDs.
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
        Q.run("guard", function()
            if guard:approachPlayer(6) then Q.say("I saw you!") end
        end)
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

Inside a scene, `approachPlayer(range, dir?)` checks sight again, plays the
native trainer alert, walks to the adjacent tile and turns the player. It
yields until complete. Start dialogue only on success. A blocked path or
lost actor cancels the approach. For spawned actors use `:SightDistance()`
and `:ApproachPlayer()` with the same arguments on the existing handle.

For a custom field move, call `Mod.Game.StartFieldMoveCutIn(slot)` on the
idle field with the one-based party slot. Check the return value. Wait for
`Mod.Game.FieldReady()` before moving objects or changing maps. The game
plays the native animation and cry, while the mod applies the map effect.

Call `Mod.Game.SetRegions(regions, Q.data)` from `Q.onReady`. List only
accessible regions, in L/R order. This replaces maps and Pokédex catalogs
together. If validation fails, the previous selection remains available.
A list without any dex keys clears the previous catalogs and restores the
cartridge rules. Editing the input list, the order or the visit bits has no
effect until the next publication. Include all owned zones, including
interiors. A zone belongs to at most one region. Map markers only control
the display. Both endpoints must set `travel = true` for interregional Fly.

```lua
local island = {
    id="island", name="Island", zones={900,901}, dex="island",
    visits="islandVisits", badges="islandBadges", badgeNames={"Stone"},
    towns={{zone=900, x=12, z=16, bit=1}},
}
Q.onReady(function() Mod.Game.SetRegions({island}, Q.data) end)
Q.map(900):onEnter(function()
    Q.data.islandVisits = (Q.data.islandVisits or 0) | 1
    Mod.Game.SetRegionVisits(island.id, Q.data.islandVisits)
end)
```

Declare visits and badges as numeric quest fields. The engine owns live
badge banks. Publishing a new list flushes the old banks into their original
fields before rebuilding the registry. The quest save hook also flushes them.
New games and save loads detach the old banks before replacing the fields.
Omit `badges` for native storage.

Inside a scene, call `local granted, received = Q.player:receiveBadge(island, 0)`.
The slot is zero-based. The first grant updates the quest state and plays
the regional reward using `badgeNames[1]` and the matching `island.badges`
file. Show the victory text only when `received` is true. When `granted`
is false, let the player retry the handoff. A repeat visit with the badge
already earned returns `true, false` and skips the animation.

Assign one stable power of two to each town, or keep array order stable
to use the default bits. Each map has its own mask. IDs use lowercase ASCII
letters, digits, underscores and hyphens. IDs and display names occupy at
most 23 bytes each. [Shared capacities](../../maps/region-limits.json)
apply to Kenon and Eidos. The Eidos build generates the C header and passes
the same capacities to Lua.

Set `native=true` on at most one descriptor to use the cartridge map,
landing cells and portraits. Declare its zones explicitly, including each
allowed native destination. Supply `towns` and `visited` to override visits.
Unknown zones have no owner. No map ID automatically grants native assets.

The one-screen Trainer Card opens on the player’s region. When two or more
regions are registered, L/R cycles their badge cases independently of the
Town Map and Fly permissions. The card only reads badge banks. Supply
`<id>.badges` for the meshes and `<id>.leaders` for the eight portraits.
See [the Kanto packer](../../maps/badges.py) for the layouts. The native
Unova page uses the cartridge bank when no custom bank is declared.

For each custom ID, ship `<id>.rgba` (256 × 168, RGBA8) and `<id>.txt`
(one `zone x y name` per line, in map pixels). Include every destination
and outdoor zone. Use unique zone IDs across regions. The overlay displays
up to 96 distinct points, prioritizing Fly destinations. Add descriptions
to message bank 185 using custom zone IDs above 106.

On the first idle tick after entering each allowed custom outdoor zone,
call `Mod.Game.SetCustomFly(true)`. The registry supplies the landing cells and visits. The native Town Map handles confirmation and both
flight animations. The current town and unvisited towns cannot be selected
for landing. See [the Kanto campaign](../../mods/kanto/fly.lua).

For a script-only picker or missing map assets, consume
`Mod.Game.TakeFlyRequest()` on idle after the party menu closes. It returns
the one-based party slot once, or nil. Handle this fallback also when
regional map data is unavailable.

Call `Mod.Game.SetTileBlocked(x, z, true)` on the idle field to add a solid
grid cell in this zone. Use `false` to remove only this mod's barrier.
Native walls and other mods' barriers remain. The overlay affects movement
and sight at all heights. It also blocks a native door transition into the
cell in front of the player. A tile interaction there still works with A. It changes no graphics. The operation returns
`true` on success or `false` with `"busy"` or `"full"` (256 entries shared).
Repeat calls are idempotent. Save the puzzle state and reapply on the first
idle frame after a warp, save load or mod reload. A walking zone boundary
keeps entries scoped to their original zone.

### Scripted transitions and native collision

`Mod.Game.Warp(zone, x, z, dir, y?)` starts the native fade and warp from an
idle field. Use **matrix tile coordinates**, including the zone origin.
Direction is 0 up, 1 down, 2 left or 3 right. The optional signed grid
height defaults to the destination zone's spawn height. The destination
must have a nonempty matrix chunk belonging to this zone. Rail maps and
the reserved zone 427 are unsupported. Choose a walkable landing cell in
the map editor. The chunk check does not inspect walls or actors.

The result is `true` when queued or `false, "unavailable"` for a busy field or
missing service, `false, "destination"` for a rejected target. Invalid argument
types or ranges raise. An accepted transition can cancel a scene on
`route.change`. Record progress before leaving the callback. Inspect
`GetPlayer().position` and `GetPlayerFacing()` on the next idle field.
Use `tp(zone)` to retain the zone's default spawn.

```lua
local G = Mod.Game
Q.map(391):onInteract(5, 4, function()
    local started, reason = G.Warp(391, 4, 5, 3)
    if not started then print(reason) end
end)
```

`Mod.Game.SetTileCollision(x, z, mode)` accepts `"solid"` and `"default"`
as equivalents of `SetTileBlocked(x, z, true)` and `SetTileBlocked(x, z, false)`.
Mode `"open"` clears the native blocked bit for movement over an existing
surface. It preserves height, map edges, directional restrictions, actors
and missing ground. A solid request from any mod has priority. The override
shares the same per-cell lifetime and capacity as the barrier. None of these
modes changes the displayed mesh or writes map data.

## Scene operations

Only one scene runs per mod. `Q.run(name, fn)` returns false when occupied.
Inside the callback use ordinary sequential Lua. Each operation resumes after
its engine event finishes. Avoid raw yields. Use `Q.active()` in low-level
hooks to customize the current starter or trainer.

- `player:walkTo(9, 16)`, `oak:walkTo(player)` and `player:walkTo(oak)`
  use grid cells. They traverse Z then X and stop one tile short of an actor.
  Supply intermediate tiles for obstacles. Check the returned boolean and
  reason. A blocked NPC route or 90 ticks without player progress returns
  `false, "blocked"`. `oak:face(1)` turns down.
- `Q.walk(actor, {G.Move.up(2), G.Move.right(1)}, 240)` starts a finite
  sequence on an actor handle and holds directional input while it runs.
  To synchronize an escort, start `actor:Play(G.Move.sequence(steps))`,
  move the player, then call `Q.waitForWalk(actor, 240)`. Both return
  `ok, reason, info`. Check the result before advancing the scene.
  The timeout defaults to 240 ticks and pauses an unfinished route.
- `player:spinTo(9, 16)` follows the same grid and collision rules during a scene.
  The player sprite rotates clockwise every 16 frames until the final step ends.
  Movement and interaction directions stay unchanged.
- `oak:say(text)` and `Q.say(text)` display the supplied text verbatim.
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
With the default codec, supply `migrate = function(bytes) ... end` to return
a table of fields for nonempty legacy data that does not start with Q1.
The next successful save uses Q1. A read or decoding error clears the old
quest fields, suspends gameplay callbacks and prevents a quest save.
A definite mismatch from `Mod.Storage.InStep()` has the same effect. A nil
result means the match is unknown, which includes first use of the mod.
On the field a prompt lets the player retry after restoring the matching files.
`Q.retryStorage()` retries a suspended load and returns true once ready.
It does nothing during normal play. A missing file after a failed read
cannot silently create a fresh quest. A new game clears the suspension.

Store quest progress in `save.begin`. A terminal `save.done` reports
`ok == 1` only after the native save and staged mod files have succeeded.
Zero also covers intermediate steps. See [save recovery](mod-state.md#2-the-lifecycle).

Initialization and game.new, save.load, save.begin and menu.open handlers
get one million instructions each. Ordinary callbacks still get 200,000.
Test the full journal and per-step callbacks separately.
For an existing namespace supply both `decode(bytes)` and `encode(data)`.
Empty bytes mean a new game. Hot reload keeps the current session.
Kanto retains `kanto-lab`, including unprefixed saves and the old
`waiting`, `done`, `carrying` and `delivered` markers.

Run `ctest --test-dir "$BUILD" -L kanto --output-on-failure` for every
Lua test in `mods/kanto/tests` after building with Lua 5.4. Run
`lua eidos/tests/quest_registry.lua` at the repository root for the registry. See the
[SDK test commands](../engine/lua_ui/README.md) for native and LuaLS checks.
Regenerate the embedded libraries with `python3 tools/apigen.py` from Eidos.

For the opt-in game test, use a desktop Lua build, extracted data and the
empty-party demo save in zone 391. The runner copies the save and Kanto into
a temporary directory. It sets fast-forward to 2× and drives the duel, the
counter, A on Oak and the Kanto Pokédex reward.

```sh
python3 tests/lua_quest.py --game "$GAME" --save "$SAVE" --data "$DATA"
```

Run these single-screen checks from Eidos with the same demo save and
FFmpeg on PATH. The journey uses two processes on one temporary profile.
It checks a trainer win, a scripted badge award, a native Hall of Fame save,
a restart, Fly and the badge case. The round-trip pilot and the final command register Unova
in the test copy.

```sh
python3 tests/kanto_pilot.py --game "$GAME" --save "$SAVE" --data "$DATA"
python3 tests/kanto_journey.py --game "$GAME" --save "$SAVE" --data "$DATA"
python3 tests/kanto_card.py --game "$GAME" --save "$SAVE" --data "$DATA"
python3 tests/kanto_card.py --game "$GAME" --save "$SAVE" --data "$DATA" --second-region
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
- `Mod.Game.FieldOverlay(data)` draws translucent rectangles over the live world
  for one frame in single-screen mode. Submit up to 512 records packed with
  `string.pack("<i2i2I2I2>I3B", x, y, width, height, rgb, alpha)`. Use a centered
  384 × 216 coordinate system. The screen height sets the scale. An empty
  string clears the effect. While visible the overlay consumes game input.
- `Mod.Game.PlayCry(species)` queues one native cry. The last call in a frame wins.
- `Q.wildBattle(species, level, safari?, music?)` waits for a wild result and returns its
  outcome code or `nil` if no battle took place. Handle capture, escape and
  victory separately. A whiteout that changes zones cancels the scene.
  To request a native battle track, pass its sequence ID (1000..1299) as
  the fourth argument. Omit it for normal music selection. For asynchronous
  use see `Mod.Game.StartWildBattle(species, level, music?)` and `battle.end`.
- `Q.safariFishing(safari, onReturn?)` attaches the same single-screen Safari
  rules to a native cast. Call it inside `encounter.wild` for a single fishing
  encounter. It returns immediately. Refuse the roll if it returns false and
  normal battles are forbidden. Supply `balls` (1..255) and a `turn(action)`
  callback. For ball, bait, rock and run (1..4), return success, shakes (0..3),
  escape and mood (0 neutral, 2 eating, 3 angry). Deduct throws in the callback.
  The optional scene callback receives the battle outcome after control returns
  to the field, or `nil` for a missed bite. Changing zones cancels the scene.
- `Q.catchTutorial(species, level, instructor?)` runs the game's scripted
  capture lesson with temporary parties. Omit the instructor to use the
  original lesson. Supply a back skin slot to skip the partner and throw
  directly. Slot N requires an LZ11 bitmap (256 × 128, 4 bpp) at member
  8N+1 of `a/0/7/3` and a 16-color palette at 8N+7. The male trainer rig
  supplies the animation. The demonstrator supplies the ball and keeps
  the catch. Returns true after the lesson or false if it could not start.
- `Q.ghostBattle(species, level, reveal)` starts a single wild encounter.
  With `reveal=false` the opponent stays unidentified and only escape works.
  With `true` the silhouette fades into a normal battle. Use `catch.attempt`
  separately to protect a story opponent from capture.
- `Q.dexPage(species)` opens the one-screen Pokédex entry until A or B.
  Reading this page changes neither seen nor caught flags.
- `Q.choosePokemon(prompt, label, box?)` opens the game's party selector or
  lists members of one PC box. A nil label excludes a box slot and rejects a
  party selection. The result is a validated Pokémon reference and its
  one-based slot, or nil and a reason. Check the reference again after yielding.
- `Mod.Game.ItemName(id)` reads the current language's item label, including
  mod items. Invalid item IDs return nil.
- `Q.openShop()` or `Q.openShop("buy")` opens the native Poké Mart with
  the standard badge-dependent stock. `Q.openShop("sell")` opens the native
  bag in sale mode. Call either inside a scene. It waits for the field to
  resume and returns true even if the player cancelled without a transaction.
  A busy field returns false. Use `Mod.Game.OpenShop(mode)` outside a scene
  and check `Mod.Game.FieldReady()` on a later frame. The native purchase
  flow fires `shop.buy` when the player selects an item.
- `Q.shop(prompt, offers)` opens the native Poké Mart for up to 40 single-unit
  offers priced from 1 to 99,999. It supports repeat purchases, quantities and
  the native purchase hook. On exit it returns the first stock index whose
  quantity increased, or nil and a reason. Free items, bundles and prices
  above 99,999 use the field menu and its byte limits. Each bundle costs the
  listed total. A failed bundle grant refunds the payment.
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

### Party names and NPC trades

Use a reference from `Mod.Game.GetPartyMember(slot)` or the party version of
`Q.choosePokemon`. These methods work in live callbacks. A box or battle
reference cannot rename or trade a party member.

- `mon:Name()` reads the displayed party name in UTF-8, including the default
  species name. It returns nil for a stale or non-party reference.
- `mon:Rename(text)` requires an idle field and the player's original trainer
  identity. It returns false for eggs, invalid names or foreign members. A
  native nickname write also refreshes the game's nickname flag.
- `mon:Trade(offer)` exchanges the selected party member for a newly created
  Pokémon at the same level. Supply positive species IDs in `wanted` and
  `species`, an original trainer name in `trainer` and an unsigned 32-bit
  `trainerId`. Set `female=true` for a female trainer. The incoming Pokémon
  uses its species name unless `nickname` is supplied.
- Names accept up to 10 game characters, or 7 for the trainer. Empty strings,
  invalid UTF-8, control characters, code points above U+EFFF and supplementary
  characters are rejected. Use characters supported by the game font.
- Trades require an idle field. Eggs, held items, pending party transfers,
  invalid references, a species mismatch or a recipient whose original trainer
  matches the player return false. A failed trade leaves the party untouched.
  On success the replacement occupies the same slot, even in a full party,
  and registers as caught after the native exchange animation. Quest scenes
  wait for completion. Outside a scene, true means the event was scheduled.
  Wait for the field to resume before reacquiring the slot. The old reference
  becomes invalid.
- This direct NPC exchange does not run the native trade animation, link
  protocol, evolution sequence or the preflight hook of the native trade
  script. Use the boolean result for quest progression.

```lua
local mon, slot = Q.choosePokemon("Which one?", function(member)
    return member:Name()
end)
if not mon then return end
local nickname = Q.textInput("Nickname?", 10)
if nickname and mon:Rename(nickname) then Q.say("Name changed.") end
```

```lua
local mon = Mod.Game.GetPartyMember(1)
if mon and mon:Trade {
    wanted=25, species=4, trainer="Lee", trainerId=12345, nickname="Ember",
} then
    Q.say("Trade complete!")
end
```

### Field camera

`Mod.Game.FocusCamera(x, z, frames?)` requests a horizontal pan to the
center of a matrix cell on an idle field. Use the same coordinates as
`Q.map(zone):onInteract`. The duration is in camera updates (0..65535).
Zero or no duration applies the new target on the next camera update.
In the zone 391 demo one camera update takes two mod ticks. Poll the
remaining updates instead of assuming a fixed ratio.

```lua
local G = Mod.Game
local showing
Mod.OnFrame(function()
    if not showing then return end
    local target = G.GetCameraTarget()
    if not target then return end
    if not target.owned then showing = false return end
    if target.remaining == 0 then
        showing = false
        G.FollowPlayer()
    end
end)
Q.map(391):onInteract(5, 4, function()
    showing = G.FocusCamera(7, 3, 24)
end)
```

Only one mod can hold the target. An unsupported camera mode, a native
camera move or another owner rejects the request. The camera keeps its
height, existing area constraints, display delay and projection. The
raw target is distinct from the final rendered view. The camera does
not move the player or lock input. Release it explicitly on completion
or interruption, including cancellation of a quest scene. A field reset
or unloading the mod also clears the override.

### Day care

Call these services from a callback on an idle field. The native save holds
one boarder for this API. A native breeding pair blocks all three calls.
The game handles healing on deposit, experience from walking, move learning
on withdrawal and the fee of 100 plus 100 per level gained.

- `G.DepositDaycare(slot, mon.personality)` returns true on success. Use a
  one-based party slot. A failure returns false and a reason. An egg
  (`egg`), the last usable fighter (`last`), a changed selection (`stale`)
  and a prior deposit (`occupied`) all block a deposit.
- `G.GetDaycare()` returns a snapshot with `species`, `personality`, current
  `level`, levels `gained` and `price`. An empty service returns nil, `empty`.
- `G.WithdrawDaycare(personality, price)` checks the quoted identity and
  fee again. A change returns nil, `stale`. Refresh the quote before asking
  again. A full party (`full`) or insufficient money (`funds`) leaves the
  deposit intact. Success charges once and returns the new party slot.
  Reacquire party references after each transfer.
- A busy field or missing game service returns `unavailable` as the second
  value. A breeding pair returns `occupied`.

```lua
local G = Mod.Game
local function collect(quote)
    local slot, reason = G.WithdrawDaycare(quote.personality, quote.price)
    if not slot then return nil, reason end
    return G.GetPartyMember(slot)
end
```

### Native Pokémon storage

- `Q.openPC()` starts the game's storage application in Move Pokémon mode.
  Use it inside a quest scene. It waits until the application closes and
  field control returns. A true result confirms the visit, not a transfer.
- `Mod.Game.OpenPC()` starts the same application without waiting. Poll
  `Mod.Game.FieldReady()` on later frames. Both calls return false if the
  party is empty, the field is busy, a transfer is pending, the game service
  is missing or another mod vetoes `pc.open`. The calling mod is busy and
  should use the result instead of waiting for its own event.
- Reacquire party and box references after the visit. The player can change
  their positions or release a member. This entry point skips the PC's
  top-level menu. It does not open the Battle Box or Game Sync.

```lua
Q.map(391):onInteract(5, 4, function()
    if not Q.openPC() then Q.say("Storage is unavailable.") end
end)
```

### Indexed screens

Call `Mod.Game.PixelScreen(width, height, data)` once per frame inside a
quest, then yield. The screen takes over field input until calls stop.
It returns the held button mask and the last click in image coordinates
(or -1, -1 for no click). Check for a nil mask on unsupported hosts.

Pack 256 RGB triplets followed by one palette index per pixel in row order.
Append up to 256 units in draw order. Icons take one unit each. Use `string.pack("<BBI2i2i2I2I2", kind, size, id, x, y, top, bottom)`.
Kinds 0 and 1 select party icon poses by species ID. Kind 2 uses a Bag item ID.
Coordinates start at zero. Size is 1–96 pixels. The clipping interval includes
top and excludes bottom. The complete payload must fit in 256 KiB.

Native labels take four units. Pack each with
`string.pack("<BBBBi2i2I2I2I2c34", 3, scale, font, color, x, y, top, bottom, width, text)`.
The center is (x, y). Scale is 1–4. Select large (0), small (1) or medium (2)
NFTR text and a palette index for the foreground. Eidos uses the font's
shadow pixels. A positive width limits the rendered width in pixels.
Use zero for natural width. Text takes up to 34 UTF-8 bytes.
Labels and icons use the same vertical clipping interval.

Use kind 4 with the same layout for an Eidos keycap. Set font and color to
zero and pass the DS control name (for example `X`, `LEFT` or `RIGHT`) as text.
The current input device and bindings determine the key name or gamepad glyph.
Scale, center, width and vertical clipping work as for labels.

### Field audio and ending

- `Mod.Game.PlaySound(seq)` queues a field effect on the game's main task list.
  Use a native effect (1350–2074) or an appended SDAT sequence on players
  1–5. Appended music and fanfares are rejected. A true result means the task was accepted. It skips playback
  if the field is no longer active when it runs. The first request needs no
  warm-up. Run `python3 eidos/tests/lua_field_sound.py --game PATH --save PATH`
  with a demo save to compare the first effect against a control recording.
- Read `Mod.Game.FieldMusic()` before changing the track. Use
  `Mod.Game.ChangeMusic(seq, fadeOut, fadeIn)` with a music ID (1000–1299)
  or an appended sequence assigned to player 0 in the merged sound archive.
  Both fades default to six frames. Wait for `Mod.Game.MusicBusy() == false`
  before restoring the saved track. Read operations can return nil outside
  the field. A rejected request returns false.
- `Mod.Game.StartGameClear()` queues the native ending with a nonempty party
  on an idle field. Set progression flags before calling it. It can change
  native progression and save the game. It leads to credits and a restart.
  `game.cleared` signals entry. Check `save.done` separately for save success.
  The desktop test uses a disposable profile and checks through that save.
