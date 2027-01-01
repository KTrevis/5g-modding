# Lua mods and optional Yoga UI

Eidos Lua is an optional compiled extension. It groups the Lua runtime, the
game and NPC bindings, and the development console. The desktop wasm32
build uses `EIDOS_LUA_BRIDGE` to run Lua and Yoga on the host. The game
keeps ownership of actor handles, battle calls, rendering and saves.
On supported Unix desktops the bridge also builds the development endpoint
for [eidosctl](../../docs/dev-cli.md). A mod does not need that endpoint to run.

Run these commands from Eidos with the pinned Aletheia checkout next to
it, SDL 3.4+, CMake 3.24+, a C compiler and C++20. The first configure
downloads hash-checked Lua 5.4.8 and Yoga 3.2.1 archives.

```sh
cmake -S . -B build-sdk -DEIDOS_BOOT=OFF -DEIDOS_LUA_UI=ON
cmake --build build-sdk --target lua_ui_preview test_lua_overlay test_lua_runtime test_lua_game test_lua_objects
ctest --test-dir build-sdk -R '^lua_' --output-on-failure
```

Open `build-sdk/engine/lua_ui/layout.png`. The preview runs the SDK
loader and native panel renderer with an SDL debug font and sample bag.
It takes a single snapshot. Run the preview test again after editing.
The host polls scripts on its frame tick. The SDK-only option is
`-DEIDOS_LUA=ON` without `EIDOS_LUA_UI`. It needs no Yoga.

For map-scoped NPCs, dialogue, walking, rewards, battles and persistent
state, see [Lua quests](../../docs/lua-quests.md). To register a menu page, see
[Extending the pause menu](../../docs/lua-pause.md).

## Validate a mod without the game

After building `lua_ui_preview` above, install `uv` and `lua-language-server`
on PATH. Run the following from the Eidos checkout.

```sh
uv run --script tools/check_lua_mod.py /path/to/lua-only-mod
python3 tests/test_check_lua_mod.py
```

The first command validates one or more trusted Lua-only mod directories.
Pass dependencies along with the mods that use them. For a different build
directory, pass `--preview path/to/lua_ui_preview`. The command exits nonzero
for invalid manifests, missing entries, LuaLS warnings or errors, unresolved
dependencies, or errors during SDK initialization and cleanup.

The checker uses the [JSON schema](../../docs/eidos_mod.schema.json), the
[LuaLS definitions](../../sdk/lua/types) and the real loader. It stages
temporary copies of the manifest, Lua files, PNG assets and string catalogs.
It evaluates the entry and required modules with default settings, including
event registration and route validation. The checker executes trusted Lua
code. It does not run frames or test game data, map geometry, profile overrides
or deferred callbacks. Native code, rules, tables, overrides and legacy TXT
manifests are outside the checker’s scope.

## Test hot reload

Run `./scripts/game/play` from the repository root on macOS to load [Kanto](../../../mods/README.md).
The Lua-only checker above does not cover Kanto's map and item data.

For the regression test, set `DATA` to the extracted Pokémon Black data
directory and `SAVE` to a bedroom save in zone 391. The test uses an
isolated temporary profile and a copy of the save with two temporary Lua probes. It starts
the game with scripted inputs, introduces an invalid loop, verifies the
old callback still runs, restores a valid script and verifies cleanup
and clock continuity. It deletes the temporary profile on exit.

```sh
python3 tests/lua_hot_reload.py --data "$DATA" --save "$SAVE"
```

Add `--console` to exercise F1, both mod contexts, syntax errors, the instruction
limit and the alert in a window. Use `--window` to watch only the reload test
or `--game path/to/eidos` for another build.
Keep saves, extracted assets and personal mods outside version control.

## Lifecycle

Register each lifecycle callback once in the entry or a required module.

```lua
Mod.OnLoad(function(reason)
    print("Preparing", Mod.name, reason)
    Mod.Session.loads = (Mod.Session.loads or 0) + 1
end)

Mod.OnUnload(function(reason)
    print("Leaving", Mod.name, reason)
end)
```

1. The runtime prepares a separate state, copies session scalars, runs the
   entry and calls `OnLoad("load")` or `OnLoad("reload")`. A failure discards
   this candidate without calling its unload handler.
