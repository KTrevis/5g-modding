# Museum2F

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 11, 2 | Scenery | — | `TEXT_MUSEUM2F_SPACE_SHUTTLE_SIGN` | [`Museum2FSpaceShuttleSignText`](Museum2F.md#museum2fspaceshuttlesigntext) |
| 2, 5 | Scenery | — | `TEXT_MUSEUM2F_MOON_STONE_SIGN` | [`Museum2FMoonStoneSignText`](Museum2F.md#museum2fmoonstonesigntext) |
| 1, 7 | `MUSEUM2F_YOUNGSTER` | Walks east–west | `TEXT_MUSEUM2F_YOUNGSTER` | [`Museum2FYoungsterText`](Museum2F.md#museum2fyoungstertext) |
| 0, 5 | `MUSEUM2F_GRAMPS` | Stationary, facing south | `TEXT_MUSEUM2F_GRAMPS` | [`Museum2FGrampsText`](Museum2F.md#museum2fgrampstext) |
| 7, 5 | `MUSEUM2F_SCIENTIST` | Stationary, facing south | `TEXT_MUSEUM2F_SCIENTIST` | [`Museum2FScientistText`](Museum2F.md#museum2fscientisttext) |
| 11, 5 | `MUSEUM2F_BRUNETTE_GIRL` | Stationary, any direction | `TEXT_MUSEUM2F_BRUNETTE_GIRL` | [`Museum2FBrunetteGirlText`](Museum2F.md#museum2fbrunettegirltext) |
| 12, 5 | `MUSEUM2F_HIKER` | Stationary, facing south | `TEXT_MUSEUM2F_HIKER` | [`Museum2FHikerText`](Museum2F.md#museum2fhikertext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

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

## Exits and connections

Sources · `data/maps/objects/Museum2F.asm` and `data/maps/headers/Museum2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 7, 7 | [Museum1F](Museum1F.md) | 5 |
