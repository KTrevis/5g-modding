# Extending the one-screen pause menu

A Lua mod can register one page during initialization. Declare `"dependencies": ["ui-kit"]` in the manifest. No quest manager is needed. This example creates a single tab with a list and a
scrollable detail pane.

```lua
local pause = require("mods.ui-kit.pause")
pause.register{
    label = "SURVEYS",
    title = "Field surveys",
    build = function()
        return {{
            label = "Results",
            empty = "No surveys yet.",
            rows = {{
                title = "Town",
                subtitle = "Complete",
                color = "94EE18",
                detail = {
                    {style = "heading", text = "FINDINGS"},
                    {text = "Three paths lead out of town."},
                },
            }},
        }}
    end,
}
```

The game calls `build` after all `menu.open` handlers finish, unless opening
was refused. Read live state there. Return nil to hide the button for this
opening. A single visible page appears before Save. Multiple pages share
a **MODS** button and a selector. The optional `shortcut = "Y"` opens a page
directly. The first visible requester in load order gets the key.

The button participates in layout from the start of the menu transition.
Input starts when the game accepts a selection. The engine draws a copy of
the result and never calls Lua during drawing. Unloading the mod removes
that copy. The next opening rebuilds the page.

- `label` uses 1–39 bytes. `title` defaults to the label.
- `icon` is an optional 22 × 24 string in row order. Use `.` for transparent,
  `#` for the outline and `s b l p w` for progressively lighter blue tones.
  A custom `palette` maps each opaque character to a six-digit RGB color.
- Return one or two tabs. Each needs a nonempty label and an array of rows.
  A tab can set an empty message. Each row needs a title. The subtitle,
  its six-digit RGB color and the detail blocks are optional.
- A detail block can display text in style `body`, `muted`, `heading`,
  `title` or `accent`. An icon block takes an item ID or `"pokedex"`.
- The serialized page is limited to 256 KiB per mod. Keep labels short.
  The UI wraps detail text and clips list labels.

See the [Lua types](../../mods/ui-kit/api.luals) and the optional
[Quest Journal](../../mods/quest-journal/main.lua) for a two-tab example.
It reads public data from other mods through [Scenario Kit](lua-quests.md).

## Native interface

UI Kit registers its builder with `Mod.OnPauseBuild`. The callback returns a
snapshot or nil. A callback runs once per opening after the data providers.
UI Kit handles page validation, tabs, row formatting, styles and icon colors.
The native menu owns the snapshot, input, text wrapping and scrolling. It
keeps drawing while the simulation is paused without advancing mod scripts.
