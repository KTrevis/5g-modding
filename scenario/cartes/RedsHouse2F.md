# RedsHouse2F

[Bourg Palette](../bourg-palette.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 1 | `OpenRedsPC` | `SPRITE_FACING_UP` |
| 3, 5 | `PrintRedSNESText` | `ANY_FACING` |

## Conditions et déroulement

### `scripts/RedsHouse2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `RedsHouse2FDefaultScript` | 13–19 | Orientation `PLAYER_DIR_UP` · Suite → `RedsHouse2FNoopScript` |

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/RedsHouse2F.asm` et `data/maps/headers/RedsHouse2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 7, 1 | [RedsHouse1F](RedsHouse1F.md) | 3 |
