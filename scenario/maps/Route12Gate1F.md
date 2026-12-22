# Route12Gate1F

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 1, 3 | `ROUTE12GATE1F_GUARD` | Stationary, any direction | `TEXT_ROUTE12GATE1F_GUARD` | [`Route12Gate1FGuardText`](Route12Gate1F.md#route12gate1fguardtext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### Route12Gate1FGuardText

`_Route12Gate1FGuardText` · [text/Route12Gate1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12Gate1F.asm#L1) · `Route12Gate1FGuardText`

~~~text
There's a lookout
spot upstairs.
~~~

## Exits and connections

Sources · `data/maps/objects/Route12Gate1F.asm` and `data/maps/headers/Route12Gate1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 0 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 5, 0 | Dynamic return (`LAST_MAP`) | 2 |
| 3 | 4, 7 | Dynamic return (`LAST_MAP`) | 3 |
| 4 | 5, 7 | Dynamic return (`LAST_MAP`) | 3 |
| 5 | 8, 6 | [Route12Gate2F](Route12Gate2F.md) | 1 |
