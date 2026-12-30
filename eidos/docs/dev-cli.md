# Automating Lua mods with eidosctl

`./scripts/game/play` and `./scripts/game/eidosctl start` build the desktop game with Lua when needed.
Set `GAME` to skip this step. The session timeout starts after compilation.
Use Python 3.10+ and the
[extracted data](../../README.md) and a demo save. Run commands at the repository root.
A hidden session still needs SDL, a desktop and a GPU. It starts silently.
Only the optional local scenario runner needs a `lua` executable (5.4 or newer).

```sh
id=$(./scripts/game/eidosctl start | jq -er '.result.id') || exit 1
trap './scripts/game/eidosctl --session "$id" stop' EXIT
./scripts/game/eidosctl --session "$id" mods list
./scripts/game/eidosctl --session "$id" --mod kanto-lab wait 'Mod.Game.FieldReady()' || exit 1
./scripts/game/eidosctl --session "$id" pause
./scripts/game/eidosctl --session "$id" --mod kanto-lab player get
./scripts/game/eidosctl --session "$id" --mod kanto-lab npc list
```

## Select a session

`./scripts/game/play` starts a visible development session by default. `./scripts/game/play --dev` remains
an alias. Use `./scripts/game/play-test --frames 600` for a hidden, single-screen test
independent of the player's session. It uses a temporary copy of the demo save
or of `SAVE` if supplied. Use `./scripts/game/play-test --mods "$mods"` for a semicolon-separated
list of mod paths or `./scripts/game/play-test --dev` to enable the development bridge.
The launcher does not use terminal or agent IDs to decide visibility.

Use `./scripts/game/play --no-dev` to play privately. Running the game binary
directly also leaves the bridge disabled. For a visible background session,
use `./scripts/game/eidosctl --visible start`. Showing and hiding keep the process and pause state.

```sh
./scripts/game/eidosctl sessions
./scripts/game/eidosctl --session "$id" status
./scripts/game/eidosctl --session "$id" --mod kanto-lab npc list
```

Set `id` to the ID returned by `start` or `sessions`. Each launch gets a new
ID. The list includes each worktree path, visibility, state, PID and tick
when available. An unresponsive session is marked unavailable. An unknown
or expired ID fails without switching to another game.

Without an ID, commands only target this worktree's game and fail if it has
none. To reach a game in another worktree, supply `--session ID`. This
applies to reads, writes and `stop`.
Scenarios pin their target across calls. Commands and scenario files come
from the invoking checkout. Checkpoints belong to the selected game.
`start` always launches in the invoking worktree.

Each worktree gets one private Unix socket (0600) inside a directory under
/tmp (0700, keyed by user and resolved repository path). Processes running
as your user can control these sessions. No TCP port is opened.

`./scripts/game/eidosctl start` uses a disposable copy of the main checkout’s
`eidos/build-play/profile/saves/pokeblack.sav`. Set `SAVE` to choose another
source. Stopping this session removes the profile, its checkpoints and the socket.

`./scripts/game/play` keeps your game in `profiles/play`. Checkpoints require a disposable
profile. Use `SAVE=/path/to/pokeblack.sav ./scripts/game/play` for visible checkpoint tests,
or use `./scripts/game/eidosctl --visible start`. The launcher retains
`game.log` in the session directory for diagnostics. Mods are read directly from
the worktree. Editing them changes your sources.

## Campaign diagnostics

Start with the session ID returned by `start`. The default development session
loads Campaign Debugger for campaigns using Scenario Kit.

```sh
./scripts/game/eidosctl --session "$id" --mod kanto-lab debug
./scripts/game/eidosctl --session "$id" --mod kanto-lab debug why route22.boulder
./scripts/game/eidosctl --session "$id" --mod kanto-lab debug until 300 scene
./scripts/game/eidosctl --session "$id" --mod kanto-lab debug since 42
```

Use the snapshot's `cursor` in place of 42. A bounded run leaves the game paused.
Check `result.matched` and `result.reason` before continuing. `debug help` lists
the available events and commands. See the [debugger guide](../../mods/campaign-debugger/README.md)
for breakpoint timing, history limits, guard decisions and collision maps.

Use `debug diff mark` before a reproduction and `debug diff` afterward to
compare field summaries and campaign variables. Use `debug trace on [KEY]`,
`debug trace [CURSOR]` and `debug trace off` for a bounded change log sampled
each tick. Writes within one tick can coalesce. Read `source` on triggers
and `why` for the Lua registration site. Use `debug until 900 stall` to catch
600 ticks on the same non-interactive wait. This warning leaves the scene intact.

## Explore without battles

```sh
./scripts/game/eidosctl --session "$id" --mod kanto-lab explore on
./scripts/game/eidosctl --session "$id" --mod kanto-lab explore
./scripts/game/eidosctl --session "$id" --mod kanto-lab explore off
```

While exploration is on, the campaign starts no battle:

