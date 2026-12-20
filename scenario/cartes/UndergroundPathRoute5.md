# UndergroundPathRoute5

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_WannaTrade1Text`](text_7.md#wannatrade1text)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 3 | `UNDERGROUNDPATHROUTE5_LITTLE_GIRL` | Fixe, sans direction imposée | `TEXT_UNDERGROUNDPATHROUTE5_LITTLE_GIRL` | `UndergroundPathRoute5LittleGirlText` |

## Conditions et déroulement

### `scripts/UndergroundPathRoute5.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `UndergroundPathRoute5LittleGirlText` | 14–19 | Échange `TRADE_FOR_SPOT` · Proposer un échange |

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/UndergroundPathRoute5.asm` et `data/maps/headers/UndergroundPathRoute5.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 4 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 4 |
| 3 | 4, 4 | [UndergroundPathNorthSouth](UndergroundPathNorthSouth.md) | 1 |
