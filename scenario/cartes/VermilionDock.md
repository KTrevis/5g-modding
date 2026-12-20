# VermilionDock

[Carmin sur Mer](../carmin.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

Aucun acteur, décor interactif ou événement caché déclaré dans ces tables.

## Conditions et déroulement

### `scripts/VermilionDock.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `VermilionDock_Script` | 2–28 | Tester `EVENT_STARTED_WALKING_OUT_OF_DOCK` → actif au départ : `.walking_out_of_dock` · Tester `EVENT_GOT_HM01` → inactif au départ : retour · Comparer `wDestinationWarpID` à `$1` → différent : retour · Tester `EVENT_SS_ANNE_LEFT` → inactif au départ : `VermilionDockSSAnneLeavesScript` · Activer `EVENT_STARTED_WALKING_OUT_OF_DOCK` · Activer `BIT_SCRIPTED_MOVEMENT_STATE` |
| `VermilionDock_Script` | 2–28 | Direction `PAD_UP` |
| `VermilionDock_Script.walking_out_of_dock` | 30–37 | Tester `EVENT_WALKED_OUT_OF_DOCK` → actif au départ : retour · Activer `EVENT_WALKED_OUT_OF_DOCK` |
| `VermilionDockSSAnneLeavesScript` | 40–79 | Activer `EVENT_SS_ANNE_LEFT` |

## Dialogues anglais

### VermilionDockUnusedText

`_VermilionDockUnusedText` · [text/VermilionDock.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionDock.asm#L1) · `VermilionDockUnusedText`

*Entrée vide dans la version 1G.*

## Accès et passages

Sources · `data/maps/objects/VermilionDock.asm` et `data/maps/headers/VermilionDock.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 14, 0 | Retour dynamique (`LAST_MAP`) | 6 |
| 2 | 14, 2 | [SSAnne1F](SSAnne1F.md) | 2 |
