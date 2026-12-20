# SafariZoneWestRestHouse

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 4 | `SAFARIZONEWESTRESTHOUSE_SCIENTIST` | Marche, toutes directions | `TEXT_SAFARIZONEWESTRESTHOUSE_SCIENTIST` | [`SafariZoneWestRestHouseScientistText`](SafariZoneWestRestHouse.md#safarizonewestresthousescientisttext) |
| 0, 2 | `SAFARIZONEWESTRESTHOUSE_COOLTRAINER_M` | Fixe, est | `TEXT_SAFARIZONEWESTRESTHOUSE_COOLTRAINER_M` | [`SafariZoneWestRestHouseCooltrainerMText`](SafariZoneWestRestHouse.md#safarizonewestresthousecooltrainermtext) |
| 6, 2 | `SAFARIZONEWESTRESTHOUSE_SILPH_WORKER_F` | Fixe, sud | `TEXT_SAFARIZONEWESTRESTHOUSE_SILPH_WORKER_F` | [`SafariZoneWestRestHouseSilphWorkerFText`](SafariZoneWestRestHouse.md#safarizonewestresthousesilphworkerftext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### SafariZoneWestRestHouseScientistText

`_SafariZoneWestRestHouseScientistText` · [text/SafariZoneWestRestHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWestRestHouse.asm#L1) · `SafariZoneWestRestHouseScientistText`

~~~text
Tossing ROCKs at
POKéMON might
make them run,
but they'll be
easier to catch.
~~~

### SafariZoneWestRestHouseCooltrainerMText

`_SafariZoneWestRestHouseCooltrainerMText` · [text/SafariZoneWestRestHouse.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWestRestHouse.asm#L9) · `SafariZoneWestRestHouseCooltrainerMText`

~~~text
Using BAIT will
make POKéMON
easier to catch.
~~~

### SafariZoneWestRestHouseSilphWorkerFText

`_SafariZoneWestRestHouseSilphWorkerFText` · [text/SafariZoneWestRestHouse.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWestRestHouse.asm#L15) · `SafariZoneWestRestHouseSilphWorkerFText`

~~~text
I hiked a lot, but
I didn't see any
POKéMON I wanted.
~~~

## Accès et passages

Sources · `data/maps/objects/SafariZoneWestRestHouse.asm` et `data/maps/headers/SafariZoneWestRestHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | [SafariZoneWest](SafariZoneWest.md) | 8 |
| 2 | 3, 7 | [SafariZoneWest](SafariZoneWest.md) | 8 |
