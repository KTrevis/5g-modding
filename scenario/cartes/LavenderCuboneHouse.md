# LavenderCuboneHouse

[Lavanville](../lavanville.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 5 | `LAVENDERCUBONEHOUSE_CUBONE` | Fixe, nord | `TEXT_LAVENDERCUBONEHOUSE_CUBONE` | [`LavenderCuboneHouseCuboneText`](LavenderCuboneHouse.md#lavendercubonehousecubonetext) |
| 2, 4 | `LAVENDERCUBONEHOUSE_BRUNETTE_GIRL` | Fixe, est | `TEXT_LAVENDERCUBONEHOUSE_BRUNETTE_GIRL` | [`LavenderCuboneHouseBrunetteGirlText`](LavenderCuboneHouse.md#lavendercubonehousebrunettegirlpoorcubonesmothertext) |

## Conditions et déroulement

### `scripts/LavenderCuboneHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`LavenderCuboneHouseBrunetteGirlText`](LavenderCuboneHouse.md#lavendercubonehousebrunettegirlpoorcubonesmothertext) | 18–23 | Tester `EVENT_RESCUED_MR_FUJI` → actif au départ : `.rescued_mr_fuji` · Texte [`_LavenderCuboneHouseBrunetteGirlPoorCubonesMotherText`](LavenderCuboneHouse.md#lavendercubonehousebrunettegirlpoorcubonesmothertext) |
| `LavenderCuboneHouseBrunetteGirlText.rescued_mr_fuji` | 25–26 | Texte [`_LavenderCuboneHouseBrunetteGirlGhostIsGoneText`](LavenderCuboneHouse.md#lavendercubonehousebrunettegirlghostisgonetext) |

## Dialogues anglais

### LavenderCuboneHouseCuboneText

`_LavenderCuboneHouseCuboneText` · [text/LavenderCuboneHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderCuboneHouse.asm#L1) · `LavenderCuboneHouseCuboneText`

~~~text
CUBONE: Kyarugoo!
~~~

### LavenderCuboneHouseBrunetteGirlPoorCubonesMotherText

`_LavenderCuboneHouseBrunetteGirlPoorCubonesMotherText` · [text/LavenderCuboneHouse.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderCuboneHouse.asm#L5) · `LavenderCuboneHouseBrunetteGirlText.PoorCubonesMotherText`

~~~text
I hate those
horrible ROCKETs!

That poor CUBONE's
mother...

It was killed
trying to escape
from TEAM ROCKET!
~~~

### LavenderCuboneHouseBrunetteGirlGhostIsGoneText

`_LavenderCuboneHouseBrunetteGirlGhostIsGoneText` · [text/LavenderCuboneHouse.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderCuboneHouse.asm#L17) · `LavenderCuboneHouseBrunetteGirlText.TheGhostIsGoneText`

~~~text
The GHOST of
POKéMON TOWER is
gone!

Someone must have
soothed its
restless soul!
~~~

## Accès et passages

Sources · `data/maps/objects/LavenderCuboneHouse.asm` et `data/maps/headers/LavenderCuboneHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 5 |
