# Campaign Debugger

Use [eidosctl](../../eidos/docs/dev-cli.md) with a Scenario Kit campaign.
[Register the debugger](../../eidos/docs/lua-quests.md#register-scenario-services) before loading scenes.
The default development launcher includes this optional Lua library.
It keeps a separate ring of 128 events in each campaign VM. It writes no save data.
The non-development launcher skips directories marked `.dev-only`.
For a custom mod list, include the library explicitly.

## Walk without battles

`./scripts/game/eidosctl --session "$id" --mod kanto-lab explore on` stops wild Pokémon,
trainers and scripted fights until `explore off`. See the
[CLI guide](../../eidos/docs/dev-cli.md#explore-without-battles).

## Play through the Kanto League

Run `python3 eidos/tests/kanto_badge.py` from the repository root with the
[development prerequisites](../../eidos/docs/dev-cli.md). The test starts its
own hidden single-screen session with an empty disposable save. It needs the
worktree's session slot to be free. It stops that session on exit.
The default route ends when the Hall of Fame save confirms the title.
Pass `--badges N` (1 through 8) to stop before the League. For example,
`python3 eidos/tests/kanto_badge.py --badges 4` stops after Erika.

Run `python3 eidos/tests/kanto_stability.py --output eidos/build-play/kanto-runs`
for ten fresh campaigns. Use a new directory each time. Each seed has its
own log and disposable profile. A failed run fails the batch. Use `--jobs 2`
to run two sessions at a time, or set `--runs` and `--first-seed` to select
a range. The default uses one session at a time and seeds 1 through 10.
Replay one with `python3 eidos/tests/kanto_badge.py --seed 3`. This seeds
the campaign's Lua random generator, including the Vermilion puzzle.
Native game randomness and timing can still vary.

For a focused rerun, save the checkpoints during a first run and then
point the test at the previous gym. Use a fresh output directory for each
set. Existing badge directories are never overwritten.

```sh
runs=$(mktemp -d)
python3 eidos/tests/kanto_badge.py --checkpoints "$runs"
python3 eidos/tests/kanto_badge.py --resume "$runs/badge-4" --badges 5
python3 eidos/tests/kanto_badge.py --resume "$runs/badge-8"
```

Each checkpoint includes the game's native save, mod files and the expected
position and badge mask. The test restores a private copy and checks both
the native and campaign badges before moving. Regenerate saves
after changing maps or save schemas. A resumed run tests only the remaining
route. Use a clean run without checkpoints to check uninterrupted progression.

By default the bot skips routine frame presentation. Input, UI callbacks,
game logic and the DS display capture still run. Use `--reference` to keep
normal fast-forward rendering when comparing a failure.

The bot uses the controller for the introduction, walking, doors and dialogue.
It reads terrain from the Kanto maps and recalculates the path around obstacles.
Each walk waits for the destination tile. The bot tries a detour first and
retries a blocked corridor up to three times. It checks the destination map
after a door and waits for the matching native menu ticket before choosing.
The [test fixture](../../eidos/tests/kanto_badge.lua) skips random encounters
and simulates wins against Marowak and Snorlax. It returns a win for
trainer challenges unless the test sets
`Mod.Session.nextLoss` for one challenge. Trainer sight and campaign scripts
stay active. The test skips the battle engine, including battle events, damage,
experience and money.

| Stop | Checks |
| --- | --- |
| Brock | Starter, rival, parcel, recovery at the Pewter Center after a loss, no duplicate TM on repeat conversation |
| Misty | Mt. Moon, Helix Fossil, Route 4 ledge and Cerulean Gym |
| Lt. Surge | Nugget Bridge, Bill, ticket, burglary, S.S. Anne, Cut and both switches |
| Erika | Route 9 ledges, Rock Tunnel without Flash, Route 8, Underground Path and Celadon Gym |
| Koga | Lift Key, Silph Scope, Pokémon Tower, Poké Flute, Route 12 Snorlax and Fuchsia Gym |
| Sabrina | Safari ticket, Surf, Gold Teeth, Strength, Saffron guard, Silph Co., Lapras, Master Ball and gym teleporters |
| Blaine | Diglett’s Cave, Route 21, mansion shutters, Secret Key and six quiz gates |
| Giovanni | Decline the Sevii trip, return to Viridian, earn the Earth Badge and witness Team Rocket disband |
| League | Rival, Route 23 checks, Victory Road boulders, loss to Bruno after one win, return to the lobby with the streak reset, all four wins, Champion and Hall of Fame save |

The test checks the native badge mask, the region's badge record, the leader
and prize flags, and the TM in the Bag. For the Vermilion puzzle it reads
the two randomly chosen bin numbers from campaign state, then operates
both switches with the controller. On failure, the printed capture directory
contains `actions.json` with the seed and last 80 actions, `events.json`
with recent engine events, `state.json` from the failed check and `screen.png` from the next
draw. The game advances to draw the image, so use the JSON for exact values.

## Diagnose an interaction

Use the session ID from your own `./scripts/game/eidosctl start`. Read the JSON `result` field.
Replace the namespace for another campaign.

```sh
campaign_debug() { ./scripts/game/eidosctl --session "$id" --mod kanto-lab debug "$@"; }
campaign_debug
campaign_debug why route22.boulder
campaign_debug until 300 sight kenon_bug_catcher_1
campaign_debug why kenon_bug_catcher_1
campaign_debug since 42
```

- Start with `debug` (alias `debug snapshot`). Read `zone`, `ready`, `active`,
  `name`, `waiting`, `waitTicks`, `storageBlocked`, `recent` and `cursor`.
  Position is available on the field. Up to five trainers within 12 tiles are
  sorted by Manhattan distance. Offsets point from the player to the trainer.
- Pass the previous cursor to `since CURSOR`. Check `truncated` before drawing
  conclusions about older events. A cursor ahead of the current sequence sets
  `reset`. Discard cursors after reloads, restarts and checkpoint restores.
- `why ID` checks current-zone trainers, then registered progression gates, then
  the latest same-zone event with this ID. For a tile use `why 47,58`.
  Read `code` and `missing` for gates. Example output for a blocked gate is
  `{"kind":"progress","id":"route22.boulder","ready":false,"code":"requirements_unmet","missing":["Boulder Badge"]}`.
  Trainer codes include `outside_lane`, `out_of_range`, `absent`, `inactive`,
  `defeated`, `manual_only`, `field_unavailable`, `visible` and sight service errors.
  Visibility alone does not guarantee a duel. Inspect `scene` and `last`.
  Event-only diagnoses report `guard_rejected`, `observed` or `no_evidence`.
  A rejected guard records its actual decision. Arbitrary Lua conditions have
  no automatic explanation.
- `until TICKS KIND [ID]` advances at most 1–1,000,000 ticks. It leaves the game
  paused. Read `matched`, `advanced`, `reason` and `snapshot.hit`. A normal
  `tick_limit` returns success with `matched=false`. A wall-clock timeout is a
  separate CLI error. Set `--timeout` before the command for long runs.
  This command observes future events. It does not generate input.
- For manual control use `break KIND [ID]`, then `resume` or interactive input.
  The first match pauses at a safe tick boundary. Other callbacks can finish
  in that tick. `scene` shows the armed breakpoint or the hit. `clear` removes
  both. Clear an armed breakpoint before using `until`.
- `help` lists commands and event kinds. Filter `scene` by scene name, `wait` by
  label, `zone` by numeric zone ID, `step` and `tile` by X,Z, `talk` by object ID,
  `area` by name and `sight`, `unseen` or `approach` by trainer ID.
- Use `history [1..128]`, `triggers`, `trainer [ID]`, `progress [ID]` and
  `flag KEY` for detailed queries. Trigger registration describes available
  handlers. It does not re-run their guards.

## JSON map

`map [1..6]` returns north-up cells in row order around the player.
Collision masks use 2 for terrain, 4 for objects, 8 for elevation and 16 for
outside the grid. The projected sight line is an estimate. Use `why ID` for
a live sight check.

## Compare state and trace writes

```sh
campaign_debug diff mark
campaign_debug trace on
campaign_debug until 900 finish
campaign_debug diff
campaign_debug trace off
```

- `diff mark` replaces one in-memory baseline for this VM. `diff` compares the
  current zone, player X/Z, money, party count and public session variables to
  it. Repeated reads keep the same baseline. This is a read-only comparison,
  independent of disk checkpoints. Position disappears while the field is busy.
- `trace on [KEY]` starts a fresh trace. Specify an exact key to avoid scanning
  the session each tick. `trace` reads the last 128 changes. `trace CURSOR`
  reads changes after a trace sequence number. This cursor is independent of
  `since`. Check `truncated` and save `cursor` for the next call. `trace off`
  stops sampling and returns the retained rows.
- Both commands ignore private keys beginning with an underscore. Operations
  are `add`, `update` and `remove`. Absent values have no JSON field. False is
  a value. Trace samples at scheduler ticks, scene exits and trace reads. It
  records the active scene at observation time. Multiple writes between samples
  collapse to their net change. No session data is rewritten by the debugger.
- A VM reload discards both the baseline and trace. Money and party count
  are field summaries. Use inventory and party commands for item or move details.

## Locate a trigger or a long wait

`triggers` includes registration sites on tiles, conversations and areas, plus a
`handlers` list for entry, idle and step callbacks. Match the kind and index in
registration order. `why ID` also reports the registration site for a trainer or
progression rule. `source` uses the basename and line number provided by
`Mod.SourceLocation`. A shared factory can register multiple IDs at one line.
For generated trainers use the returned ID to locate the data row.

`until 900 stall` catches a scene waiting on the same non-interactive pause
label for 600 ticks. An optional scene name narrows the breakpoint. The
snapshot exposes `stalled`, `waiting`, `waitTicks` and the scene's source.
This is a warning. A long animation may be intentional. The scheduler retains
its existing 1,800-tick timeout. User prompts and raw coroutine yields do not
generate this warning.
