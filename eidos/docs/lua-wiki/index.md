This mod prints your party size whenever you enter a new zone.

## 1. Find your mods folder

Run K5 once, then close it. Open the existing `mods/` folder.

- **Windows** — `mods/` next to `eidos.exe`
- **macOS** — `~/Library/Application Support/eidos/eidos/K5/mods/`
- **Linux** — `~/.local/share/eidos/eidos/K5/mods/`

If your game folder is named `Kanto`, use `Kanto/mods/`.

For examples, browse the built-in Lua mods in the hidden `.mods/` folder next to `mods/`.

Create a folder named `zone-log` inside `mods/`. Save these two files in it.

```text
mods/
└── zone-log/
    ├── eidos_mod.json
    └── main.lua
```

Save this as `eidos_mod.json`.

```json
{
  "id": "zone-log",
  "name": "Zone Log",
  "lua": "main.lua"
}
```

## 2. Listen for a map change

Save this as `main.lua`.

```lua
Mod.On("route.change", function(event)
    print("Entered", event.zone, "Party size", Mod.Game.PartyCount())
end)
```

## 3. Check the output

Start K5. Load a save, walk through a door into another zone and press **F1**. Select **Zone Log**. Look for an entry with the new zone ID and the number of party members.

Change `"Entered"` to `"Arrived in"`, save the Lua file and cross another door. The new label should appear without a restart. Restart K5 after editing the manifest.

## Explore the Lua API

The script registers a handler with [Mod.On](/modding/api/mod-on/). The [route.change](/modding/events/route-change/) event supplies the new zone in `event.zone`. [Mod.Game.PartyCount](/modding/api/mod-game-party-count/) returns the party size.

Try printing `event.prev_zone` alongside `event.zone` to see both ends of a crossing. Press **/** to search for another Lua function, event, type or constant.
