# SaffronPidgeyHouse

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 3 | `SAFFRONPIDGEYHOUSE_BRUNETTE_GIRL` | Fixe, est | `TEXT_SAFFRONPIDGEYHOUSE_BRUNETTE_GIRL` | [`SaffronPidgeyHouseBrunetteGirlText`](SaffronPidgeyHouse.md#saffronpidgeyhousebrunettegirltext) |
| 0, 4 | `SAFFRONPIDGEYHOUSE_PIDGEY` | Marche, axe nord–sud | `TEXT_SAFFRONPIDGEYHOUSE_PIDGEY` | [`SaffronPidgeyHousePidgeyText`](SaffronPidgeyHouse.md#saffronpidgeyhousepidgeytext) |
| 4, 1 | `SAFFRONPIDGEYHOUSE_YOUNGSTER` | Fixe, sud | `TEXT_SAFFRONPIDGEYHOUSE_YOUNGSTER` | [`SaffronPidgeyHouseYoungsterText`](SaffronPidgeyHouse.md#saffronpidgeyhouseyoungstertext) |
| 3, 3 | `SAFFRONPIDGEYHOUSE_PAPER` | Fixe, sans direction imposée | `TEXT_SAFFRONPIDGEYHOUSE_PAPER` | [`SaffronPidgeyHousePaperText`](SaffronPidgeyHouse.md#saffronpidgeyhousepapertext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### SaffronPidgeyHouseBrunetteGirlText

`_SaffronPidgeyHouseBrunetteGirlText` · [text/SaffronPidgeyHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronPidgeyHouse.asm#L1) · `SaffronPidgeyHouseBrunetteGirlText`

~~~text
Thank you for
writing. I hope
to see you soon!

Hey! Don't look
at my letter!
~~~

### SaffronPidgeyHousePidgeyText

`_SaffronPidgeyHousePidgeyText` · [text/SaffronPidgeyHouse.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronPidgeyHouse.asm#L10) · `SaffronPidgeyHousePidgeyText`

~~~text
PIDGEY: Kurukkoo!
~~~

### SaffronPidgeyHouseYoungsterText

`_SaffronPidgeyHouseYoungsterText` · [text/SaffronPidgeyHouse.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronPidgeyHouse.asm#L14) · `SaffronPidgeyHouseYoungsterText`

~~~text
The COPYCAT is
cute! I'm getting
her a POKé DOLL!
~~~

### SaffronPidgeyHousePaperText

`_SaffronPidgeyHousePaperText` · [text/SaffronPidgeyHouse.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronPidgeyHouse.asm#L20) · `SaffronPidgeyHousePaperText`

~~~text
I was given a PP
UP as a gift.

It's used for
increasing the PP
of techniques!
~~~

## Accès et passages

Sources · `data/maps/objects/SaffronPidgeyHouse.asm` et `data/maps/headers/SaffronPidgeyHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 4 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 4 |
