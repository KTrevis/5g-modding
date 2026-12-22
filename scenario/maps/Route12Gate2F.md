# Route12Gate2F

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 1, 2 | Scenery | — | `TEXT_ROUTE12GATE2F_LEFT_BINOCULARS` | [`Route12Gate2FLeftBinocularsText`](Route12Gate2F.md#route12gate2fleftbinocularstext) |
| 6, 2 | Scenery | — | `TEXT_ROUTE12GATE2F_RIGHT_BINOCULARS` | [`Route12Gate2FRightBinocularsText`](Route12Gate2F.md#route12gate2frightbinocularstext) |
| 3, 4 | `ROUTE12GATE2F_BRUNETTE_GIRL` | Walks north–south | `TEXT_ROUTE12GATE2F_BRUNETTE_GIRL` | [`Route12Gate2FBrunetteGirlText`](Route12Gate2F.md#route12gate2fbrunettegirlyoucanhavethistext) |

## Conditions and sequence

### `scripts/Route12Gate2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`Route12Gate2FBrunetteGirlText`](Route12Gate2F.md#route12gate2fbrunettegirlyoucanhavethistext) | 11–22 | Check `EVENT_GOT_TM39` → selected: `.got_item` · Text [`_Route12Gate2FBrunetteGirlYouCanHaveThisText`](Route12Gate2F.md#route12gate2fbrunettegirlyoucanhavethistext) · Offer `TM_SWIFT` × 1 → failure: `.bag_full` · Text [`_Route12Gate2FBrunetteGirlReceivedTM39Text`](Route12Gate2F.md#route12gate2fbrunettegirlreceivedtm39text) · Set `EVENT_GOT_TM39` |
| `Route12Gate2FBrunetteGirlText.bag_full` | 24–26 | Text [`_Route12Gate2FBrunetteGirlTM39NoRoomText`](Route12Gate2F.md#route12gate2fbrunettegirltm39noroomtext) |
| `Route12Gate2FBrunetteGirlText.got_item` | 28–29 | Text [`_Route12Gate2FBrunetteGirlTM39ExplanationText`](Route12Gate2F.md#route12gate2fbrunettegirltm39explanationtext) |
| [`Route12Gate2FLeftBinocularsText`](Route12Gate2F.md#route12gate2fleftbinocularstext) | 51–53 | Text [`_Route12Gate2FLeftBinocularsText`](Route12Gate2F.md#route12gate2fleftbinocularstext) |
| [`Route12Gate2FRightBinocularsText`](Route12Gate2F.md#route12gate2frightbinocularstext) | 60–62 | Text [`_Route12Gate2FRightBinocularsText`](Route12Gate2F.md#route12gate2frightbinocularstext) |
| `GateUpstairsScript_PrintIfFacingUp` | 69–73 | Compare `wSpritePlayerStateData1FacingDirection` to `SPRITE_FACING_UP` → equal: `.up` |

## English dialogue

### Route12Gate2FBrunetteGirlYouCanHaveThisText

`_Route12Gate2FBrunetteGirlYouCanHaveThisText` · [text/Route12Gate2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12Gate2F.asm#L1) · `Route12Gate2FBrunetteGirlText.YouCanHaveThisText`

~~~text
My POKéMON's
ashes are stored
in POKéMON TOWER.

You can have this
TM. I don't need
it any more...
~~~

### Route12Gate2FBrunetteGirlReceivedTM39Text

`_Route12Gate2FBrunetteGirlReceivedTM39Text` · [text/Route12Gate2F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12Gate2F.asm#L11) · `Route12Gate2FBrunetteGirlText.ReceivedTM39Text`

~~~text
<PLAYER> received
TM39!
~~~

### Route12Gate2FBrunetteGirlTM39ExplanationText

`_Route12Gate2FBrunetteGirlTM39ExplanationText` · [text/Route12Gate2F.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12Gate2F.asm#L16) · `Route12Gate2FBrunetteGirlText.TM39ExplanationText`

~~~text
TM39 is a move
called SWIFT.

It's very accurate,
so use it during
battles you can't
afford to lose.
~~~

### Route12Gate2FBrunetteGirlTM39NoRoomText

`_Route12Gate2FBrunetteGirlTM39NoRoomText` · [text/Route12Gate2F.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12Gate2F.asm#L26) · `Route12Gate2FBrunetteGirlText.TM39NoRoomText`

~~~text
You don't have
room for this.
~~~

### Route12Gate2FLeftBinocularsText

`_Route12Gate2FLeftBinocularsText` · [text/Route12Gate2F.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12Gate2F.asm#L31) · `Route12Gate2FLeftBinocularsText.Text`

~~~text
Looked into the
binoculars.

A man fishing!
~~~

### Route12Gate2FRightBinocularsText

`_Route12Gate2FRightBinocularsText` · [text/Route12Gate2F.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12Gate2F.asm#L38) · `Route12Gate2FRightBinocularsText.Text`

~~~text
Looked into the
binoculars.

It's POKéMON TOWER!
~~~

## Exits and connections

Sources · `data/maps/objects/Route12Gate2F.asm` and `data/maps/headers/Route12Gate2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 7, 7 | [Route12Gate1F](Route12Gate1F.md) | 5 |
