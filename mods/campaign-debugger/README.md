# Campaign Debugger

Use [eidosctl](../../eidos/docs/dev-cli.md) with a Scenario Kit campaign.
The default development launcher includes this optional Lua library.
It keeps a separate ring of 128 events in each campaign VM. It writes no save data.
The non-development launcher skips directories marked `.dev-only`.
For a custom mod list, include the library explicitly.

## Walk without battles

`./eidosctl --session "$id" --mod kanto-lab explore on` stops wild Pokémon,
trainers and scripted fights until `explore off`. See the
[CLI guide](../../eidos/docs/dev-cli.md#explore-without-battles).

## Diagnose an interaction

Use the session ID from your own `./eidosctl start`. Read the JSON `result` field.
Replace the namespace for another campaign.

```sh
campaign_debug() { ./eidosctl --session "$id" --mod kanto-lab debug "$@"; }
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
