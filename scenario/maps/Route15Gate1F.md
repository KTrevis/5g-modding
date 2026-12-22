# Route15Gate1F

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 1 | `ROUTE15GATE1F_GUARD` | Stationary, any direction | `TEXT_ROUTE15GATE1F_GUARD` | [`Route15Gate1FGuardText`](Route15Gate1F.md#route15gate1fguardtext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### Route15Gate1FGuardText

`_Route15Gate1FGuardText` · [text/Route15Gate1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15Gate1F.asm#L1) · `Route15Gate1FGuardText`

~~~text
Are you working
on a POKéDEX?

PROF.OAK's AIDE
came by here.
~~~

## Exits and connections

Sources · `data/maps/objects/Route15Gate1F.asm` and `data/maps/headers/Route15Gate1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 0, 4 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 0, 5 | Dynamic return (`LAST_MAP`) | 2 |
| 3 | 7, 4 | Dynamic return (`LAST_MAP`) | 3 |
| 4 | 7, 5 | Dynamic return (`LAST_MAP`) | 4 |
| 5 | 6, 8 | [Route15Gate2F](Route15Gate2F.md) | 1 |
