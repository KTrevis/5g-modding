# RedsHouse2F

[Pallet Town](../pallet-town.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 1 | `OpenRedsPC` | `SPRITE_FACING_UP` |
| 3, 5 | `PrintRedSNESText` | `ANY_FACING` |

## Conditions and sequence

### `scripts/RedsHouse2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `RedsHouse2FDefaultScript` | 13–19 | Facing `PLAYER_DIR_UP` · Next → `RedsHouse2FNoopScript` |

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/RedsHouse2F.asm` and `data/maps/headers/RedsHouse2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 7, 1 | [RedsHouse1F](RedsHouse1F.md) | 3 |
