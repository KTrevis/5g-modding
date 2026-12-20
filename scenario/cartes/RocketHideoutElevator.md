# RocketHideoutElevator

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 1 | Décor | — | `TEXT_ROCKETHIDEOUTELEVATOR` | [`RocketHideoutElevatorText`](RocketHideoutElevator.md#rockethideoutelevatorappearstoneedkeytext) |

## Conditions et déroulement

### `scripts/RocketHideoutElevator.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `RocketHideoutElevator_Script` | 2–15 | Tester `BIT_CUR_MAP_USED_ELEVATOR` · Effacer `BIT_CUR_MAP_USED_ELEVATOR` |
| [`RocketHideoutElevatorText`](RocketHideoutElevator.md#rockethideoutelevatorappearstoneedkeytext) | 68–75 | Vérifier le sac `LIFT_KEY` → absent : `.no_key` · Vers `RocketHideoutElevatorScript` · Choisir l’étage |
| `RocketHideoutElevatorText.no_key` | 77–78 | Texte [`_RocketHideoutElevatorAppearsToNeedKeyText`](RocketHideoutElevator.md#rockethideoutelevatorappearstoneedkeytext) |

## Dialogues anglais

### RocketHideoutElevatorAppearsToNeedKeyText

`_RocketHideoutElevatorAppearsToNeedKeyText` · [text/RocketHideoutElevator.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutElevator.asm#L1) · `RocketHideoutElevatorText.AppearsToNeedKeyText`

~~~text
It appears to
need a key.
~~~

## Accès et passages

Sources · `data/maps/objects/RocketHideoutElevator.asm` et `data/maps/headers/RocketHideoutElevator.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 1 | [RocketHideoutB1F](RocketHideoutB1F.md) | 3 |
| 2 | 3, 1 | [RocketHideoutB1F](RocketHideoutB1F.md) | 5 |
