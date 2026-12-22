# CinnabarLabTradeRoom

[Cinnabar Island](../cinnabar-island.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_WannaTrade1Text`](text_7.md#wannatrade1text)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 2 | `CINNABARLABTRADEROOM_SUPER_NERD` | Stationary, facing south | `TEXT_CINNABARLABTRADEROOM_SUPER_NERD` | [`CinnabarLabTradeRoomSuperNerdText`](CinnabarLabTradeRoom.md#cinnabarlabtraderoomsupernerdtext) |
| 1, 4 | `CINNABARLABTRADEROOM_GRAMPS` | Stationary, any direction | `TEXT_CINNABARLABTRADEROOM_GRAMPS` | `CinnabarLabTradeRoomGrampsText` |
| 5, 5 | `CINNABARLABTRADEROOM_BEAUTY` | Stationary, facing north | `TEXT_CINNABARLABTRADEROOM_BEAUTY` | `CinnabarLabTradeRoomBeautyText` |

## Conditions and sequence

### `scripts/CinnabarLabTradeRoom.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CinnabarLabTradeRoomGrampsText` | 15–18 | Trade `TRADE_FOR_DORIS` |
| `CinnabarLabTradeRoomBeautyText` | 21–23 | Trade `TRADE_FOR_CRINKLES` |
| `CinnabarLabTradeRoomDoTrade` | 25–26 | Propose an exchange |

## English dialogue

### CinnabarLabTradeRoomSuperNerdText

`_CinnabarLabTradeRoomSuperNerdText` · [text/CinnabarLabTradeRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabTradeRoom.asm#L1) · `CinnabarLabTradeRoomSuperNerdText`

~~~text
I found this very
strange fossil in
MT.MOON!

I think it's a
rare, prehistoric
POKéMON!
~~~

## Exits and connections

Sources · `data/maps/objects/CinnabarLabTradeRoom.asm` and `data/maps/headers/CinnabarLabTradeRoom.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | [CinnabarLab](CinnabarLab.md) | 3 |
| 2 | 3, 7 | [CinnabarLab](CinnabarLab.md) | 3 |
