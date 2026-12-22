# Route15Gate2F

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_OaksAideHiText`](text_1.md#oaksaidehitext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 6, 2 | Scenery | — | `TEXT_ROUTE15GATE2F_BINOCULARS` | [`Route15Gate2FBinocularsText`](Route15Gate2F.md#route15gate2fbinocularstext) |
| 4, 2 | `ROUTE15GATE2F_OAKS_AIDE` | Stationary, facing south | `TEXT_ROUTE15GATE2F_OAKS_AIDE` | [`Route15Gate2FOaksAideText`](Route15Gate2F.md#route15gate2foaksaideexpalltext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 1, 2 | `Route15GateLeftBinoculars` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/Route15Gate2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`Route15Gate2FOaksAideText`](Route15Gate2F.md#route15gate2foaksaideexpalltext) | 10–27 | Check `EVENT_GOT_EXP_ALL` → initially set: `.got_item` · Threshold `50` · Reward `EXP_ALL` · Check the Pokédex · Compare `hOaksAideResult` to `OAKS_AIDE_GOT_ITEM` → different: `.no_item` · Set `EVENT_GOT_EXP_ALL` |
| `Route15Gate2FOaksAideText.got_item` | 29–30 | Text [`_Route15Gate2FOaksAideExpAllText`](Route15Gate2F.md#route15gate2foaksaideexpalltext) |
| [`Route15Gate2FBinocularsText`](Route15Gate2F.md#route15gate2fbinocularstext) | 39–41 | Text [`_Route15Gate2FBinocularsText`](Route15Gate2F.md#route15gate2fbinocularstext) |

## English dialogue

### Route15Gate2FOaksAideExpAllText

`_Route15Gate2FOaksAideExpAllText` · [text/Route15Gate2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15Gate2F.asm#L1) · `Route15Gate2FOaksAideText.ExpAllText`

~~~text
EXP.ALL gives
EXP points to all
the POKéMON with
you, even if they
don't fight.

It does, however,
reduce the amount
of EXP for each
POKéMON.

If you don't need
it, you should
store it via PC.
~~~

### Route15Gate2FBinocularsText

`_Route15Gate2FBinocularsText` · [text/Route15Gate2F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15Gate2F.asm#L18) · `Route15Gate2FBinocularsText.Text`

~~~text
Looked into the
binoculars.

It looks like a
small island!
~~~

## Exits and connections

Sources · `data/maps/objects/Route15Gate2F.asm` and `data/maps/headers/Route15Gate2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 7, 7 | [Route15Gate1F](Route15Gate1F.md) | 5 |
