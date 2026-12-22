# TradeCenter

[Shared interactions between maps](../shared-interactions.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 2 | `TRADECENTER_OPPONENT` | Fixed, all directions | `TEXT_TRADECENTER_OPPONENT` | [`TradeCenterOpponentText`](text_3.md#tradecenteropponenttext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 5, 4 | `CableClubRightGameboy` | `ANY_FACING` |
| 4, 4 | `CableClubLeftGameboy` | `ANY_FACING` |

## Conditions and sequence

### `scripts/TradeCenter.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `TradeCenter_Script` | 2–7 | Facing `SPRITE_FACING_LEFT` · Facing `SPRITE_FACING_RIGHT` |
| `TradeCenter_Script.next` | 9–31 | Check `BIT_INIT_TRADE_CENTER_FACING` · Set `BIT_INIT_TRADE_CENTER_FACING` · Facing `SPRITE_FACING_LEFT` · Compare `hSerialConnectionStatus` to `USING_INTERNAL_CLOCK` → equal: return · Facing `SPRITE_FACING_RIGHT` |

## References to other texts

[`_TradeCenterOpponentText`](text_3.md#tradecenteropponenttext)

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/TradeCenter.asm` and `data/maps/headers/TradeCenter.asm`
