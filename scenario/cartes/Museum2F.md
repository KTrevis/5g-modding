# Museum2F

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 11, 2 | Décor | — | `TEXT_MUSEUM2F_SPACE_SHUTTLE_SIGN` | [`Museum2FSpaceShuttleSignText`](Museum2F.md#museum2fspaceshuttlesigntext) |
| 2, 5 | Décor | — | `TEXT_MUSEUM2F_MOON_STONE_SIGN` | [`Museum2FMoonStoneSignText`](Museum2F.md#museum2fmoonstonesigntext) |
| 1, 7 | `MUSEUM2F_YOUNGSTER` | Marche, axe est–ouest | `TEXT_MUSEUM2F_YOUNGSTER` | [`Museum2FYoungsterText`](Museum2F.md#museum2fyoungstertext) |
| 0, 5 | `MUSEUM2F_GRAMPS` | Fixe, sud | `TEXT_MUSEUM2F_GRAMPS` | [`Museum2FGrampsText`](Museum2F.md#museum2fgrampstext) |
| 7, 5 | `MUSEUM2F_SCIENTIST` | Fixe, sud | `TEXT_MUSEUM2F_SCIENTIST` | [`Museum2FScientistText`](Museum2F.md#museum2fscientisttext) |
| 11, 5 | `MUSEUM2F_BRUNETTE_GIRL` | Fixe, sans direction imposée | `TEXT_MUSEUM2F_BRUNETTE_GIRL` | [`Museum2FBrunetteGirlText`](Museum2F.md#museum2fbrunettegirltext) |
| 12, 5 | `MUSEUM2F_HIKER` | Fixe, sud | `TEXT_MUSEUM2F_HIKER` | [`Museum2FHikerText`](Museum2F.md#museum2fhikertext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### Museum2FYoungsterText

`_Museum2FYoungsterText` · [text/Museum2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum2F.asm#L1) · `Museum2FYoungsterText`

~~~text
MOON STONE?

What's so special
about it?
~~~

### Museum2FGrampsText

`_Museum2FGrampsText` · [text/Museum2F.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum2F.asm#L8) · `Museum2FGrampsText`

~~~text
July 20, 1969!

The 1st lunar
landing!

I bought a color
TV to watch it!
~~~

### Museum2FScientistText

`_Museum2FScientistText` · [text/Museum2F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum2F.asm#L18) · `Museum2FScientistText`

~~~text
We have a space
exhibit now.
~~~

### Museum2FBrunetteGirlText

`_Museum2FBrunetteGirlText` · [text/Museum2F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum2F.asm#L23) · `Museum2FBrunetteGirlText`

~~~text
I want a PIKACHU!
It's so cute!

I asked my Daddy
to catch me one!
~~~

### Museum2FHikerText

`_Museum2FHikerText` · [text/Museum2F.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum2F.asm#L31) · `Museum2FHikerText`

~~~text
Yeah, a PIKACHU
soon, I promise!
~~~

### Museum2FSpaceShuttleSignText

`_Museum2FSpaceShuttleSignText` · [text/Museum2F.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum2F.asm#L36) · `Museum2FSpaceShuttleSignText`

~~~text
SPACE SHUTTLE
COLUMBIA
~~~

### Museum2FMoonStoneSignText

`_Museum2FMoonStoneSignText` · [text/Museum2F.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum2F.asm#L41) · `Museum2FMoonStoneSignText`

~~~text
Meteorite that
fell on MT.MOON.
(MOON STONE?)
~~~

## Accès et passages

Sources · `data/maps/objects/Museum2F.asm` et `data/maps/headers/Museum2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 7, 7 | [Museum1F](Museum1F.md) | 5 |
