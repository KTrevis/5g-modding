# UndergroundPathWestEast

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 12, 2 | `HiddenItems` | `NUGGET` |
| 21, 5 | `HiddenItems` | `ELIXER` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/UndergroundPathWestEast.asm` and `data/maps/headers/UndergroundPathWestEast.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 5 | [UndergroundPathRoute7](UndergroundPathRoute7.md) | 3 |
| 2 | 47, 2 | [UndergroundPathRoute8](UndergroundPathRoute8.md) | 3 |
