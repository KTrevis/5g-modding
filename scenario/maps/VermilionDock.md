# VermilionDock

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

No actors, interactive decor or hidden event declared in these tables.

## Conditions and sequence

### `scripts/VermilionDock.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `VermilionDock_Script` | 2–28 | Check `EVENT_STARTED_WALKING_OUT_OF_DOCK` → initially set: `.walking_out_of_dock` · Check `EVENT_GOT_HM01` → inactive at departure: return · Compare `wDestinationWarpID` to `$1` → different: back · Check `EVENT_SS_ANNE_LEFT` → initially clear: `VermilionDockSSAnneLeavesScript` · Set `EVENT_STARTED_WALKING_OUT_OF_DOCK` · Set `BIT_SCRIPTED_MOVEMENT_STATE` |
| `VermilionDock_Script` | 2–28 | Directorate `PAD_UP` |
| `VermilionDock_Script.walking_out_of_dock` | 30–37 | Check `EVENT_WALKED_OUT_OF_DOCK` → active at the start: return · Set `EVENT_WALKED_OUT_OF_DOCK` |
| `VermilionDockSSAnneLeavesScript` | 40–79 | Set `EVENT_SS_ANNE_LEFT` |

## English dialogue

### VermilionDockUnusedText

`_VermilionDockUnusedText` · [text/VermilionDock.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionDock.asm#L1) · `VermilionDockUnusedText`

*Employed empty in Gen I version.*

## Exits and connections

Sources · `data/maps/objects/VermilionDock.asm` and `data/maps/headers/VermilionDock.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 14, 0 | Dynamic return (`LAST_MAP`) | 6 |
| 2 | 14, 2 | [SSAnne1F](SSAnne1F.md) | 2 |
