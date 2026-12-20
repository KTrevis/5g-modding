# Route16Gate2F

[Vers Parmanie](../routes-12-18.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 2 | Décor | — | `TEXT_ROUTE16GATE2F_LEFT_BINOCULARS` | [`Route16Gate2FLeftBinocularsText`](Route16Gate2F.md#route16gate2fleftbinocularstext) |
| 6, 2 | Décor | — | `TEXT_ROUTE16GATE2F_RIGHT_BINOCULARS` | [`Route16Gate2FRightBinocularsText`](Route16Gate2F.md#route16gate2frightbinocularstext) |
| 4, 2 | `ROUTE16GATE2F_LITTLE_BOY` | Fixe, sans direction imposée | `TEXT_ROUTE16GATE2F_LITTLE_BOY` | [`Route16Gate2FLittleBoyText`](Route16Gate2F.md#route16gate2flittleboytext) |
| 2, 5 | `ROUTE16GATE2F_LITTLE_GIRL` | Marche, axe est–ouest | `TEXT_ROUTE16GATE2F_LITTLE_GIRL` | [`Route16Gate2FLittleGirlText`](Route16Gate2F.md#route16gate2flittlegirltext) |

## Conditions et déroulement

### `scripts/Route16Gate2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`Route16Gate2FLittleBoyText`](Route16Gate2F.md#route16gate2flittleboytext) | 12–15 | Texte [`_Route16Gate2FLittleBoyText`](Route16Gate2F.md#route16gate2flittleboytext) |
| [`Route16Gate2FLittleGirlText`](Route16Gate2F.md#route16gate2flittlegirltext) | 22–25 | Texte [`_Route16Gate2FLittleGirlText`](Route16Gate2F.md#route16gate2flittlegirltext) |
| [`Route16Gate2FLeftBinocularsText`](Route16Gate2F.md#route16gate2fleftbinocularstext) | 32–34 | Texte [`_Route16Gate2FLeftBinocularsText`](Route16Gate2F.md#route16gate2fleftbinocularstext) |
| [`Route16Gate2FRightBinocularsText`](Route16Gate2F.md#route16gate2frightbinocularstext) | 41–43 | Texte [`_Route16Gate2FRightBinocularsText`](Route16Gate2F.md#route16gate2frightbinocularstext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/Route16Gate2F.asm` et `data/maps/headers/Route16Gate2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 7, 7 | [Route16Gate1F](Route16Gate1F.md) | 9 |
