# Route18Gate2F

[Vers Parmanie](../routes-12-18.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_WannaTrade1Text`](text_7.md#wannatrade1text)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 2 | Décor | — | `TEXT_ROUTE18GATE2F_LEFT_BINOCULARS` | [`Route18Gate2FLeftBinocularsText`](Route18Gate2F.md#route18gate2fleftbinocularstext) |
| 6, 2 | Décor | — | `TEXT_ROUTE18GATE2F_RIGHT_BINOCULARS` | [`Route18Gate2FRightBinocularsText`](Route18Gate2F.md#route18gate2frightbinocularstext) |
| 4, 2 | `ROUTE18GATE2F_YOUNGSTER` | Marche, axe est–ouest | `TEXT_ROUTE18GATE2F_YOUNGSTER` | `Route18Gate2FYoungsterText` |

## Conditions et déroulement

### `scripts/Route18Gate2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route18Gate2FYoungsterText` | 11–15 | Échange `TRADE_FOR_MARC` · Proposer un échange |
| [`Route18Gate2FLeftBinocularsText`](Route18Gate2F.md#route18gate2fleftbinocularstext) | 18–20 | Texte [`_Route18Gate2FLeftBinocularsText`](Route18Gate2F.md#route18gate2fleftbinocularstext) |
| [`Route18Gate2FRightBinocularsText`](Route18Gate2F.md#route18gate2frightbinocularstext) | 27–29 | Texte [`_Route18Gate2FRightBinocularsText`](Route18Gate2F.md#route18gate2frightbinocularstext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/Route18Gate2F.asm` et `data/maps/headers/Route18Gate2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 7, 7 | [Route18Gate1F](Route18Gate1F.md) | 5 |