2. On success, the old instance receives `OnUnload("reload")`. Its session
   has already been copied. Cleanup always releases its avatar, UI and
   subscriptions, even if the callback raises an error.
3. The new instance takes over. Perform game writes in active callbacks.
   Both lifecycle handlers run under the instruction limit with game
   writes disabled.
4. Disabling an active mod calls `OnUnload("stop")` and clears its session.
   A failed reload never unloads the active instance.

## Mod entry point

In an installed copy of K5, put personal mods in `mods/<id>/` under the
K5 data folder and restart the game. The launcher manages `.mods/`.
For development with `./scripts/game/play`, use `mods/<id>/` at the repository root.
When launching the Eidos binary directly, pass the mod directory to `--mod`.
Declare `"lua": "main.lua"` in [eidos_mod.json](../../docs/mods.md#the-per-mod-manifest).
Legacy `eidos_mod.txt` accepts `lua = main.lua`.
The original `ui_lua` spelling remains an alias. Use one declaration.
A mod can also declare native code. Each loaded mod gets its own state.
The loader tears it down on disable. A failed initial load stays registered
so a corrected script can load on the next poll.

```lua
local step = require("step") -- step.lua beside main.lua returns a number
Mod.OnFrame(function(frame)
    Mod.Session.count = (Mod.Session.count or 0) + step
end)
```

- The SDK evaluates the entry at load time. It checks files every 12 ticks.
  A valid replacement takes over together with its callback and UI.
  A failed evaluation leaves the previous instance running. A callback
  error disables that callback until the next successful reload.
- Call `Mod.DeferReload(true)` to preserve a running coroutine during source edits.
  Call `Mod.DeferReload(false)` when the scene ends or is cancelled. Manual
  reloads and unloading remain immediate. A frame callback error clears the deferral.
- Use one frame callback per mod. Mod.name and Mod.namespace come from
  the loader. Mod.GetString(key) resolves the mod's localized strings,
  falling back to the key.
- Mod.Session copies string-keyed booleans, numbers and strings across
  reloads. It is cleared on unload. Use Mod.Storage for persistent data.
- Use `require("maps.route")` during initialization for `maps/route.lua`.
  Names have up to 120 ASCII characters. Separate nonempty parts with dots.
  Each part accepts letters, digits, underscores and hyphens. Do not use
  symlinks. The loader accepts up to 512 text Lua files including the entry,
  each up to 64 KiB. It polls up to 32 files every 12 ticks in rotation.
  Restart K5 after a manifest change. The repository launcher
  watches manifests and reloads changed Lua mods automatically.
- Use trusted local scripts. The runtime provides Lua's basic functions
  except load, loadfile, dofile, pcall, xpcall, collectgarbage and metatable
  access. It also provides math, string, table, utf8 and coroutine.
  Resume a coroutine from a live callback. Yield inside the coroutine,
  never directly from the callback. Each resume has an instruction limit.
  The Lua allocator caps each state at 8 MiB. The instruction hook limits
  entry evaluation and each callback. These limits are not a security sandbox.

## Source libraries and public data

A library supplies code to its consumers. Give it a JSON manifest with an
earlier load order than the consumers. It occupies one loader slot and has
no entry file, VM, callbacks or save of its own.

```json
{"id": "support", "library": "lua", "order": -100}
```

Declare the dependency in the consumer's manifest.

```json
{"id": "example", "lua": "main.lua", "dependencies": ["support"]}
```

In the consumer's `main.lua`, use `require("mods.support.maps.route")` to
load `maps/route.lua` under the support directory. The `mods.` prefix selects a declared dependency by manifest ID.
For dotted IDs the longest declared match wins. The code runs in the consumer's VM with the consumer's `Mod`
table and storage. Unprefixed `require` calls still resolve in the consumer's
directory. Use `require("mods.support.other")` for further files from the dependency.

Use `dependencies` for mandatory providers. For features that use a library
only when installed, declare optional imports on the source that calls
`require`. This example accepts any release of Actors and Battle Kit from
1.2.0 up to, but excluding, 2.0.0.

```json
{"id":"helpers","library":"lua","order":-100,"luaImports":{"actors":"*","battle-kit":"1.2.0"}}
```

Check `Mod.HasLibrary("battle-kit")` at initialization before using an
optional feature. A direct import fails on a missing or incompatible release.
A version constraint can also accompany a mandatory dependency. Each
component of a release is an integer from 0 to 65535.
The repository launcher looks for mandatory libraries under the local `mods/`
directory by manifest ID. It visits dependencies first and respects explicit
paths. Ambiguous IDs, missing providers, cycles and conflicting load orders
stop launch. It downloads nothing. For direct binary or preview launches,
supply every provider before the consuming VM starts. A library may import its own files and declare imports for its
submodules. The consumer must declare any provider it imports directly.
Two libraries can refer to each other from independent modules. Loading a
file recursively during its own initialization raises a cyclic require error.

Imports are available only during initialization. They share the consumer's
module cache, file limits, path validation and hot reload. Editing an imported
file reloads every consumer that loaded it. A failed reload keeps the last
working instance. Pass library folders along with the consuming mods when
running the Lua validator. A required file receives the requested module
name as its first argument (`...`). Tools can inspect existing exports via
`Mod.Loaded["mods.support.maps.route"]` during gameplay. Editing that table
does not invalidate the private module cache.

A library can call `Mod.Field.Register(hidden, interact, update)` once per
consumer at initialization. The first two handlers accept an event and
return whether to hide an object or consume an interaction. The update runs
after actor movement. `Mod.Storage.SetBlocked(true)` suppresses gameplay
callbacks and rejects saves while a mod recovers from a storage error.
Call it with `false` once recovery succeeds.

For public data between separate VMs, publish a string under a topic.
Readers get a fresh list in load order, including their own publication
if present. The source is the writer's state namespace. Strings can contain
zero bytes. Define the format in the publishing mod and validate it in readers.

```lua
Mod.Publish("example.score", "12")
for _, entry in ipairs(Mod.Published("example.score")) do
    print(entry.source, entry.data)
end
Mod.Publish("example.score", nil) -- withdraw
```

Each mod can publish 16 topics of 1–64 bytes each. A topic cannot contain
a zero byte. A payload is limited to 256 KiB. A new string replaces the
previous one. Publications stay in memory until withdrawn, replaced or
unloaded. A successful reload swaps all publications at once. Data published
during initialization becomes visible after the new instance takes over.
Readers never call into another mod's VM.

## Gameplay scripts

The only global for Eidos is `Mod`. For older scripts, replace the global
`Game` with `local Game = Mod.Game` and use `Mod.UI.CreateFrame` and
`Mod.UI.Parent` in place of `CreateFrame` and `UIParent`. The old `SDK`
table is private. All examples below use local aliases.

A mod can run entirely without widgets. Register handlers in the entry file
or in a module loaded with `require`. The loader replaces all subscriptions
together on a successful reload. A failed reload keeps the last working ones.

```lua
local Game = Mod.Game
Mod.On("route.change", function(event)
    print("Zone", event.zone, "party size", Game.PartyCount())
end)

Mod.On("money.change", function(event)
    if event.delta > 0 then event.delta = event.delta // 2 end
end)
```

- [Game and event types](../../sdk/lua/types/game.lua) list all supported
  names, fields and constants. Add `sdk/lua/types` to LuaLS's
  `workspace.library`. Regenerate with `python3 tools/apigen.py --aletheia ../aletheia`.
- Lua receives local events after native and Wasm mod handlers, in Lua
  mod order, then registration order. Up to 128 subscriptions per mod.
  A callback cannot re-enter its own mod. Return `true` or
  `Game.EVENT_REFUSE` to refuse a refusable event.
- Only fields marked writable are copied back. Arrays start at 1.
  Invalid numeric writes discard the handler's payload changes and disable
  that handler. Calls already made to the SDK are not rolled back.
- Game queries work at load time. Use callbacks for mutations, including
  `Game.RunScript`. This prevents a broken reload from modifying the game.
  Scalar results keep the SDK's integer conventions, including 0 for false.
  A C output parameter becomes the return value, or nil on failure.
  Void calls return 0. An unavailable service returns nil.

### Game objects

Use `Mod.Game` for objects, functions and constants. Raw C references
stay internal to the runtime. [Object types](../../sdk/lua/types/objects.lua)
and the [generated fields](../../sdk/lua/types/game.lua) provide completion.

```lua
local Game = Mod.Game
Mod.On("route.change", function(event)
    local player = Game.GetPlayer()
    local pos = player.position
    if pos then print(event.zone, pos.x, pos.y, pos.z) end
    for _, mon in ipairs(Game.GetParty()) do
        print(mon.species, mon.level, mon.hp, mon.maxHp)
    end
end)
```

- Lua slots and box numbers start at **1**. Content IDs and event
  payloads keep the game's values. Use `Game.GetPartyMember(1)` to
  access the first member.
- `Game.GetBoxMember(box, slot)` and `Game.GetBattler("opponent", slot)`
  return nil for missing records. The other battle side is `"player"`.
  `Game.GetBox(box)` returns a sparse slot table. Use `pairs` or iterate
  1 through 30. A battle uses a separate copy of each Pokémon.
- Pokémon properties read live data. The SDK checks the slot and
  personality again before each operation. A stale record returns nil on
  reads, rejects writes and reports false from `mon:IsValid()`. Refresh the
  list after a party change. Keep scalar data in `Mod.Session`, not objects.
- In a callback, set `mon.hp` (0 through maxHp), `mon.level` (1 through
  100) or `mon.item`. Boxes derive level from experience and have no
  current HP. Outside battle, `exp`, `friendship`, `move1` through
  `move4` and `pp1` through `pp4` are writable. Level writes change
  the level field only. To recalculate party stats from experience,
  update `mon.exp` and call `mon:Recalculate()`. An invalid property
  write raises a Lua error.
- `mon:ToBox(box)`, `mon:TakeItem()`, `mon:Withdraw()` and `mon:Release()`
  return whether the SDK accepted the request. The game applies queued
  changes at a quiet moment. Release permanently removes a Pokémon.
- `Game.GetPlayer()` exposes money, zone, badges, the SDK profile name
  (possibly empty) and a position snapshot or nil when off the field.
  Only money is writable. `Game.GetInventory():Count(id)` returns nil if
  the bag is unavailable. The inventory methods `:Add(id, count)` and
  `:Remove(id, count)` default to one and return a boolean. Removal fails
  without changing the bag when the requested quantity is unavailable.
- `Game.GetSpecies(id)`, `Game.GetItem(id)` and `Game.GetMove(id)` expose
  read-only data, or nil if unavailable. Species stats are base values.
- `Game.FieldReady()` checks for an idle field with no queued messages.
- `Game.OpenStarterCase()` opens the case on the idle field, skipping the gift letter.
  Set the three species in `starter.choices`. Poll `Game.TakeStarterChoice()`
  until it returns the selected slot (1–3) once. Award the Pokémon separately.
- `Game.StartWildBattle(species, level)` queues one native wild encounter
  on the idle field. Use a positive integer species ID (u16) and integer level
  1–100. Invalid arguments raise an error. The call returns false for a
  species above the configured limit (default 649), when unavailable, busy,
  or no party member can battle. Register `battle.end` before requesting
  the battle. Track an accepted request and read `event.outcome` when
  `event.wild == 1` (`Game.OUTCOME_WIN`, `OUTCOME_LOSS`, `OUTCOME_FLED`,
  `OUTCOME_CAUGHT` or `OUTCOME_DRAW`). Wait for `Game.FieldReady()` before
  starting another scene. Defeat uses the ordinary whiteout sequence.
- `Game.CopyTrainer(name, source, slots, lines, class?, seed?)` appends a trainer
  with the source record's AI, items, prize and intro class (overridable).
  The personality seed defaults to the source trainer ID.
  Select 1–6 one-based party slots, repeating slots if needed. Supply speech
  keyed by kind (1 required for defeat, 17/19/20 optional in battle). Cache
  the returned ID for this session. Returns nil and "unavailable" on failure.
- `Game.DefineTrainer(name, class, party, defeat, ai, rate)` returns a new
  single-battle trainer ID or `nil, "unavailable"`. Call it once per opponent
  from a live field callback. Cache this ID only for the current mod session.
  Each of the 1–6 party rows contains species, level, reserved ability ID and
  1–4 moves. Set the exact ability ID through `battle.trainer_mon`. The basic
  AI flags range from 0 to 7. Base prize money is four times the rate
  (0–255) times the last Pokémon's level. The record, party, name and defeat
  line are added together in the mod's memory layer. IDs stop at 1299 to
  avoid the daily flag range. Use mod-owned flags for defeated state.
- `Game.StartTrainerDuel(id, name, class?)` queues a single trainer encounter
  using a valid trainer row and optional class override. Use `battle.trainer_mon`
  to change its party. After `battle.end` both outcomes return to the field
  without a blackout. `Game.HealParty()` restores the party on the idle field.
  `Game.GivePokedex()` unlocks the party and Pokédex menu buttons, marks the
  Dex obtained and registers the current party. Use `Game.NationalDexSet()`
  separately to include species outside Unova.
  These scene calls require live callbacks and return false while busy,
  except for the choice poll which returns nil.
- `Game.ShowReward(sprite, title, subtitle?, jingle?)` runs the one-screen key-item
  animation for at least 180 game ticks (3 seconds at normal speed). Call it from a live callback on an idle
  field. It returns false when busy or the ID is out of range. It grants
  nothing. The default item jingle is 1302. Pass 1303 for key items,
  another music effect (1300–1330), or 0 for silence. If the field music
  slot is already occupied, playback is skipped. Wait for `Game.FieldReady()`
  before continuing the dialogue. It waits for the animation, the end of
  the jingle and the return of field music. If the audio system stays busy
  or never signals the end of the jingle, the card stops waiting for audio
  after 600 ticks and requests restoration of its saved track.
  Use an item ID, `"pokedex"`, `{species = 25}`, or
  `{width = w, height = h, rgba = bytes}` (1–96 pixels per side, RGBA8
  rows from top to bottom). Each caption accepts up to 63 UTF-8 bytes
  without NUL. For example, `Game.ShowReward(627, "Oak's Parcel", "Key Items", 1303)`.
- `Game.HoldDirections(direction?)` overrides the D-pad for the next game frame.
  Omit the direction to stop, or use 0 up, 1 down, 2 left, 3 right.
  Call it from a live callback on each tick of a cutscene walk. Stop calling
  it to resume held directions. Leave it off during menus and yes/no choices.
- `Game.ShowMessage(text)` submits a message to the SDK. It cannot
  guarantee display. `Game.Ask(text, tag)` queues a yes/no question and
  returns a ticket or nil. Match `event.ticket` in `Mod.On("confirm.done", ...)`.
  The answer is 1 for yes and 0 for no. Messages accept up to 512 UTF-8 bytes
  and the game displays at most 128 code units.

The build embeds [objects.lua](../../sdk/lua/objects.lua) into the runtime.
After editing this SDK file or the ABI, run the generator above and rebuild.
Mod scripts still reload without rebuilding.

### Field scripts and battle effects

`Game.RunScript(id)` queues an existing field script when the field is ready.
Use a valid script ID for the current map. Match completion by ticket.
The job belongs to the game and can outlive a Lua reload.

```lua
local Game = Mod.Game
local function startScript(id)
    Mod.Session.ticket = Game.RunScript(id)
end

Mod.On("script.done", function(event)
    if event.ticket == Mod.Session.ticket then
        Mod.Session.ticket = nil
        print("Finished", event.script_id)
    end
end)
```

To inspect individual commands use `Mod.OnScript("field", opcode, callback)`
or `"battle"` for the effect VM. The callback receives a command copy.
Its `pc`, `opcode` and `nargs` are read only. Use `GetU8`, `GetU16`,
`GetU32` and the matching setters with **zero-based byte offsets**.
Values are little-endian. Out-of-bounds accesses reject the handler's changes.
Return `Game.SCRIPT_REPLACE` or true to skip the game's implementation.
Returning nothing lets the game execute the edited command.

### Persistence

`Mod.Storage.InStep()` returns true for matching game and mod saves, false
for a mismatch and nil if the relationship is unknown. Check the current
mod separately from the shared save event.

`Mod.Storage.Load()` reads the SDK state for this save and namespace.
It returns a binary string, an empty string on a new save, or nil on
failure. `Mod.Storage.Store(bytes)` returns a boolean and accepts up to
64 KiB. Call it from a callback such as `save.begin` to participate in the
SDK's save cycle. It replaces the entire payload. Native code and Lua in
a hybrid mod share this payload and must agree on its format.

## UI extension

`Mod.UI` is absent in builds without the UI extension.

```lua
local UI = Mod.UI
if UI then
    local label = UI.CreateFrame("Text", nil, UI.Parent)
    label:SetStyle({width = 120, height = 16})
    label:SetText(Mod.name)
end
```

- Use `UI.CreateFrame(kind, nil, parent)` with `UI.Parent` or another widget.
  Kinds are Frame, Panel, Text and Texture.
- SetStyle accepts numeric width, height, padding, gap and flexGrow,
  plus flexDirection (row or column), flexWrap (wrap or nowrap) and
  alignItems (flex-start, center, flex-end or stretch).
- SetText accepts up to 255 UTF-8 bytes. Give text and images explicit
  dimensions. Contents clip to the box.
- SetTexture accepts `game://ui/icons/bag` or `game://ui/icons/back`.
  The host resolves these at draw time. Missing images draw nothing.

### Mod PNG images

With the UI extension, put a PNG in the mod directory and load it once.
Coordinates are canvas pixels relative to the safe area's top left.

```lua
local assets, ui = Mod.Assets, Mod.UI
if ui then
    local image = assets.loadImage("assets/emblem.png")
    local badge = ui.drawImage(image, 12, 8)
    badge:SetPosition(24, 16)
    badge:SetVisible(true)
end
```

- Use a relative path with forward slashes and a lowercase `.png` suffix.
  Hidden components, parent traversal and symlinks below the root are refused.
  Missing, invalid and oversized files raise a Lua error.
- Use non-interlaced RGB or RGBA (8 bits per channel) or indexed PNG
  (1, 2, 4 or 8 bits). Each side is limited to 256 pixels and the file to 512 KiB.
- Each call decodes a new image. Reuse it across widgets. Reload the mod
  after editing a PNG. Only Lua source changes trigger automatic reload.
- `drawImage` creates a persistent Texture at native size. Move it with
  `SetPosition(x, y)` (each axis from -8192 to 8192), or hide it with
  `SetVisible(false)`. Hidden widgets take no layout space. The tree allows
  512 widgets including the root. Avoid creating widgets on every frame.
- For a layout-managed Texture, call `texture:SetTexture(image)` and
  set the widget dimensions. The widget retains the image until replaced.

## Zone scripts

Register one callback per zone per mod at load time. The SDK calls it on
the first ready field tick of each visit, before `Mod.OnFrame`. The current
zone counts as a new visit when loading a save or reloading the mod.
A menu or battle in the same zone does not restart the script. Zones
without native NPCs work too.

For NPC movement, add `"actors"` to your manifest dependencies. Load
[Actors](../../../mods/actors/patrol.lua) before the consuming mod. The
consumer owns the actor pool, route progress and save namespace.

```lua
local Game = Mod.Game
local Patrol = require("mods.actors.patrol")

Game.OnZoneEnter(391, function(zone)
    local iris = Patrol.SpawnNPC({id="iris", zone=zone, sprite=4, x=3, z=4})
    if not iris then return false end
    iris:Face(3)
    return true
end)
```

The callback receives the zone ID (integer, 0..65535). Return nothing or
`true` to finish setup. Return `false` to retry on the next ready tick,
for example when a tile is occupied. Release any actors already created
before requesting a retry. An error is reported once for that visit.

The callback runs as soon as the new map is loaded, before the entrance fade
and door animation, so its actors are visible from the first frame. During
that animation, `FieldReady` is false. Spawning, facing, tile barriers and
`MoveProp` work. Routes, native actors, sight and the camera wait until the
player has control.

## Field actors

Use a live callback or the F1 console in the mod's tab. After the
`OnZoneEnter` example above spawns Iris, try these expressions one at a time.

```lua
Mod.Loaded["mods.actors.patrol"].ListNPCs()[1]
Mod.Loaded["mods.actors.patrol"].GetNPC("iris"):Inspect()
Mod.Loaded["mods.actors.patrol"].GetNPC("iris"):Face(1)
Mod.Loaded["mods.actors.patrol"].GetNPC("iris"):Run(2, 1)
Mod.Loaded["mods.actors.patrol"].GetNPC("iris"):Teleport(3, 4)
```

- `ListNPCs()` returns detached records for native grid actors and this mod's
  avatars. The player, rail objects and other mods' avatars are excluded.
  Use `object` to identify a native actor within a zone. Inspecting the list
  leaves the game's movement routines in control.
- `SpawnNPC({id="iris", zone=391, sprite=4, x=3, z=4, dir=1})` creates a
  temporary avatar. `ControlNPC("guide", 0)` takes exclusive control of an
  idle native object. Both return an actor or `nil, reason`. A mod-local
  ID is a unique string of 1–64 bytes. There are 32 control slots across
  mods, including up to 16 avatars shared with the other avatar services.
  The game reserves eight free field records.
- Set `nextZone` on a spawned avatar to carry its reference and active route
  across one walking boundary into the named zone. Both zones must share
  the field. Warps still release the avatar.
- `GetNPC(id)` looks up a live reference. `:Inspect()` returns its ID, kind,
  field object, zone, tile coordinates x/y/z, direction, state, current
  one-based step, completed tiles or wait ticks and in-flight flag `moving`.
  Directions 0, 1, 2 and 3 mean up, down, left and right.
- `:Play(Move.sequence({Move.right(2), Move.wait(30), Move.run(2, 2)}))`
  replaces a route at a tile boundary. `:Run(dir, tiles)` schedules one run.
  The runtime advances routes before the mod's frame callback, including
  routes started from the console. `:Pause()` allows the current tile to
  finish. `:Resume()` continues. `:Face(dir)` turns the actor.
  For stationary trainers, use `:SightDistance(range, dir?)` and then
  `:ApproachPlayer(range, dir?)` inside a [quest scene](../../docs/lua-quests.md).
  A successful `:Teleport(x, z)` cancels the route.
- For a spawned avatar standing just south of a building entrance, call
  `:Face(0)` and then `:OpenDoor()`. The game plays the native animation
  and sound. Wait for the door to open, then walk up one tile. This step
  can enter the blocked threshold. The avatar disappears and the door
  closes. Call `:Despawn()` after the closing animation to release the model.
  The player enters separately through the normal warp.
- To come out through a north door, spawn the avatar facing north on the
  clear tile immediately south of it. Call `:ExitDoor()` in the same frame.
  This hides the avatar at the threshold. Wait for the opening animation,
  then walk down one tile. The avatar appears and the door closes behind it.
- Loops and plain step lists retry a blocked tile every 15 active game ticks.
  The actor keeps its progress indefinitely. Pausing suspends the countdown.
  One-shot sequences and `:Run()` stop at the last reachable tile by default.
  Override the default with `:Play(plan, {onBlocked = "wait"})` or
  `:Play(plan, {onBlocked = "stop"})`. Waiting emits no completion events.
- Commands return `true` on acceptance or `false, reason`. Retry `busy` on a
  quiet field and `moving` at a tile boundary. Spawning, teleporting and
  each tile command check terrain, height, map boundaries, occupancy and
  reserved destinations. Teleport checks only the destination. Explicit
  movement can leave the native AI's roaming radius.
- `:On("movement.done", callback)` fires once per action, including waits.
  `:On("sequence.done", callback)` fires once at the end of a one-shot route
  or when a collision ends a route. Each listener receives `(actor, result, step)`,
  where `result` is `"done"` or `"blocked"`. Registering again replaces the
  listener. Cancellation
  and invalidation do not emit completion events.
- `Patrol.DespawnNPC(object)` removes an idle native NPC by its zone-local object
  ID (0–32767) after `FieldReady()`, even when movement is paused. It returns
  `true` on success, `false, "busy"` while moving or controlled, and
  `false, "stale"` for absent or excluded objects. Repeat on each visit
  if the NPC should stay absent. The player and rail objects are excluded.
- `:Despawn()` removes a controlled actor on the idle field at a tile boundary.
  Success invalidates the reference. The map can recreate native NPCs on re-entry.
- `:Stop()` removes an avatar or returns a native actor at its current tile
  to the game's movement routine. Game scripts take priority and can revoke
  native control. Check `:IsValid()` before reuse. Zone changes outside `nextZone`, save loads,
  successful reloads and unloading release actors. A rejected reload leaves
  the live instance and its actors intact.

### Optional per-save avatar state

By default the SDK stores nothing. At a tile boundary, `:Snapshot()` returns
a binary string with the avatar ID, sprite, zone, tile and facing. Native
actors, callbacks and route progress are excluded. For a mod that dedicates
its entire storage payload to one avatar, these operations save and restore
it on separate runs.

```lua
-- In a live callback, e.g. after sequence.done
local iris = Patrol.GetNPC("iris")
local bytes = iris and iris:Snapshot()
if bytes then assert(Mod.Storage.Store(bytes)) end

-- On a later run, once the saved zone is ready
local saved = Mod.Storage.Load()
if saved and #saved > 0 then
    local actor, reason = Patrol.RestoreNPC(saved)
    if not actor then print(reason) end
end
```

Restore checks the zone, ID and destination again. Handle `zone`, `busy`,
`duplicate`, `blocked`, `invalid` and `full` before retrying. To keep other
mod data, include length-prefixed snapshots in the mod's own save format.
See [Persistence](#persistence) for the shared 64 KiB limit.

Run `python3 tests/lua_npc.py --game "$GAME" --data "$DATA" --save "$SAVE"`
with a window-capable development build and the zone 391 demo save. The
test uses a private profile, warps to zone 390, then restarts the game.

## Field patrols

Register the patrol with `OnZoneEnter`. Give the avatar a unique ID and
an absolute starting tile. If the tile is occupied, return `false` to retry.

```lua
local Patrol = require("mods.actors.patrol")
local Game, Move = Mod.Game, Patrol.Move
local route = Move.loop({
    Move.right(3), Move.wait(60),
    Move.left(3), Move.wait(60),
})

Game.OnZoneEnter(391, function(zone)
    local guard = Patrol.SpawnNPC({id="guard", zone=zone, sprite=4, x=3, z=7})
    if not guard then return false end
    if guard:Play(route) then return true end
    guard:Stop()
    return false
end)
```

Walk counts are tiles. Wait counts are game ticks. Use `up` and `down`
for the Z axis. A loop must return to its starting tile. Constructing it
at load time lets the SDK reject an open loop before replacing a running
mod. `:Play()` checks absolute coordinates against the actor's current tile.
Use `Move.sequence({...})` for a one-shot route that holds the final tile.
See the [field tests](../../tests/lua_npc.py) for blocked routes and retries.

## In-game Lua console

Press **F1** to toggle the console, or click the top-right alert. The number
counts mods with an unresolved load or callback error. A failed reload keeps
the previous instance running. A callback error disables that callback.
Saving a corrected script clears the alert after a successful reload.

To teleport, stand still on the field, select any live Lua mod tab, enter
`tp(473)` and press **Enter**. Close the console with **F1**. With Kanto
loaded, this takes you to Safrania. Replace 473 with a numeric zone ID from
[maps/zones.json](../../../maps/zones.json). The command uses the loaded
zone's start position and returns `true` when the transition starts. Battles,
active events, missing zones and rail maps prevent the transfer.

- Click a mod tab or use **Left/Right** to see only that mod's entries.
  **F1** reopens the last selected tab. Clicking the alert opens the first
  mod with an unresolved error. A red tab with **!** marks each affected mod.
  Commands run in the target mod's live Lua state and can change it. Each mod
  keeps its own draft and command history.
- Enter an expression such as `Mod.Session` or a statement and press **Enter**.
  Tables show up to 32 fields. Commands use the same sandbox, memory limit
  and instruction budget as callbacks. Command errors stay in the log.
- Use **Tab** to complete a dotted SDK name, **Up/Down** to recall commands,
  and **Escape** to close. Each mod keeps 32 commands of up to 511 bytes.
- Scroll with the wheel or **Page Up/Down**. Drag the lower-right corner to resize.
- The last 256 entries include commands, results, errors and `print` output
  with source locations when available. Long entries are truncated.
