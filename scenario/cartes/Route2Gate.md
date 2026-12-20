# Route2Gate

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_OaksAideHiText`](text_1.md#oaksaidehitext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 4 | `ROUTE2GATE_OAKS_AIDE` | Fixe, ouest | `TEXT_ROUTE2GATE_OAKS_AIDE` | [`Route2GateOaksAideText`](Route2Gate.md#route2gateoaksaideflashexplanationtext) |
| 5, 4 | `ROUTE2GATE_YOUNGSTER` | Marche, axe est–ouest | `TEXT_ROUTE2GATE_YOUNGSTER` | [`Route2GateYoungsterText`](Route2Gate.md#route2gateyoungstertext) |

## Conditions et déroulement

### `scripts/Route2Gate.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`Route2GateOaksAideText`](Route2Gate.md#route2gateoaksaideflashexplanationtext) | 10–27 | Tester `EVENT_GOT_HM05` → actif au départ : `.got_item` · Seuil `10` · Récompense `HM_FLASH` · Vérifier le Pokédex · Comparer `hOaksAideResult` à `OAKS_AIDE_GOT_ITEM` → différent : `.no_item` · Activer `EVENT_GOT_HM05` |
| `Route2GateOaksAideText.got_item` | 29–30 | Texte [`_Route2GateOaksAideFlashExplanationText`](Route2Gate.md#route2gateoaksaideflashexplanationtext) |

## Dialogues anglais

### Route2GateOaksAideFlashExplanationText

`_Route2GateOaksAideFlashExplanationText` · [text/Route2Gate.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route2Gate.asm#L1) · `Route2GateOaksAideText.FlashExplanationText`

~~~text
The HM FLASH
lights even the
darkest dungeons.
~~~

### Route2GateYoungsterText

`_Route2GateYoungsterText` · [text/Route2Gate.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route2Gate.asm#L7) · `Route2GateYoungsterText`

~~~text
Once a POKéMON
learns FLASH, you
can get through
ROCK TUNNEL.
~~~

## Accès et passages

Sources · `data/maps/objects/Route2Gate.asm` et `data/maps/headers/Route2Gate.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 0 | Retour dynamique (`LAST_MAP`) | 4 |
| 2 | 5, 0 | Retour dynamique (`LAST_MAP`) | 4 |
| 3 | 4, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 4 | 5, 7 | Retour dynamique (`LAST_MAP`) | 5 |
