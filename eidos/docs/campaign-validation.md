# Offline campaign validation

Run this from the repository root in a fresh Lua interpreter. Use trusted campaign sources only. The tool executes Lua registration code outside the game sandbox.

```sh
lua eidos/tools/validate_campaign.lua mods/kanto
lua mods/kanto/tests/campaign_errors.lua
```

The [Kanto adapter](../../mods/kanto/tests/campaign.lua) loads the actual save schema, geography, tables and entry point. It supplies an empty in-memory session and observes registration. It never advances the field or plays a scene. A failed assertion exits with a nonzero status. The normal Lua CTest suite also runs both scripts.

- The real quest registry checks duplicate quest and objective IDs, missing quest dependencies, cycles and required save types.
- The [validator](../tools/validate_campaign.lua) checks actor and trainer IDs separately. A trainer may use its own actor ID. It verifies zone references, including town destinations, World Kit warps, map groups, connections and puzzle teleporters. Kanto also accepts the native credits recovery map 391.
- Each registered trainer team and rematch must have one to six members, with at least two for doubles. Each member needs a species, level, ability and at least one move. Unused trailing moves can be zero. The default limits match Black. Pass a third argument with `species`, `ability` and `move` maxima for extended campaigns.
- The validator checks declared save fields for trainers, leaders, prizes, pickups, legendary encounters, doors, puzzle groups, switches and regional progress. It also scans loaded campaign modules for literal dotted reads and writes through `Q.data` and simple local aliases.

The counts cover registered data. A team created inside a battle callback, a computed save key without a registration hook or a reference in an unloaded module needs a scenario test. Source scanning is a convention check and does not resolve arbitrary Lua expressions. Keep the existing gameplay and migration tests.

For another campaign, provide `tests/campaign.lua` under its directory. Import `eidos.tools.validate_campaign` and create a report with the codec's field table and the campaign geography. Call `report.actor(spec)`, `report.trainer(spec)`, `report.zone(zone, owner)`, `report.field(key, kind, owner)` and `report.source(path, source)` from the adapter. Keep campaign-specific exceptions there.

## Integration and performance

Use the empty-party zone 391 demo save. These opt-in desktop tests use
private copies. Set `GAME` to an existing desktop executable to skip a build.

```sh
python3 eidos/tests/campaign_restart.py
python3 eidos/tests/training_campaign.py
python3 eidos/tests/campaign_zones.py
lua eidos/tests/campaign_performance.lua
```

- The restart test opens four hidden sessions. Two mods contend for a scene.
  A saved feature is disabled across a save, restored, migrated and checked
  again on a fresh process. Only the test passes a sidecar directory through
  `EIDOS_TEST_MOD_SAVES`.
- Training loads an isolated campaign with its required libraries, runs
  through a trainer's sight line and checks the double battle, reward
  receipt and return of movement.
- The zone test counts game ticks from a warp request to the first available
  field frame in the destination. It reports the visible registry count at
  that point. A missing destination or unfinished itinerary fails the test.
- The Lua benchmark reports median and 95th percentile CPU time per call
  across 21 batches. It uses synthetic listeners, a stub for native actor
  access and quest snapshot encoding and decoding. Rendering, input latency and
  disk access are outside the measurement. Compare runs on the same machine
  with the same Lua interpreter.
