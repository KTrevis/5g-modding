# SilphCoElevator

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 0 | Décor | — | `TEXT_SILPHCOELEVATOR_ELEVATOR` | `SilphCoElevatorElevatorText` |

## Conditions et déroulement

### `scripts/SilphCoElevator.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SilphCoElevator_Script` | 2–15 | Tester `BIT_CUR_MAP_USED_ELEVATOR` · Effacer `BIT_CUR_MAP_USED_ELEVATOR` |
| `SilphCoElevatorElevatorText` | 84–88 | Vers `SilphCoElevatorCopyWarpMapsScript` · Choisir l’étage |

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/SilphCoElevator.asm` et `data/maps/headers/SilphCoElevator.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 1, 3 | `UNUSED_MAP_ED` | 1 |
| 2 | 2, 3 | `UNUSED_MAP_ED` | 1 |
