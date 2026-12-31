# Battle Kit

Declare `battle-kit` and `scenario-kit` as campaign dependencies. Load both at initialization. Pass a profile to each encounter. There is no global preset or fallback profile.

```lua
require("mods.scenario-kit.services").combat = require("mods.battle-kit.orchestrate")
local Q = require("mods.scenario-kit.quest")
local battle = require("mods.battle-kit.battle")
local mystery = battle.profile {
    mask = battle.reveal, maskColor = 0x2005, frames = 75,
    intro = {"Something appeared!", "The mist clears."},
}

-- Inside a scene
local outcome = Q.wildBattle(25, 12, mystery)
```

[The Kanto profiles](../kanto/systems/trainers/battles.lua) use the same primitives for four presentations. Omit a profile for an ordinary encounter. `battle.text(key, fallback)` reads the campaign’s string catalog. Each text field accepts at most 127 bytes without NUL.

## Battles without a quest registry

Register `services.combat` as above, then load `local combat = require("mods.scenario-kit.combat")` and
`local scene = require("mods.scenario-kit.scene")` during initialization.
Inside `scene.run`, call `combat.wildBattle(species, level, profile?, music?)`
or `combat.trainer(id, name, class?)`. The bridge binds
[orchestrate.lua](orchestrate.lua) to that mod's scheduler once. It matches
the battle result, resolves interactive turns and waits for field control.
For a pending cast, call `combat.attachBattle(profile, onReturn?)` from
`encounter.wild`. Cancelling the scene discards its pending callback.

## Presentation

- A timed mask uses `battle.reveal`, two opening messages, a 15-bit RGB color and a delay of 1..600 frames. A fixed mask uses `battle.hidden` and requires commands. Set `originalBackdrop` to force the native background independently of the mask.
- `demo = true` plays the automatic demonstration with temporary parties. The profile cannot include a mask or menu. Add `trainer = true`, `releaseFrame`, `frames`, `ball`, two opening messages and an optional `instructor` skin for a direct throw. The delay must exceed the release frame. A completed demonstration returns `true`.
- A menu has four commands in native button order and a `status` array. State 0 uses the first entry. Omit a label to keep the localized native name. A static menu must have a command with an exit. `markSeen` controls Pokédex registration for scripted menus.

## Interactive menus

```lua
local makeMenu = battle.menu {
    stock = "Chances", status = {"Waiting", "Alert"},
    commands = {
        {label = "Try", cost = 1, ball = 4},
        {label = "Watch"}, {label = "Wait"}, {escape = battle.player},
    },
}
local profile = makeMenu(3, function(choice, remaining)
    return {
        state = choice == 2 and 1 or 0,
        escape = choice == 1 and remaining == 1 and battle.player or nil,
    }
end)
```

Each call creates a fresh counter and turn closure. The callback receives the choice (1..4) and stock before the action. Its result can set `stock` (0..255), `state` (0..3), `ball` (0 skips the throw, 1..16 selects a standard Ball), `caught`, `shakes` (0..3) and `escape` (`battle.stay`, `battle.player` or `battle.opponent`). An omitted stock deducts the command’s cost. The command can also supply the ball and exit. A successful capture takes precedence over escape. The campaign decides what happens at zero stock.

An interactive menu may use `trainer = true` with a `releaseFrame` between 1 and 599. For item projectiles, set the command's `icon` and `impact`, the menu's `release` sound and the durations `flightFrames` and `throwFrames`. The latter must include the release and flight, up to 600 frames.

## Low-level field calls

Scenario Kit starts a battle with `Q.wildBattle(species, level, profile?, music?)`. Use `Q.attachBattle(profile, onReturn?)` inside a native fishing roll. A missed bite returns `nil` to the callback. Distinct calls for campaign-specific battles were removed. Migrate each call to the corresponding profile.

Direct consumers may call `Mod.Field.startBattle(species, level, profile?, music?)` or `Mod.Field.attachBattle(profile)`. Native services copy the data before handing control to the game. Lua retains the callback. Only the mod that started or attached the interactive profile can poll and answer its commands. The encounter releases ownership on completion or a missed bite. For an interactive profile, poll `Mod.Field.battleTurn()` each frame and reply once with `Mod.Field.battleTurn(choice, profile.turn(choice))` when the choice is positive. Scenario Kit performs this polling automatically.
