# Progression Kit

Declare `progression-kit` as a Lua dependency. The library needs no map,
quest registry or save service. The importing mod owns the data and chooses
when to update it. Loading the module registers no engine callbacks.

## Live conditions

```lua
local P = require("mods.progression-kit.progression")
local state = Mod.Session
local allowed = P.define("harbor.ferry", {
    P.flag(state, "ticket", "Collect the ticket"),
    P.value(state, "harbor", "open", "Reopen the harbor"),
    P.flag(state, "departed", "Ship still at the dock", false),
})
```

Call `local ready, missing = allowed()` whenever access is needed. The first
unmet condition returns false and its one-based index. Passing all checks
returns true. The same predicate can guard a conversation or a collision
tile. A later change to the live state is visible on the next call.

- `flag` treats an absent boolean as false. `value` uses exact equality.
- `badge(index, label)` reads one native badge bit, numbered 0 through 7.
  `badges(names, count?)` builds one condition per badge in order.
- A custom condition has a string `label` and a zero-argument `test`
  returning a boolean. Tests must perform only synchronous reads. They
  may run repeatedly outside gameplay, including during inspection.
- IDs must be unique within a mod. Use letters, digits, dots, underscores or
  hyphens. Supply a dense, nonempty list of conditions for each ID.

## Ordered challenges

```lua
local trip = P.sequence(state, "tripStage", {"dock", "sailing", "arrival"})
trip.start()
if trip.at("dock") then trip.advance("dock") end
```

The caller stores the numeric stage in its existing save schema. Construction
does not initialize or overwrite the value. `start()` selects stage 1.
`advance(id)` succeeds only at the named stage and only if a successor exists.
The final stage remains active until the campaign calls `reset()` to store 0.
`idle()` tests for this explicit reset. An absent field remains distinct from
0. Preserve the order of stage IDs across releases or migrate the saved index.

## Read-only inspection

Use `Mod.Loaded["mods.progression-kit.progression"].inspect()` in the
consumer's debugger. It returns fresh records in declaration order. Every
record has `id`, `ready` and a list of `conditions` with `label` and `met`.
Inspection evaluates all conditions, including those after a failed check.
The snapshot contains no live tables or callbacks. Editing it cannot change
game progress. A gate describes eligibility now. A completed round can
become unavailable again.

[Kanto's League](../kanto/zones/league/league.lua) keeps its existing numeric stages.
Registration checks eight badges and a party member. Each victory advances
one round. Stage 6 resumes the escort after a reload without another duel.
The permanent Champion flag still depends on the Hall of Fame save.
[Route 23](../kanto/zones/league/route23.lua) tracks the badge and its inspection separately.
