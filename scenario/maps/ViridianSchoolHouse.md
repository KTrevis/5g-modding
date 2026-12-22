# ViridianSchoolHouse

[Viridian City](../viridian.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 5 | `VIRIDIANSCHOOLHOUSE_BRUNETTE_GIRL` | Stationary, facing north | `TEXT_VIRIDIANSCHOOLHOUSE_BRUNETTE_GIRL` | [`ViridianSchoolHouseBrunetteGirlText`](ViridianSchoolHouse.md#viridianschoolhousebrunettegirltext) |
| 4, 1 | `VIRIDIANSCHOOLHOUSE_COOLTRAINER_F` | Stationary, facing south | `TEXT_VIRIDIANSCHOOLHOUSE_COOLTRAINER_F` | [`ViridianSchoolHouseCooltrainerFText`](ViridianSchoolHouse.md#viridianschoolhousecooltrainerftext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 3, 4 | `PrintNotebookText` | `ViridianSchoolNotebook` |
| 3, 0 | `PrintBlackboardLinkCableText` | `ViridianSchoolBlackboard` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### ViridianSchoolHouseBrunetteGirlText

`_ViridianSchoolHouseBrunetteGirlText` · [text/ViridianSchoolHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianSchoolHouse.asm#L1) · `ViridianSchoolHouseBrunetteGirlText`

~~~text
Whew! I'm trying
to memorize all
my notes.
~~~

### ViridianSchoolHouseCooltrainerFText

`_ViridianSchoolHouseCooltrainerFText` · [text/ViridianSchoolHouse.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianSchoolHouse.asm#L7) · `ViridianSchoolHouseCooltrainerFText`

~~~text
Okay!

Be sure to read
the blackboard
carefully!
~~~

## Exits and connections

Sources · `data/maps/objects/ViridianSchoolHouse.asm` and `data/maps/headers/ViridianSchoolHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 3 |
