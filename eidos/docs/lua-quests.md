# Lua quests with Scenario Kit

[Scenario Kit](../../mods/scenario-kit/quest.lua) runs in the Lua state of each
mod that uses it. Add `"dependencies": ["scenario-kit"]` to the consuming
mod’s JSON manifest and load the library before it. If the manifest already
lists dependencies, append `"scenario-kit"` to that array. Each mod owns one
scheduler and its own event handlers.

## Scene ownership

`scene.run(name, script)` returns false while another mod owns the field.
Check its return value before committing story changes. An unsuccessful
request is not queued. The scheduler uses `Mod.SceneLock(true)` to reserve
the field and `Mod.SceneLock(false)` to release it. Only the owner can
release the reservation. Native scripts and raw SDK calls outside this
scheduler need their own coordination.

Register `scene.onEnd(callback)` inside an active scene to release transient
resources such as a camera override. Callbacks run in reverse registration
order on completion, cancellation, warp or script error. They cannot yield.
Unloading the VM releases its native reservation.

## Register scenario services

The campaign selects its services once per Lua state. Declare each selected
library in the campaign's `dependencies`. Register the providers before the
first import of a scene, quest or helper that loads them. Omit unused lines.

```lua
local services = require("mods.scenario-kit.services")
services.patrol = require("mods.actors.patrol")
services.combat = require("mods.battle-kit.orchestrate")
services.shop = require("mods.shop-kit.shop")
```

For optional debugging, add `"luaImports": {"campaign-debugger": "1.0.0"}`
to the campaign manifest. Register the debugger only when available.

```lua
if Mod.HasLibrary("campaign-debugger") then
    services.inspector = require("mods.campaign-debugger.inspector")
    services.exploration = require("mods.campaign-debugger.exploration")
end
```