- wild Pokémon never appear in grass, caves, water or while fishing;
- trainers do not notice the player, whether they belong to the game or to the campaign;
- a trainer spoken to, a rival or a legendary plays its dialogue, then the scene
  carries on without an outcome. No win, loss, reward or money is recorded.

A gate that needs a victory stays closed. Use `quest` or `eval` to open it.
The mode is off by default, is never saved and turns off after a restart or a
reload of the mod. It also works on a visible `./scripts/game/play` session. It does not
stop battles started by a native script of the original game.

## Results and time

- Commands print one JSON response. Success returns `{"ok":true,"result":...}`.
  Failure exits nonzero and includes `error` and `timeout`. Put `--timeout 60`
  before a command to override the default 30 seconds. A timeout does not undo writes.
- `start` waits for the bridge. Use `wait` with a read-only Lua expression for
  game readiness. On timeout, check the expression and last result in the error. Polling does not advance a paused game. `step N` advances N
  mod ticks and leaves the game paused. `status` gives the tick, PID and window state.
- `--mod NAME` selects a namespace, display name or slot. The default is the
  first live Lua mod. Actor IDs belong to that mod.
- `mods reload NAME` runs the existing reload path immediately, even while
  paused. It returns after the entry and OnLoad finish. Step the game for zone
  callbacks. A rejected replacement leaves the previous instance running.
- `errors` lists current Lua diagnostics. `logs` returns the last 256 Lua log
  records, newest first. `events` returns the last 128 dispatched SDK events
  with sequence, tick, kind and name. Events skipped by the engine are absent.

## Runtime commands

The [Actors command](../../mods/actors/commands/npc.lua) reads the selected
mod's existing actor pool. Use `./scripts/game/eidosctl --mod kanto-lab npc list` for
native objects and Kanto avatars. Use `npc get ID` with a controlled actor's
local name. The target must have loaded `require("mods.actors.patrol")`.

```sh
./scripts/game/eidosctl player get
./scripts/game/eidosctl player money 500
./scripts/game/eidosctl bag add 17 2
./scripts/game/eidosctl bag count 17
./scripts/game/eidosctl party add 25 20
./scripts/game/eidosctl party list
./scripts/game/eidosctl party get 1
./scripts/game/eidosctl party set 1 hp 5
./scripts/game/eidosctl party heal
./scripts/game/eidosctl checkpoint create ready
./scripts/game/eidosctl player money 0
./scripts/game/eidosctl checkpoint restore ready
./scripts/game/eidosctl checkpoint list
./scripts/game/eidosctl eval 'return Mod.Game.GetPlayer().money'
```

On an idle field with Kanto loaded, run `./scripts/game/eidosctl eval 'return tp(473)'`
to start a transfer to Safrania. Check arrival with
`./scripts/game/eidosctl wait 'Mod.Game.GetPlayer().zone == 473'`. F1 accepts the same
call as `tp(473)`. Use a numeric zone ID from the loaded maps.

Party and box slots start at 1. Use numeric species and item IDs.
`party add SPECIES LEVEL` calls `Mod.Game.AddPartyMember`, which creates a
party record outside battle without registering a catch. `party set` writes
hp, level, item or friendship directly. A level write does not adjust experience.
Use `party add` for a new member with matching stats. `party heal` restores HP.
`party deposit SLOT [BOX]` and `party withdraw BOX SLOT` use the SDK's queued
transfers. Wait for the destination slot to contain the transferred member.

Create checkpoints on a quiet field. The game advances to finish a native save,
including the mods' save callbacks. Each named snapshot contains the disposable
`pokeblack.sav` and every [SDK state file](mod-state.md) for that save under
`saves/mods/<namespace>/pokeblack.bin`. For a campaign this is relative to its separate save folder, for example
`saves/campaign-kanto/mods/<namespace>/pokeblack.bin`. Saving and restoring
leave the source slot intact. The selection includes disabled mods.
`--mod` selects the Lua context for the readiness check only.

Restore stages the whole snapshot before replacing the files while paused.
It also removes state files created for this slot after the checkpoint.
The game restarts inside the same process, fires `save.load` and waits for the
player position. Both operations restore the previous pause mode. Wait for the
relevant NPC before testing a route. A missing or corrupt archive fails before
the live files change.

Only persisted progress is restored. Use `Mod.Storage` and save callbacks
for state that must survive a restart. Unsaved Lua variables, private files,
other slots, code, active battles, animations and the exact tick are outside
the snapshot. Checkpoints exist only for the lifetime of the test session.

## Walk to a tile

Pause on the field, then run `./scripts/game/eidosctl --session "$id" walk X Z`.
The engine drives the pad along X, then Z. It releases the direction on
entry and waits for the matching player step before turning or stopping.
The session stays paused. Coordinates must be in 0..32767.

- `arrived` means the target was reached on the same map.
- `blocked` means there was no progress for 90 ticks or the 10,000-tick
  limit expired. Inspect the current position before choosing a detour.
