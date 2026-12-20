# VermilionPidgeyHouse

[Carmin sur Mer](../carmin.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 3 | `VERMILIONPIDGEYHOUSE_YOUNGSTER` | Fixe, ouest | `TEXT_VERMILIONPIDGEYHOUSE_YOUNGSTER` | [`VermilionPidgeyHouseYoungsterText`](VermilionPidgeyHouse.md#vermilionpidgeyhouseyoungstertext) |
| 3, 5 | `VERMILIONPIDGEYHOUSE_PIDGEY` | Marche, axe est–ouest | `TEXT_VERMILIONPIDGEYHOUSE_PIDGEY` | [`VermilionPidgeyHousePidgeyText`](VermilionPidgeyHouse.md#vermilionpidgeyhousepidgeytext) |
| 4, 3 | `VERMILIONPIDGEYHOUSE_LETTER` | Fixe, sans direction imposée | `TEXT_VERMILIONPIDGEYHOUSE_LETTER` | [`VermilionPidgeyHouseLetterText`](VermilionPidgeyHouse.md#vermilionpidgeyhouselettertext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### VermilionPidgeyHouseYoungsterText

`_VermilionPidgeyHouseYoungsterText` · [text/VermilionPidgeyHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionPidgeyHouse.asm#L1) · `VermilionPidgeyHouseYoungsterText`

~~~text
I'm getting my
PIDGEY to fly a
letter to SAFFRON
in the north!
~~~

### VermilionPidgeyHousePidgeyText

`_VermilionPidgeyHousePidgeyText` · [text/VermilionPidgeyHouse.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionPidgeyHouse.asm#L8) · `VermilionPidgeyHousePidgeyText`

~~~text
PIDGEY: Kurukkoo!
~~~

### VermilionPidgeyHouseLetterText

`_VermilionPidgeyHouseLetterText` · [text/VermilionPidgeyHouse.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionPidgeyHouse.asm#L12) · `VermilionPidgeyHouseLetterText`

~~~text
Dear PIPPI, I hope
to see you soon.

I heard SAFFRON
has problems with
TEAM ROCKET.

VERMILION appears
to be safe.
~~~

## Accès et passages

Sources · `data/maps/objects/VermilionPidgeyHouse.asm` et `data/maps/headers/VermilionPidgeyHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 5 |
