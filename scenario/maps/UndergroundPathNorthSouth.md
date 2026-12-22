# UndergroundPathNorthSouth

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 3, 4 | `HiddenItems` | `FULL_RESTORE` |
| 4, 34 | `HiddenItems` | `X_SPECIAL` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/UndergroundPathNorthSouth.asm` and `data/maps/headers/UndergroundPathNorthSouth.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 5, 4 | [UndergroundPathRoute5](UndergroundPathRoute5.md) | 3 |
| 2 | 2, 41 | [UndergroundPathRoute6](UndergroundPathRoute6.md) | 3 |
