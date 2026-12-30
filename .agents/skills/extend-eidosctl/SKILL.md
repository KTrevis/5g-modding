---
name: extend-eidosctl
description: Add or change an eidosctl command to inspect or control a running Eidos game. Choose a Lua command, an SDK extension or a session control operation. Test it in an isolated session.
---

# Extend eidosctl

Run commands from the repository root. Read the [CLI guide](../../../eidos/docs/dev-cli.md) and [existing commands](../../../eidos/tools/commands).

## Choose the implementation

- For a game action, look up the function in `eidos/sdk/lua/types/` and its implementation in `eidos/sdk/lua/objects.lua`. Reuse `Mod.Game`. Add a subcommand to an existing group when possible.
- If mods lack a capability, extend the SDK following the [LuaLS rules](../../../eidos/AGENTS.md). Trace `AddPartyMember` for an example of a native operation. Update the generator source. From `eidos/`, run `python3 tools/apigen.py` and `python3 tools/apigen.py --check`. Check both a valid call and a type error with LuaLS. Rebuild the affected layers.
- For session control, inspect `eidos/tools/eidosctl` and `eidos/host/dev_cli.c`. Keep session selection, locking and timeouts in the client. The engine processes requests on the game thread. Keep the Unix socket private.
- For actions spanning several ticks, use `scenario` and `Dev.Call`. Only trusted local scenarios have access to `Dev`. An in-game command must return control for the simulation to advance.

## Add a Lua command

Create `eidos/tools/commands/<name>.lua`. Use a name matching `[a-z][a-z0-9_-]*`. Check for conflicts with built-in commands. The client discovers the file in `--help` and reads it on each call. Lua commands require no registration or recompilation.

This temporary `zone.lua` command checks the player's zone.

```lua
local expected = math.tointeger(args[1])
assert(#args == 1 and expected and expected >= 0 and expected <= 65535,
       "zone ID (0..65535)")
local player = Mod.Game.GetPlayer()
assert(player.position, "player outside field")
return {zone = player.zone, matches = player.zone == expected}
```

- `args` contains strings following the command name. Validate arguments before writing. Lua errors do not roll back earlier changes.
- Return one JSON value. Extract SDK object fields into plain tables with string keys or dense lists starting at 1. An empty table becomes `[]`. Use `assert` for failures and `return` for results. The client supplies the JSON envelope.
- For mod-specific data such as NPCs, select the mod with `--mod` before the command.

## Verify in the game

- Check `./scripts/game/eidosctl sessions`. Start your own copy with `./scripts/game/eidosctl start` in a free worktree. Pass its ID with `--session` for every action. Without an ID the CLI only targets the game of its own worktree.
- On the demo save, wait for the field with `./scripts/game/eidosctl --session "$id" wait 'Mod.Game.GetPlayer().position ~= nil'`. Verify that `zone 391` returns `matches=true`, `zone 390` returns false and `zone invalid` fails.
- Read back the state after writing. For deferred actions, use `step` while paused or `wait` while running. Stop only your test session with `./scripts/game/eidosctl --session "$id" stop`.
- Document the command in the guide. Add a regression to the [integration test](../../../eidos/tests/dev_cli.py) and run `python3 eidos/tests/dev_cli.py`. The test copies the commands and Kanto and creates temporary Lua probes. Report verified results and any checks you could not run.
