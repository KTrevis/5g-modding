# Colosseum

[Shared interactions between maps](../shared-interactions.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 2 | `COLOSSEUM_OPPONENT` | Fixed, all directions | `TEXT_COLOSSEUM_OPPONENT` | [`ColosseumOpponentText`](text_3.md#colosseumopponenttext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 5, 4 | `CableClubRightGameboy` | `ANY_FACING` |
| 4, 4 | `CableClubLeftGameboy` | `ANY_FACING` |

## Conditions and sequence

### `scripts/Colosseum.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Colosseum_Script` | 2–3 | To `TradeCenter_Script` |

## References to other texts

[`_ColosseumOpponentText`](text_3.md#colosseumopponenttext)

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/Colosseum.asm` and `data/maps/headers/Colosseum.asm`
