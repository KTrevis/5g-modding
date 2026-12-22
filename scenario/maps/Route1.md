# Route1

[Route 1](../route-1.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 9, 27 | Scenery | — | `TEXT_ROUTE1_SIGN` | [`Route1SignText`](Route1.md#route1signtext) |
| 5, 24 | `ROUTE1_YOUNGSTER1` | Walks north–south | `TEXT_ROUTE1_YOUNGSTER1` | [`Route1Youngster1Text`](Route1.md#route1youngster1martsampletext) |
| 15, 13 | `ROUTE1_YOUNGSTER2` | Walks east–west | `TEXT_ROUTE1_YOUNGSTER2` | [`Route1Youngster2Text`](Route1.md#route1youngster2text) |

## Conditions and sequence

### `scripts/Route1.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`Route1Youngster1Text`](Route1.md#route1youngster1martsampletext) | 11–20 | Check, then set `EVENT_GOT_POTION_SAMPLE` → initially set: `.got_item` · Text [`_Route1Youngster1MartSampleText`](Route1.md#route1youngster1martsampletext) · Offer `POTION` × 1 → failure: `.bag_full` · Text [`_Route1Youngster1GotPotionText`](Route1.md#route1youngster1gotpotiontext) |
| `Route1Youngster1Text.bag_full` | 22–23 | Text [`_Route1Youngster1NoRoomText`](Route1.md#route1youngster1noroomtext) |
| `Route1Youngster1Text.got_item` | 25 | Text [`_Route1Youngster1AlsoGotPokeballsText`](Route1.md#route1youngster1alsogotpokeballstext) |

## English dialogue

### Route1Youngster1MartSampleText

`_Route1Youngster1MartSampleText` · [text/Route1.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route1.asm#L1) · `Route1Youngster1Text.MartSampleText`

~~~text
Hi! I work at a
POKéMON MART.

It's a convenient
shop, so please
visit us in
VIRIDIAN CITY.

I know, I'll give
you a sample!
Here you go!
~~~

### Route1Youngster1GotPotionText

`_Route1Youngster1GotPotionText` · [text/Route1.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route1.asm#L15) · `Route1Youngster1Text.GotPotionText`

~~~text
<PLAYER> got
<wStringBuffer>!
~~~

### Route1Youngster1AlsoGotPokeballsText

`_Route1Youngster1AlsoGotPokeballsText` · [text/Route1.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route1.asm#L22) · `Route1Youngster1Text.AlsoGotPokeballsText`

~~~text
We also carry
POKé BALLs for
catching POKéMON!
~~~

### Route1Youngster1NoRoomText

`_Route1Youngster1NoRoomText` · [text/Route1.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route1.asm#L28) · `Route1Youngster1Text.NoRoomText`

~~~text
You have too much
stuff with you!
~~~

### Route1Youngster2Text

`_Route1Youngster2Text` · [text/Route1.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route1.asm#L33) · `Route1Youngster2Text`

~~~text
See those ledges
along the road?

It's a bit scary,
but you can jump
from them.

You can get back
to PALLET TOWN
quicker that way.
~~~

### Route1SignText

`_Route1SignText` · [text/Route1.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route1.asm#L46) · `Route1SignText`

~~~text
ROUTE 1
PALLET TOWN -
VIRIDIAN CITY
~~~

## Exits and connections

Sources · `data/maps/objects/Route1.asm` and `data/maps/headers/Route1.asm`

North → [ViridianCity](ViridianCity.md) · South → [PalletTown](PalletTown.md)
