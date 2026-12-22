# Route2Gate

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_OaksAideHiText`](text_1.md#oaksaidehitext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 1, 4 | `ROUTE2GATE_OAKS_AIDE` | Stationary, facing west | `TEXT_ROUTE2GATE_OAKS_AIDE` | [`Route2GateOaksAideText`](Route2Gate.md#route2gateoaksaideflashexplanationtext) |
| 5, 4 | `ROUTE2GATE_YOUNGSTER` | Walks east–west | `TEXT_ROUTE2GATE_YOUNGSTER` | [`Route2GateYoungsterText`](Route2Gate.md#route2gateyoungstertext) |

## Conditions and sequence

### `scripts/Route2Gate.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`Route2GateOaksAideText`](Route2Gate.md#route2gateoaksaideflashexplanationtext) | 10–27 | Check `EVENT_GOT_HM05` → initially set: `.got_item` · Threshold `10` · Reward `HM_FLASH` · Check the Pokédex · Compare `hOaksAideResult` to `OAKS_AIDE_GOT_ITEM` → different: `.no_item` · Set `EVENT_GOT_HM05` |
| `Route2GateOaksAideText.got_item` | 29–30 | Text [`_Route2GateOaksAideFlashExplanationText`](Route2Gate.md#route2gateoaksaideflashexplanationtext) |

## English dialogue

### Route2GateOaksAideFlashExplanationText

`_Route2GateOaksAideFlashExplanationText` · [text/Route2Gate.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route2Gate.asm#L1) · `Route2GateOaksAideText.FlashExplanationText`

~~~text
The HM FLASH
lights even the
darkest dungeons.
~~~

### Route2GateYoungsterText

`_Route2GateYoungsterText` · [text/Route2Gate.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route2Gate.asm#L7) · `Route2GateYoungsterText`

~~~text
Once a POKéMON
learns FLASH, you
can get through
ROCK TUNNEL.
~~~

## Exits and connections

Sources · `data/maps/objects/Route2Gate.asm` and `data/maps/headers/Route2Gate.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 0 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 5, 0 | Dynamic return (`LAST_MAP`) | 4 |
| 3 | 4, 7 | Dynamic return (`LAST_MAP`) | 5 |
| 4 | 5, 7 | Dynamic return (`LAST_MAP`) | 5 |
