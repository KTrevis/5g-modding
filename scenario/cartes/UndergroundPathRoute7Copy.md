# UndergroundPathRoute7Copy

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 2 | `UNDERGROUNDPATHROUTE7COPY_UNUSED_GIRL` | Fixe, sans direction imposée | `TEXT_UNDERGROUNDPATHROUTE7COPY_UNUSED_GIRL` | [`UndergroundPathRoute7CopyUnusedGirlText`](UndergroundPathRoute7Copy.md#undergroundpathroute7copyunusedgirltext) |
| 2, 4 | `UNDERGROUNDPATHROUTE7COPY_UNUSED_MIDDLE_AGED_MAN` | Fixe, sans direction imposée | `TEXT_UNDERGROUNDPATHROUTE7COPY_UNUSED_MIDDLE_AGED_MAN` | [`UndergroundPathRoute7CopyUnusedMiddleAgedManText`](UndergroundPathRoute7Copy.md#undergroundpathroute7copyunusedmiddleagedmantext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### UndergroundPathRoute7CopyUnusedGirlText

`_UndergroundPathRoute7CopyUnusedGirlText` · [text/UndergroundPathRoute7Copy.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/UndergroundPathRoute7Copy.asm#L1) · `UndergroundPathRoute7CopyUnusedGirlText`

~~~text
I want to shop at
the dept. store
in CELADON but...

There are so many
rough looking
people there.
~~~

### UndergroundPathRoute7CopyUnusedTeamRocketHadAHideoutText

`_UndergroundPathRoute7CopyUnusedTeamRocketHadAHideoutText` · [text/UndergroundPathRoute7Copy.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/UndergroundPathRoute7Copy.asm#L11) · `UndergroundPathRoute7CopyUnusedTeamRocketHadAHideoutText`

~~~text
TEAM ROCKET had a
secret hideout in
CELADON CITY?
~~~

### UndergroundPathRoute7CopyUnusedMiddleAgedManText

`_UndergroundPathRoute7CopyUnusedMiddleAgedManText` · [text/UndergroundPathRoute7Copy.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/UndergroundPathRoute7Copy.asm#L17) · `UndergroundPathRoute7CopyUnusedMiddleAgedManText`

~~~text
You're here to
shop in CELADON?

Just step outside
and head west!
~~~

### UndergroundPathRoute7CopyUnusedGoesUnderSaffronText

`_UndergroundPathRoute7CopyUnusedGoesUnderSaffronText` · [text/UndergroundPathRoute7Copy.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/UndergroundPathRoute7Copy.asm#L25) · `UndergroundPathRoute7CopyUnusedGoesUnderSaffronText`

~~~text
The UNDERGROUND
PATH goes beneath
SAFFRON and leads
to LAVENDER.

If you're heading
to CERULEAN, go
to the building
across the road.
~~~

## Accès et passages

Sources · `data/maps/objects/UndergroundPathRoute7Copy.asm` et `data/maps/headers/UndergroundPathRoute7Copy.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 6 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 6 |
| 3 | 4, 4 | [UndergroundPathWestEast](UndergroundPathWestEast.md) | 1 |
