# Route18Gate2F

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_WannaTrade1Text`](text_7.md#wannatrade1text)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 1, 2 | Scenery | — | `TEXT_ROUTE18GATE2F_LEFT_BINOCULARS` | [`Route18Gate2FLeftBinocularsText`](Route18Gate2F.md#route18gate2fleftbinocularstext) |
| 6, 2 | Scenery | — | `TEXT_ROUTE18GATE2F_RIGHT_BINOCULARS` | [`Route18Gate2FRightBinocularsText`](Route18Gate2F.md#route18gate2frightbinocularstext) |
| 4, 2 | `ROUTE18GATE2F_YOUNGSTER` | Walks east–west | `TEXT_ROUTE18GATE2F_YOUNGSTER` | `Route18Gate2FYoungsterText` |

## Conditions and sequence

### `scripts/Route18Gate2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route18Gate2FYoungsterText` | 11–15 | Trade `TRADE_FOR_MARC` · Propose an exchange |
| [`Route18Gate2FLeftBinocularsText`](Route18Gate2F.md#route18gate2fleftbinocularstext) | 18–20 | Text [`_Route18Gate2FLeftBinocularsText`](Route18Gate2F.md#route18gate2fleftbinocularstext) |
| [`Route18Gate2FRightBinocularsText`](Route18Gate2F.md#route18gate2frightbinocularstext) | 27–29 | Text [`_Route18Gate2FRightBinocularsText`](Route18Gate2F.md#route18gate2frightbinocularstext) |

## English dialogue

### Route18Gate2FLeftBinocularsText

`_Route18Gate2FLeftBinocularsText` · [text/Route18Gate2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18Gate2F.asm#L1) · `Route18Gate2FLeftBinocularsText.Text`

~~~text
Looked into the
binoculars.

PALLET TOWN is in
the west!
~~~

### Route18Gate2FRightBinocularsText

`_Route18Gate2FRightBinocularsText` · [text/Route18Gate2F.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18Gate2F.asm#L9) · `Route18Gate2FRightBinocularsText.Text`

~~~text
Looked into the
binoculars.

There are people
swimming!
~~~

## Exits and connections

Sources · `data/maps/objects/Route18Gate2F.asm` and `data/maps/headers/Route18Gate2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 7, 7 | [Route18Gate1F](Route18Gate1F.md) | 5 |
