# Route16Gate2F

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 1, 2 | Scenery | — | `TEXT_ROUTE16GATE2F_LEFT_BINOCULARS` | [`Route16Gate2FLeftBinocularsText`](Route16Gate2F.md#route16gate2fleftbinocularstext) |
| 6, 2 | Scenery | — | `TEXT_ROUTE16GATE2F_RIGHT_BINOCULARS` | [`Route16Gate2FRightBinocularsText`](Route16Gate2F.md#route16gate2frightbinocularstext) |
| 4, 2 | `ROUTE16GATE2F_LITTLE_BOY` | Stationary, any direction | `TEXT_ROUTE16GATE2F_LITTLE_BOY` | [`Route16Gate2FLittleBoyText`](Route16Gate2F.md#route16gate2flittleboytext) |
| 2, 5 | `ROUTE16GATE2F_LITTLE_GIRL` | Walks east–west | `TEXT_ROUTE16GATE2F_LITTLE_GIRL` | [`Route16Gate2FLittleGirlText`](Route16Gate2F.md#route16gate2flittlegirltext) |

## Conditions and sequence

### `scripts/Route16Gate2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`Route16Gate2FLittleBoyText`](Route16Gate2F.md#route16gate2flittleboytext) | 12–15 | Text [`_Route16Gate2FLittleBoyText`](Route16Gate2F.md#route16gate2flittleboytext) |
| [`Route16Gate2FLittleGirlText`](Route16Gate2F.md#route16gate2flittlegirltext) | 22–25 | Text [`_Route16Gate2FLittleGirlText`](Route16Gate2F.md#route16gate2flittlegirltext) |
| [`Route16Gate2FLeftBinocularsText`](Route16Gate2F.md#route16gate2fleftbinocularstext) | 32–34 | Text [`_Route16Gate2FLeftBinocularsText`](Route16Gate2F.md#route16gate2fleftbinocularstext) |
| [`Route16Gate2FRightBinocularsText`](Route16Gate2F.md#route16gate2frightbinocularstext) | 41–43 | Text [`_Route16Gate2FRightBinocularsText`](Route16Gate2F.md#route16gate2frightbinocularstext) |

## English dialogue

### Route16Gate2FLittleBoyText

`_Route16Gate2FLittleBoyText` · [text/Route16Gate2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16Gate2F.asm#L1) · `Route16Gate2FLittleBoyText.Text`

~~~text
I'm going for a
ride with my girl
friend!
~~~

### Route16Gate2FLittleGirlText

`_Route16Gate2FLittleGirlText` · [text/Route16Gate2F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16Gate2F.asm#L7) · `Route16Gate2FLittleGirlText.Text`

~~~text
We're going
riding together!
~~~

### Route16Gate2FLeftBinocularsText

`_Route16Gate2FLeftBinocularsText` · [text/Route16Gate2F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16Gate2F.asm#L12) · `Route16Gate2FLeftBinocularsText.Text`

~~~text
Looked into the
binoculars.

It's CELADON DEPT.
STORE!
~~~

### Route16Gate2FRightBinocularsText

`_Route16Gate2FRightBinocularsText` · [text/Route16Gate2F.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16Gate2F.asm#L20) · `Route16Gate2FRightBinocularsText.Text`

~~~text
Looked into the
binoculars.

There's a long
path over water!
~~~

## Exits and connections

Sources · `data/maps/objects/Route16Gate2F.asm` and `data/maps/headers/Route16Gate2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 7, 7 | [Route16Gate1F](Route16Gate1F.md) | 9 |
