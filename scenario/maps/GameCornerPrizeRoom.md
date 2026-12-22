# GameCornerPrizeRoom

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 2 | Scenery | — | `TEXT_GAMECORNERPRIZEROOM_PRIZE_VENDOR_1` | `GameCornerPRizeRoomPrizeVendorText` |
| 4, 2 | Scenery | — | `TEXT_GAMECORNERPRIZEROOM_PRIZE_VENDOR_2` | `GameCornerPRizeRoomPrizeVendorText` |
| 6, 2 | Scenery | — | `TEXT_GAMECORNERPRIZEROOM_PRIZE_VENDOR_3` | `GameCornerPRizeRoomPrizeVendorText` |
| 1, 4 | `GAMECORNERPRIZEROOM_BALDING_GUY` | Stationary, any direction | `TEXT_GAMECORNERPRIZEROOM_BALDING_GUY` | [`GameCornerPrizeRoomBaldingGuyText`](GameCornerPrizeRoom.md#gamecornerprizeroombaldingguytext) |
| 7, 3 | `GAMECORNERPRIZEROOM_GAMBLER` | Walks east–west | `TEXT_GAMECORNERPRIZEROOM_GAMBLER` | [`GameCornerPrizeRoomGamblerText`](GameCornerPrizeRoom.md#gamecornerprizeroomgamblertext) |

## Conditions and sequence

### `scripts/GameCornerPrizeRoom.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `GameCornerPRizeRoomPrizeVendorText` | 22 | Shared service `script_prize_vendor` |

## English dialogue

### GameCornerPrizeRoomBaldingGuyText

`_GameCornerPrizeRoomBaldingGuyText` · [text/GameCornerPrizeRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCornerPrizeRoom.asm#L1) · `GameCornerPrizeRoomBaldingGuyText`

~~~text
I sure do fancy
that PORYGON!

But, it's hard to
win at slots!
~~~

### GameCornerPrizeRoomGamblerText

`_GameCornerPrizeRoomGamblerText` · [text/GameCornerPrizeRoom.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCornerPrizeRoom.asm#L9) · `GameCornerPrizeRoomGamblerText`

~~~text
I had a major
haul today!
~~~

## Exits and connections

Sources · `data/maps/objects/GameCornerPrizeRoom.asm` and `data/maps/headers/GameCornerPrizeRoom.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 7 | Dynamic return (`LAST_MAP`) | 10 |
| 2 | 5, 7 | Dynamic return (`LAST_MAP`) | 10 |
