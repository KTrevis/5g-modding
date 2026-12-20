# Route12Gate2F

[Vers Parmanie](../routes-12-18.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 2 | Décor | — | `TEXT_ROUTE12GATE2F_LEFT_BINOCULARS` | [`Route12Gate2FLeftBinocularsText`](Route12Gate2F.md#route12gate2fleftbinocularstext) |
| 6, 2 | Décor | — | `TEXT_ROUTE12GATE2F_RIGHT_BINOCULARS` | [`Route12Gate2FRightBinocularsText`](Route12Gate2F.md#route12gate2frightbinocularstext) |
| 3, 4 | `ROUTE12GATE2F_BRUNETTE_GIRL` | Marche, axe nord–sud | `TEXT_ROUTE12GATE2F_BRUNETTE_GIRL` | [`Route12Gate2FBrunetteGirlText`](Route12Gate2F.md#route12gate2fbrunettegirlyoucanhavethistext) |

## Conditions et déroulement

### `scripts/Route12Gate2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`Route12Gate2FBrunetteGirlText`](Route12Gate2F.md#route12gate2fbrunettegirlyoucanhavethistext) | 11–22 | Tester `EVENT_GOT_TM39` → retenue : `.got_item` · Texte [`_Route12Gate2FBrunetteGirlYouCanHaveThisText`](Route12Gate2F.md#route12gate2fbrunettegirlyoucanhavethistext) · Proposer `TM_SWIFT` × 1 → échec : `.bag_full` · Texte [`_Route12Gate2FBrunetteGirlReceivedTM39Text`](Route12Gate2F.md#route12gate2fbrunettegirlreceivedtm39text) · Activer `EVENT_GOT_TM39` |
| `Route12Gate2FBrunetteGirlText.bag_full` | 24–26 | Texte [`_Route12Gate2FBrunetteGirlTM39NoRoomText`](Route12Gate2F.md#route12gate2fbrunettegirltm39noroomtext) |
| `Route12Gate2FBrunetteGirlText.got_item` | 28–29 | Texte [`_Route12Gate2FBrunetteGirlTM39ExplanationText`](Route12Gate2F.md#route12gate2fbrunettegirltm39explanationtext) |
| [`Route12Gate2FLeftBinocularsText`](Route12Gate2F.md#route12gate2fleftbinocularstext) | 51–53 | Texte [`_Route12Gate2FLeftBinocularsText`](Route12Gate2F.md#route12gate2fleftbinocularstext) |
| [`Route12Gate2FRightBinocularsText`](Route12Gate2F.md#route12gate2frightbinocularstext) | 60–62 | Texte [`_Route12Gate2FRightBinocularsText`](Route12Gate2F.md#route12gate2frightbinocularstext) |
| `GateUpstairsScript_PrintIfFacingUp` | 69–73 | Comparer `wSpritePlayerStateData1FacingDirection` à `SPRITE_FACING_UP` → égal : `.up` |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/Route12Gate2F.asm` et `data/maps/headers/Route12Gate2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 7, 7 | [Route12Gate1F](Route12Gate1F.md) | 5 |