See [Kanto's setup](../../mods/kanto/campaign/services.lua). Each mod has its
own module cache. Reloading the campaign runs the setup again.

## Using scenes without quests

Load the modules you need at initialization. This example needs only
`scenario-kit`. It never loads a quest registry or opens save storage.

```lua
local scene = require("mods.scenario-kit.scene")
local dialogue = require("mods.scenario-kit.dialogue")
local interactions = require("mods.scenario-kit.interactions")

interactions.map(433):onInteract(4, 6, function()
    dialogue.say("The research notes are still here.")
end)
```

- [Scene](../../mods/scenario-kit/scene.lua) provides `run`, `cancel`, `active`
  and `onReady`. It can run on its own.
- [Dialogue](../../mods/scenario-kit/dialogue.lua) adds messages, questions,
  choices, text input, rewards, shops, party selection and PC access.
- [Interactions](../../mods/scenario-kit/interactions.lua) supplies map,
  player and NPC handles, movement and field triggers. For actor control and
  walking, register `services.patrol` as shown above.
- [Combat](../../mods/scenario-kit/combat.lua) binds the scheduler to
  [Battle Kit](../../mods/battle-kit/orchestrate.lua). Register `services.combat`
  for trainer duels, wild battles and attached encounters. A missing library
  produces an explicit error only when a battle operation is requested.
- [Codec](../../mods/scenario-kit/codec.lua) encodes and decodes Q1 data.
  [Persistence](../../mods/scenario-kit/persistence.lua) handles save events
  and failed reads. The [entries codec](../../mods/scenario-kit/entries.lua)
  shares public quest progress with other mods.

A self-contained mod can copy the root Lua files from
[Scenario Kit](../../mods/scenario-kit/) into `scenario_kit/` along with
[patrol.lua](../../mods/actors/patrol.lua) and
[orchestrate.lua](../../mods/battle-kit/orchestrate.lua). Load the local
facade with `require("scenario_kit.quest")`. A standalone local scene needs
only `scenario_kit/scene.lua`.

## Full quest manager

Call `require("mods.scenario-kit.quest")` during initialization. Every module in the same mod gets the
same manager. Its update runs after NPC movement and before `Mod.OnFrame`.
The runtime keeps the lower-level field, storage and frame APIs.
`Q.onReset(function(data) ... end)` runs before replacing save state.
`Q.onBeforeSave(function(data) ... end)` runs before encoding it.

## Declarative quests

Call `Q.define` once per quest. Call `Q.register()` once after loading all
modules. Use stable IDs across releases. Titles and objective text can change
without invalidating progress. The registry checks duplicate IDs, missing
dependencies, cycles, trigger combinations and objective parameters at load.

```lua
local Q = require("mods.scenario-kit.quest")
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
  See [the parcel definition](../../mods/kanto/quests/parcel.lua) and the
  [LuaLS types](../../mods/scenario-kit/types/quest.lua) for all parameters.

### Public quest snapshots

Kanto tracks its opening quests without a pause menu entry. Inspect progress
with the [developer CLI](dev-cli.md) or use the Lua API below.

At `menu.open`, each registered scenario publishes its unlocked entries on
the `quests` topic with `Mod.Publish`. The [snapshot codec](../../mods/scenario-kit/entries.lua)
uses the QJ1 format, distinct from the private Q1 save. Each publication
has a 256 KiB limit. Reloading or disabling a mod drops its publication.
A custom [pause page](lua-pause.md) can read these snapshots on each menu opening.

```lua
local codec = require("mods.scenario-kit.entries")
local function readQuests()
    for _, packet in ipairs(Mod.Published("quests")) do
        for _, entry in ipairs(codec.decode(packet.data)) do
            print(packet.source, entry.id, entry.title)
        end
    end
end
```

Use the publishing namespace (`packet.source`) and quest ID together.
An empty, malformed or unsupported packet decodes to an empty list.

### Quest data

Use `Q.journal(id)` for a single registered quest. It returns a detached
one-entry array, an empty array for a locked quest, or an error for an unknown ID.
Read `Q.journal()` when the field is ready.
Each call returns fresh tables in declaration order. It starts no dialogue,
consumes no input and exposes no actor handles or callbacks. Use objective
IDs to reconcile rows when their order changes.

| Q.status(id) | Snapshot behavior |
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
The built-in key `unova` reads the cartridge table with overrides from
`regional_dex.txt`. Kanto supplies its own [catalog](../../mods/kanto/kanto.dex)
for species 001–151. Catalog keys are independent of map IDs. Campaigns
without a catalog retain the original game views.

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
local Q = require("mods.scenario-kit.quest")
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
[Kanto scripts](../../mods/kanto/campaign/save.lua) include the original save format,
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
  The initial tile and turns in place do not count as steps. When a step
  handler starts a scene, Scenario Kit holds movement on the triggering tile
  until the first scene tick. Other steps leave movement unchanged.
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
local Q = require("mods.scenario-kit.quest")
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

Declare both `regions` and `scenario-kit` as dependencies. Import the registry
once during setup and call `registry.SetRegions(regions, Q.data)` from
`Q.onReady`. List only
accessible regions, in L/R order. This replaces maps and Pokédex catalogs
together. If validation fails, the previous selection remains available.
A list without any dex keys clears the previous catalogs and restores the
cartridge rules. Editing the input list, the order or the visit bits has no
effect until the next publication. Include all owned zones, including
interiors. A zone belongs to at most one region. Map markers only control
the display. By default both endpoints must set `travel = true` for interregional Fly. A campaign can pass a routing function to `SetRegions` to replace this check.

```lua
local registry = require("mods.regions.registry")
local island = {
    id="island", name="Island", zones={900,901}, dex="island",
    visits="islandVisits", badges="islandBadges", badgeNames={"Stone"},
    towns={{zone=900, x=12, z=16, bit=1}},
}
Q.onReady(function() registry.SetRegions({island}, Q.data) end)
Q.map(900):onEnter(function()
    Q.data.islandVisits = (Q.data.islandVisits or 0) | 1
    registry.SetRegionVisits(island.id, Q.data.islandVisits)
end)
```

Declare visits and badges as numeric quest fields. The engine owns live
badge banks. Publishing a new list flushes the old banks into their original
fields before rebuilding the registry. The quest save hook also flushes them.
New games and save loads detach the old banks before replacing the fields.
Omit `badges` for native storage.

Inside a scene, call `local granted, received = registry.receiveBadge(island, 0)`.
The slot is zero-based. The first grant updates the quest state and plays
the regional reward using `badgeNames[1]` and the matching `island.badges`
file. Show the victory text only when `received` is true. When `granted`
is false, let the player retry the handoff. A repeat visit with the badge
already earned returns `true, false` and skips the animation.

The reward is the game's own badge cut-in: the badge turns in 3D, the case
opens and the badge drops into its place. A region needs nothing more than
its `<id>.badges` file. `Q.reward({badge=slot}, title, caption, jingle)` in a
region with badges plays it too. The engine reads the case model from the
player's own ROM at each cut-in and replaces the hollows, the badges in place
and the turning badge in memory (`sdk/badge_cutin.c`). No model of the game
is stored in a mod or in the import cache. Each player character keeps the
colour of their case. If the cut-in cannot start, the older showcase plays.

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
to message bank 185 using custom zone IDs above 106. The campaign that publishes
the registry can declare a `map_markers` table with `zone = 1` for routes.
Set `hoverRadius` per region to adjust the tracker’s hover threshold in
map pixels (default 8, zero disables hover). The registry resolves shared
pixels in favor of destinations, then the current zone, then file order.
Other places use landmark icons. Fly destinations always use town icons.
See [Kanto’s marker table](../../mods/kanto/map_markers.txt).

On the first idle tick after entering each allowed custom outdoor zone,
call `Mod.Game.SetCustomFly(true)`. The registry supplies the landing cells and visits. The native Town Map handles confirmation and both
flight animations. The current town and unvisited towns cannot be selected
for landing. See [the Kanto campaign](../../mods/kanto/systems/field/fly.lua).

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
A successful start captures directions immediately, including a start from a
step handler before the first scene tick. This prevents a held key from
queuing another tile. The scheduler renews the field override each tick.
Interactive menus, text entry and duels receive their native controls.
An attached encounter already owns input and skips the initial field wait.
Inside the callback use ordinary sequential Lua. Each operation resumes after
its engine event finishes. Avoid raw yields. Use `Q.active()` in low-level
hooks to customize the current starter or trainer.

- `player:walkTo(9, 16)`, `oak:walkTo(player)` and `player:walkTo(oak)`
  use grid cells. They traverse Z then X and stop one tile short of an actor.
  Supply intermediate tiles for obstacles. Check the returned boolean and
  reason. A blocked NPC route or 90 ticks without player progress returns
  `false, "blocked"`. `oak:face(1)` turns down.
- `Q.walk(actor, {Patrol.Move.up(2), Patrol.Move.right(1)}, 240)` starts a finite
  sequence on an actor handle and holds directional input while it runs.
  To synchronize an escort, start `actor:Play(Patrol.Move.sequence(steps))`,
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
- On completion, errors, warps, route changes, new games, save loads or
  `Q.cancel()`, the manager releases NPC control, menu suppression and
  automatic reload deferral. Native UI already opened can finish normally.
  Mechanical waits fail after 1800 ticks. Interactive waits remain silent
  until the user responds.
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

The [storage helper](../../mods/scenario-kit/storage.lua) composes feature
schemas into one Q1 save. Each feature can own its defaults and migration.

```lua
local storage = require("mods.scenario-kit.storage")
Q.state(storage({
    fishing = {
        fields = {count = "number"}, defaults = {count = 0}, version = 1,
        migrate = function(values, old)
            if old == 0 then values.count = math.max(0, values.count or 0) end
        end,
    },
}))
```

Read and write `Q.data["fishing.count"]`. Migrations receive local field
names, run on older nonempty saves and precede defaults. Newer save versions
block loading. Removed domains retain their raw records across saves and
reloads. Keep fields declared until their data has been migrated. Use
`flat = true` only to preserve existing unprefixed keys, as in
[Kanto](../../mods/kanto/campaign/save.lua). Pass a legacy decoder as the second
argument to `storage` for older non-Q1 payloads.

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

Initialization gets four million instructions. The game.new, save.load,
save.begin and menu.open handlers get one million each. Ordinary callbacks
still get 200,000.
Test the full quest snapshot and per-step callbacks separately.
For an existing namespace supply both `decode(bytes)` and `encode(data)`.
Empty bytes mean a new game. Hot reload keeps the current session.
Kanto retains `kanto-lab`, including unprefixed saves and the old
`waiting`, `done`, `carrying` and `delivered` markers.

Run `ctest --test-dir "$BUILD" -L kanto --output-on-failure` for every
Lua test in `mods/kanto/tests` after building with Lua 5.4. Run
`lua mods/scenario-kit/tests/quest_registry.lua` at the repository root for the registry. See the
[SDK test commands](../engine/lua_ui/README.md) for native and LuaLS checks.
Run `python3 tools/apigen.py` from Eidos after changing an embedded SDK adapter.

For the opt-in game test, use a desktop Lua build, extracted data and the
empty-party demo save in zone 391. The runner copies the save and Kanto into
a temporary directory. It sets fast-forward to 2× and drives the duel, the
counter, A on Oak and the Kanto Pokédex reward.

```sh
python3 tests/lua_quest.py --game "$GAME" --save "$SAVE" --data "$DATA"
```

Run these single-screen checks from Eidos with the same demo save and
FFmpeg on PATH. The journey uses two processes on one temporary profile.
It checks a saved trainer flag, a scripted badge award, a native Hall of Fame save,
a restart, Fly and the badge case. The round-trip pilot and the final command register Unova
in the test copy.

```sh
python3 tests/kanto_pilot.py --game "$GAME" --save "$SAVE" --data "$DATA"
python3 tests/kanto_journey.py --game "$GAME" --save "$SAVE" --data "$DATA"
python3 tests/kanto_card.py --game "$GAME" --save "$SAVE" --data "$DATA"
python3 tests/kanto_card.py --game "$GAME" --save "$SAVE" --data "$DATA" --second-region
```

The Pokédex test uses a disposable save. Run it with `--state pokedex` to
check that the National flag alone does not enable switching. Use
`--state regions` to test switching between two unlocked regions with Select.

```sh
python3 tests/lua_pokedex.py --game "$GAME" --save "$SAVE" --data "$DATA" --output "$SHOTS"
```

### Gifts, purchases and battles

- Call `Mod.Game.GivePokemon(species, level)` on an idle field. It returns
  `"party"`, `"box"` or `nil`. A full party redirects the gift to storage.
  The service registers a successful gift as caught and does not unlock the
  Pokédex screen. Mark the gift claimed on either success before yielding.
  `AddPartyMember` retains its existing party-only behavior.
- `Mod.Game.FieldTimer(centiseconds, completed, total)` shows elapsed time
  and progress in the C-Gear clock tab on the field and above the battle.
  Renew it every frame, including while the battle controls the player.
  Pass 0 to `total` completed stages, with `total` between 1 and 255.
- `Mod.Game.RecordBoard(title, subtitle, rows, headings)` shows a themed window with
  one to four records. Pass up to 47 bytes for each heading and a sequence
  of rows such as `{label="Singles", value="02:51.23", item=252, status="Received"}`.
  Labels allow 31 bytes. Values and statuses allow 23 bytes each.
  Optional `headings` contains four strings (up to 23 bytes each) for the label,
  value, primary item and bonus columns. In this layout every row also needs
  `bonusItem` (item ID) and `bonus` (up to 23 bytes). Set `claimed` and
  `bonusClaimed` independently to mark collected rewards. Both default to false.
  Call every frame while open. The result is the held button mask, or
  `nil` if unavailable. A tap or right click counts as B.
- `Mod.Game.FieldOverlay(data)` draws translucent rectangles over the live world
  for one frame in single-screen mode. Submit up to 512 records packed with
  `string.pack("<i2i2I2I2>I3B", x, y, width, height, rgb, alpha)`. Use a centered
  384 × 216 coordinate system. The screen height sets the scale. An empty
  string clears the effect. While visible the overlay consumes game input.
- `Mod.Game.LookShown()` tells whether the field is drawn with its look
  ([look.md](look.md)).
- `Mod.Game.ClockHour()` returns the hour (0..23) of the clock that lights the
  field. `Mod.Game.ClockWeekday()` returns its day of the week, from 0 (Sunday)
  to 6 (Saturday). `Mod.Game.ClockDay()` returns the local Gregorian day number
  (January 1, 1 CE is day 1). `EIDOS_RTC` fixes all three for tests.
- `Mod.Game.RepelSteps()` returns the steps left on the current Repel, 0
  without one or `nil` before a save loads. `Mod.Game.UseRepel(item)` takes a
  Repel, Super Repel or Max Repel from the Bag and starts it. It returns
  `false` while another one works. The
  [Repel prompt](../../mods/adventure/README.md) uses both.
- `Mod.Game.SetMoveReminder(true)` adds Remember to the party menu of each
  Pokémon with a move to relearn. It is off by default. A menu already full of
  field moves leaves it out.
- `Mod.Game.PlayCry(species)` queues one native cry. The last call in a frame wins.
- `Q.wildBattle(species, level, profile?, music?)` waits for a wild result and returns its
  outcome code or `nil` if no battle took place. Handle capture, escape and
  victory separately. A whiteout that changes zones cancels the scene.
  To request a native battle track, pass its sequence ID (1000..1299) as
  the fourth argument. Omit it for normal music selection. For asynchronous
  use see `Mod.Game.StartWildBattle(species, level, music?)` and `battle.end`.
- Register `Mod.OnFishingSlot(function(cast) ... end)` during setup to choose a
  slot for the [Adventure rod registry](../../mods/adventure/README.md#rods-and-shortcuts). The callback receives
  `rod`, `zone`, the raw table value in `weights`, and the native `roll` (0..99).
  Set `cast.slot` to 0..4. Leaving it unset uses the native distribution.
  A rod and zone without a row use the native game distribution, and so does
  the Super Rod in rippling water, where it reads the zone's separate table.
- Use [Battle Kit](../../mods/battle-kit/README.md) to compose a per-encounter
  profile. A profile can hide or reveal the opponent, provide four commands,
  track stock and resolve turns in Lua. [Kanto’s profiles](../../mods/kanto/systems/trainers/battles.lua)
  show the migration from the retired campaign-specific calls. There is no
  implicit profile. Use `catch.attempt` to protect a story opponent from capture.
- `Q.attachBattle(profile, onReturn?)` attaches a profile to a native cast from
  `encounter.wild`. It returns immediately. Refuse the roll if attachment fails
  and ordinary battles are forbidden. The callback receives the outcome after
  the field resumes, or `nil` for a missed bite. A zone change cancels it.
- A profile with `demo = true` uses temporary parties and returns `true` after
  the demonstration. To skip the partner and throw directly, use a trainer
  profile with release timing and a standard Ball. Instructor skin N requires
  a 256 × 128 LZ11 bitmap (4 bpp) at member 8N+1 of `a/0/7/3` and a 16-color
  palette at 8N+7. The instructor supplies the Ball and keeps the catch.
- `Q.dexPage(species)` opens the one-screen Pokédex entry until the player taps the open entry or presses A or B.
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
- With [Shop Kit](../../mods/shop-kit/README.md) registered, `Q.shop(prompt, offers)`
  opens the native Poké Mart for up to 40 single-unit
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
local Q = require("mods.scenario-kit.quest")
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

For a live outdoor view, put a camera in the first unit with
`string.pack("<BBI2I2I2i2i2", 5, 0, zone, tileX, tileZ, panX, panZ)`.
Use absolute matrix tiles and signed offsets in 1/256 tile units.
Keep the zone and tile fixed while panning to reuse the loaded map.
Palette index zero reveals the 3D view and clips sprites to the opening.
Labels and keycaps remain visible over the opaque frame. The player
stays in the original zone. Check for a nil mask if the map or GPU
renderer is unavailable.

Kinds 6–9 use the icon layout with a field sprite code and direction
(north, south, west, east respectively).

Native labels take four units. Pack each with
`string.pack("<BBBBi2i2I2I2I2c34", 3, scale, font, color, x, y, top, bottom, width, text)`.
The center is (x, y). Scale is 1–4. Select large (0), small (1) or medium (2)
NFTR text and a palette index for the foreground. Eidos uses the font's
shadow pixels, darker than light ink and lighter than dark ink.
A positive width limits the rendered width in pixels.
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