- `interrupted` means the field lost control, the zone changed, a trainer
  intervened or a debugger breakpoint fired.

The command follows straight segments. The Kanto test plans around terrain,
handles scripted interruptions and checks door destinations separately.

## Capture an interface

Drive one session and look at it. No restart is needed between two looks.

```sh
./scripts/game/eidosctl screenshot /tmp/shot.png   # the window as last shown
./scripts/game/eidosctl key A                      # A, B, X, Y, L, R, START, SELECT, UP, DOWN, LEFT, RIGHT
./scripts/game/eidosctl key L+R 30                 # a combination held for 30 frames
```

`key` returns after the release, so two calls never merge into one press. On a
paused game it advances by the hold plus 2 ticks and stays paused. These are
the game's buttons, not the keys of the PC keyboard. `screenshot` works while
paused. It overwrites the file.

For a scripted conversation, use the native input state after the approach.
`prompt` returns `message` (ready for A or B), `question` (the open menu ticket or zero), and `ending` (Hall of Fame input).
`prompt wait` waits for any of these on a running game. Check the ticket before answering a choice.
Use `native_prompt` to check the native field arrow, choice list or starter selection.

```sh
./scripts/game/eidosctl --session "$id" prompt wait || exit 1
./scripts/game/eidosctl --session "$id" key A
```

### Test saves

The demo save starts in the opening bedroom. Prepare a state once, export it,
then start from it. Wait for `Mod.Game.FieldReady()` before a warp or a save.

```sh
e() { ./scripts/game/eidosctl --mod kanto-lab "$@"; }
saves="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/eidos/build-play/test-saves"
```

This recipe puts the player in front of a Celadon slot machine, with a Coin
Case and 100,000 money. Press `key A` after the load to open the machine.

```sh
./scripts/game/eidosctl start
e wait 'Mod.Game.FieldReady()'
e eval 'return Mod.Game.Warp(584,4,10,3)'
e wait 'Mod.Game.Zone()==584 and Mod.Game.FieldReady()'
e bag add 444 1
e player money 100000
e save "$saves/casino"
e stop

SAVE="$saves/casino/pokeblack.sav" EIDOS_TEST_MOD_SAVES="$saves/casino/mods" ./scripts/game/eidosctl start
e wait 'Mod.Game.Zone()==584 and Mod.Game.FieldReady()'
e key A
e screenshot /tmp/casino.png
```

`save DIRECTORY` writes the native save and the mods' state files. It needs an
idle field, like `checkpoint create`. The export stays after the session and is
not tracked by Git. Create it again if a change makes it unreadable.

## Two kinds of scripts

`./scripts/game/eidosctl run path.lua` runs one chunk in the selected mod like `eval`.
It uses the live SDK, sandbox and instruction budget. Return one scalar, a
dense array or a string-keyed table. Empty tables become arrays. Read fields
from SDK proxies explicitly. Requests are limited to 64 KiB and replies to
256 KiB. Add a file to [commands](../tools/commands) to expose a new command
without rebuilding. Mods in this checkout can also provide
`mods/<id>/commands/<name>.lua`. Choose a unique command name. The client
reads the file only when invoked and passes a local string array named `args`.
The [quest command](../../mods/scenario-kit/commands/quest.lua) inspects the
selected mod’s existing manager through `Mod.Loaded`.

`./scripts/game/eidosctl --mod kanto-lab scenario path.lua` runs a **trusted local file** with
the system Lua interpreter. It has normal filesystem and shell access. Only
this runner provides Dev. It can span multiple ticks and reloads.

```lua
Dev.Pause()
Dev.Checkpoint("before")
Dev.Call("player", "money", 1234)
assert(Dev.Eval("return Mod.Game.GetPlayer().money") == 1234)
Dev.Restore("before")
Dev.Resume()
Dev.Call("wait", 'Mod.Game.GetPlayer().position ~= nil')
assert(#Dev.GetEvents() > 0)
```

Run `python3 eidos/tests/dev_cli.py` for the integration test. Set GAME to
override the default build-npc executable. The test copies Kanto, creates two temporary Lua probes,
changes the patrol, rejects a bad reload and checks recovery on the same PID.


Run `python3 eidos/tests/dev_sessions.py` to check launcher defaults, discovery,
selection and stale IDs. For new commands, follow the repository
[extension skill](../../.agents/skills/extend-eidosctl/SKILL.md).

## Inspect quest progression

Select a loaded mod that registered quests. These commands do not start a scene.

```sh
./scripts/game/eidosctl --mod kanto-lab quest list 1
./scripts/game/eidosctl --mod kanto-lab quest get parcel
./scripts/game/eidosctl --mod kanto-lab quest storage
```

- `list [PAGE]` reports 25 visible quests per page, the total and scene status.
- `get ID` returns the journal entry, or just ID and status for a locked quest.
  Unknown IDs fail.
- `storage` reports whether quest data loaded and whether the mod save matches
  the native save (`true`, `false` or `"unknown"`).
