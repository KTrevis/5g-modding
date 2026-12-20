# SafariZoneEastRestHouse

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 3 | `SAFARIZONEEASTRESTHOUSE_SCIENTIST` | Marche, axe nord–sud | `TEXT_SAFARIZONEEASTRESTHOUSE_SCIENTIST` | [`SafariZoneEastRestHouseScientistText`](SafariZoneEastRestHouse.md#safarizoneeastresthousescientisttext) |
| 4, 2 | `SAFARIZONEEASTRESTHOUSE_ROCKER` | Fixe, sans direction imposée | `TEXT_SAFARIZONEEASTRESTHOUSE_ROCKER` | [`SafariZoneEastRestHouseRockerText`](SafariZoneEastRestHouse.md#safarizoneeastresthouserockertext) |
| 5, 2 | `SAFARIZONEEASTRESTHOUSE_SILPH_WORKER_M` | Fixe, sans direction imposée | `TEXT_SAFARIZONEEASTRESTHOUSE_SILPH_WORKER_M` | [`SafariZoneEastRestHouseSilphWorkerMText`](SafariZoneEastRestHouse.md#safarizoneeastresthousesilphworkermtext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### SafariZoneEastRestHouseScientistText

`_SafariZoneEastRestHouseScientistText` · [text/SafariZoneEastRestHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneEastRestHouse.asm#L1) · `SafariZoneEastRestHouseScientistText`

~~~text
How many did you
catch? I'm bushed
from the work!
~~~

### SafariZoneEastRestHouseRockerText

`_SafariZoneEastRestHouseRockerText` · [text/SafariZoneEastRestHouse.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneEastRestHouse.asm#L7) · `SafariZoneEastRestHouseRockerText`

~~~text
I caught a
CHANSEY!

That makes this
all worthwhile!
~~~

### SafariZoneEastRestHouseSilphWorkerMText

`_SafariZoneEastRestHouseSilphWorkerMText` · [text/SafariZoneEastRestHouse.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneEastRestHouse.asm#L15) · `SafariZoneEastRestHouseSilphWorkerMText`

~~~text
Whew! I'm tired
from all the fun!
~~~

## Accès et passages

Sources · `data/maps/objects/SafariZoneEastRestHouse.asm` et `data/maps/headers/SafariZoneEastRestHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | [SafariZoneEast](SafariZoneEast.md) | 5 |
| 2 | 3, 7 | [SafariZoneEast](SafariZoneEast.md) | 5 |
