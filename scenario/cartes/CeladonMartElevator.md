# CeladonMartElevator

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 0 | Décor | — | `TEXT_CELADONMARTELEVATOR` | `CeladonMartElevatorText` |

## Conditions et déroulement

### `scripts/CeladonMartElevator.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CeladonMartElevator_Script` | 2–15 | Tester `BIT_CUR_MAP_USED_ELEVATOR` · Effacer `BIT_CUR_MAP_USED_ELEVATOR` |
| `CeladonMartElevatorText` | 69–73 | Vers `CeladonMartElevatorCopyWarpMapsScript` · Choisir l’étage |

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/CeladonMartElevator.asm` et `data/maps/headers/CeladonMartElevator.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 1, 3 | [CeladonMart1F](CeladonMart1F.md) | 6 |
| 2 | 2, 3 | [CeladonMart1F](CeladonMart1F.md) | 6 |
