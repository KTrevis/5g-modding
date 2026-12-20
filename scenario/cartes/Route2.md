# Route2

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 65 | Décor | — | `TEXT_ROUTE2_SIGN` | [`Route2SignText`](Route2.md#route2signtext) |
| 11, 11 | Décor | — | `TEXT_ROUTE2_DIGLETTS_CAVE_SIGN` | [`Route2DiglettsCaveSignText`](Route2.md#route2diglettscavesigntext) |
| 13, 54 | `ROUTE2_MOON_STONE` · visible au départ (`TOGGLE_ROUTE_2_ITEM_1`) · objet `MOON_STONE` | Fixe, sans direction imposée | `TEXT_ROUTE2_MOON_STONE` | `PickUpItemText` |
| 13, 45 | `ROUTE2_HP_UP` · visible au départ (`TOGGLE_ROUTE_2_ITEM_2`) · objet `HP_UP` | Fixe, sans direction imposée | `TEXT_ROUTE2_HP_UP` | `PickUpItemText` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### Route2SignText

`_Route2SignText` · [text/Route2.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route2.asm#L1) · `Route2SignText`

~~~text
ROUTE 2
VIRIDIAN CITY -
PEWTER CITY
~~~

### Route2DiglettsCaveSignText

`_Route2DiglettsCaveSignText` · [text/Route2.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route2.asm#L7) · `Route2DiglettsCaveSignText`

~~~text
DIGLETT's CAVE
~~~

## Accès et passages

Sources · `data/maps/objects/Route2.asm` et `data/maps/headers/Route2.asm`

Nord → [PewterCity](PewterCity.md) · Sud → [ViridianCity](ViridianCity.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 12, 9 | [DiglettsCaveRoute2](DiglettsCaveRoute2.md) | 1 |
| 2 | 3, 11 | [ViridianForestNorthGate](ViridianForestNorthGate.md) | 2 |
| 3 | 15, 19 | [Route2TradeHouse](Route2TradeHouse.md) | 1 |
| 4 | 16, 35 | [Route2Gate](Route2Gate.md) | 2 |
| 5 | 15, 39 | [Route2Gate](Route2Gate.md) | 3 |
| 6 | 3, 43 | [ViridianForestSouthGate](ViridianForestSouthGate.md) | 3 |
