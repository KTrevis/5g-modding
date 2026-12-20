# Route11Gate2F

[Route 11, Cave Taupiqueur et traversée de la Grotte](../grotte.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_WannaTrade1Text`](text_7.md#wannatrade1text) · [`_OaksAideHiText`](text_1.md#oaksaidehitext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 2 | Décor | — | `TEXT_ROUTE11GATE2F_LEFT_BINOCULARS` | [`Route11Gate2FLeftBinocularsText`](Route11Gate2F.md#route11gate2fleftbinocularssnorlaxtext) |
| 6, 2 | Décor | — | `TEXT_ROUTE11GATE2F_RIGHT_BINOCULARS` | [`Route11Gate2FRightBinocularsText`](Route11Gate2F.md#route11gate2frightbinocularstext) |
| 4, 2 | `ROUTE11GATE2F_YOUNGSTER` | Marche, axe est–ouest | `TEXT_ROUTE11GATE2F_YOUNGSTER` | `Route11Gate2FYoungsterText` |
| 2, 6 | `ROUTE11GATE2F_OAKS_AIDE` | Fixe, sans direction imposée | `TEXT_ROUTE11GATE2F_OAKS_AIDE` | [`Route11Gate2FOaksAideText`](Route11Gate2F.md#route11gate2foaksaideitemfinderdescriptiontext) |

## Conditions et déroulement

### `scripts/Route11Gate2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route11Gate2FYoungsterText` | 12–15 | Proposer un échange |
| [`Route11Gate2FOaksAideText`](Route11Gate2F.md#route11gate2foaksaideitemfinderdescriptiontext) | 20–38 | Tester `EVENT_GOT_ITEMFINDER` → retenue : `.got_item` · Seuil `30` · Récompense `ITEMFINDER` · Vérifier le Pokédex · Activer `EVENT_GOT_ITEMFINDER` |
| `Route11Gate2FOaksAideText.got_item` | 40–41 | Texte [`_Route11Gate2FOaksAideItemfinderDescriptionText`](Route11Gate2F.md#route11gate2foaksaideitemfinderdescriptiontext) |
| [`Route11Gate2FLeftBinocularsText`](Route11Gate2F.md#route11gate2fleftbinocularssnorlaxtext) | 50–57 | Comparer `wSpritePlayerStateData1FacingDirection` à `SPRITE_FACING_UP` → différent : `GateUpstairsScript_PrintIfFacingUp` · Tester `EVENT_BEAT_ROUTE12_SNORLAX` · Texte [`_Route11Gate2FLeftBinocularsSnorlaxText`](Route11Gate2F.md#route11gate2fleftbinocularssnorlaxtext) · Texte [`_Route11Gate2FLeftBinocularsNoSnorlaxText`](Route11Gate2F.md#route11gate2fleftbinocularsnosnorlaxtext) |
| [`Route11Gate2FRightBinocularsText`](Route11Gate2F.md#route11gate2frightbinocularstext) | 71–73 | Texte [`_Route11Gate2FRightBinocularsText`](Route11Gate2F.md#route11gate2frightbinocularstext) |

## Dialogues anglais

### Route11Gate2FOaksAideItemfinderDescriptionText

`_Route11Gate2FOaksAideItemfinderDescriptionText` · [text/Route11Gate2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11Gate2F.asm#L1) · `Route11Gate2FOaksAideText.ItemfinderDescriptionText`

~~~text
There are items on
the ground that
can't be seen.

ITEMFINDER will
detect an item
close to you.

It can't pinpoint
it, so you have
to look yourself!
~~~

### Route11Gate2FLeftBinocularsSnorlaxText

`_Route11Gate2FLeftBinocularsSnorlaxText` · [text/Route11Gate2F.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11Gate2F.asm#L15) · `Route11Gate2FLeftBinocularsText.SnorlaxText`

~~~text
Looked into the
binoculars.

A big POKéMON is
asleep on a road!
~~~

### Route11Gate2FLeftBinocularsNoSnorlaxText

`_Route11Gate2FLeftBinocularsNoSnorlaxText` · [text/Route11Gate2F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11Gate2F.asm#L23) · `Route11Gate2FLeftBinocularsText.NoSnorlaxText`

~~~text
Looked into the
binoculars.

It's a beautiful
view!
~~~

### Route11Gate2FRightBinocularsText

`_Route11Gate2FRightBinocularsText` · [text/Route11Gate2F.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11Gate2F.asm#L31) · `Route11Gate2FRightBinocularsText.Text`

~~~text
Looked into the
binoculars.

The only way to
get from CERULEAN
CITY to LAVENDER
is by way of the
ROCK TUNNEL.
~~~

## Accès et passages

Sources · `data/maps/objects/Route11Gate2F.asm` et `data/maps/headers/Route11Gate2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 7, 7 | [Route11Gate1F](Route11Gate1F.md) | 5 |
