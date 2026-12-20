# Route15Gate2F

[Vers Parmanie](../routes-12-18.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_OaksAideHiText`](text_1.md#oaksaidehitext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 6, 2 | Décor | — | `TEXT_ROUTE15GATE2F_BINOCULARS` | [`Route15Gate2FBinocularsText`](Route15Gate2F.md#route15gate2fbinocularstext) |
| 4, 2 | `ROUTE15GATE2F_OAKS_AIDE` | Fixe, sud | `TEXT_ROUTE15GATE2F_OAKS_AIDE` | [`Route15Gate2FOaksAideText`](Route15Gate2F.md#route15gate2foaksaideexpalltext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 1, 2 | `Route15GateLeftBinoculars` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/Route15Gate2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`Route15Gate2FOaksAideText`](Route15Gate2F.md#route15gate2foaksaideexpalltext) | 10–27 | Tester `EVENT_GOT_EXP_ALL` → actif au départ : `.got_item` · Seuil `50` · Récompense `EXP_ALL` · Vérifier le Pokédex · Comparer `hOaksAideResult` à `OAKS_AIDE_GOT_ITEM` → différent : `.no_item` · Activer `EVENT_GOT_EXP_ALL` |
| `Route15Gate2FOaksAideText.got_item` | 29–30 | Texte [`_Route15Gate2FOaksAideExpAllText`](Route15Gate2F.md#route15gate2foaksaideexpalltext) |
| [`Route15Gate2FBinocularsText`](Route15Gate2F.md#route15gate2fbinocularstext) | 39–41 | Texte [`_Route15Gate2FBinocularsText`](Route15Gate2F.md#route15gate2fbinocularstext) |

## Dialogues anglais

### Route15Gate2FOaksAideExpAllText

`_Route15Gate2FOaksAideExpAllText` · [text/Route15Gate2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15Gate2F.asm#L1) · `Route15Gate2FOaksAideText.ExpAllText`

~~~text
EXP.ALL gives
EXP points to all
the POKéMON with
you, even if they
don't fight.

It does, however,
reduce the amount
of EXP for each
POKéMON.

If you don't need
it, you should
store it via PC.
~~~

### Route15Gate2FBinocularsText

`_Route15Gate2FBinocularsText` · [text/Route15Gate2F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15Gate2F.asm#L18) · `Route15Gate2FBinocularsText.Text`

~~~text
Looked into the
binoculars.

It looks like a
small island!
~~~

## Accès et passages

Sources · `data/maps/objects/Route15Gate2F.asm` et `data/maps/headers/Route15Gate2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 7, 7 | [Route15Gate1F](Route15Gate1F.md) | 5 |
