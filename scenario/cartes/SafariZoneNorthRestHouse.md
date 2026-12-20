# SafariZoneNorthRestHouse

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 6, 3 | `SAFARIZONENORTHRESTHOUSE_SCIENTIST` | Marche, axe est–ouest | `TEXT_SAFARIZONENORTHRESTHOUSE_SCIENTIST` | [`SafariZoneNorthRestHouseScientistText`](SafariZoneNorthRestHouse.md#safarizonenorthresthousescientisttext) |
| 3, 4 | `SAFARIZONENORTHRESTHOUSE_SAFARI_ZONE_WORKER` | Fixe, sans direction imposée | `TEXT_SAFARIZONENORTHRESTHOUSE_SAFARI_ZONE_WORKER` | [`SafariZoneNorthRestHouseSafariZoneWorkerText`](SafariZoneNorthRestHouse.md#safarizonenorthresthousesafarizoneworkertext) |
| 1, 5 | `SAFARIZONENORTHRESTHOUSE_GENTLEMAN` | Marche, axe nord–sud | `TEXT_SAFARIZONENORTHRESTHOUSE_GENTLEMAN` | [`SafariZoneNorthRestHouseGentlemanText`](SafariZoneNorthRestHouse.md#safarizonenorthresthousegentlemantext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### SafariZoneNorthRestHouseScientistText

`_SafariZoneNorthRestHouseScientistText` · [text/SafariZoneNorthRestHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorthRestHouse.asm#L1) · `SafariZoneNorthRestHouseScientistText`

~~~text
You can keep any
item you find on
the ground here.

But, you'll run
out of time if
you try for all
of them at once!
~~~

### SafariZoneNorthRestHouseSafariZoneWorkerText

`_SafariZoneNorthRestHouseSafariZoneWorkerText` · [text/SafariZoneNorthRestHouse.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorthRestHouse.asm#L12) · `SafariZoneNorthRestHouseSafariZoneWorkerText`

~~~text
Go to the deepest
part of the
SAFARI ZONE. You
will win a prize!
~~~

### SafariZoneNorthRestHouseGentlemanText

`_SafariZoneNorthRestHouseGentlemanText` · [text/SafariZoneNorthRestHouse.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorthRestHouse.asm#L19) · `SafariZoneNorthRestHouseGentlemanText`

~~~text
My EEVEE evolved
into FLAREON!

But, a friend's
EEVEE turned into
a VAPOREON!
I wonder why?
~~~

## Accès et passages

Sources · `data/maps/objects/SafariZoneNorthRestHouse.asm` et `data/maps/headers/SafariZoneNorthRestHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | [SafariZoneNorth](SafariZoneNorth.md) | 9 |
| 2 | 3, 7 | [SafariZoneNorth](SafariZoneNorth.md) | 9 |
