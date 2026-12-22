# Route11Gate1F

[Route 11, Diglett's Cave and the Rock Tunnel](../rock-tunnel.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 1 | `ROUTE11GATE1F_GUARD` | Stationary, any direction | `TEXT_ROUTE11GATE1F_GUARD` | [`Route11Gate1FGuardText`](Route11Gate1F.md#route11gate1fguardtext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### Route11Gate1FGuardText

`_Route11Gate1FGuardText` · [text/Route11Gate1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11Gate1F.asm#L1) · `Route11Gate1FGuardText`

~~~text
When you catch
lots of POKéMON,
isn't it hard to
think up names?

In LAVENDER TOWN,
there's a man who
rates POKéMON
nicknames.

He'll help you
rename them too!
~~~

## Exits and connections

Sources · `data/maps/objects/Route11Gate1F.asm` and `data/maps/headers/Route11Gate1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 0, 4 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 0, 5 | Dynamic return (`LAST_MAP`) | 2 |
| 3 | 7, 4 | Dynamic return (`LAST_MAP`) | 3 |
| 4 | 7, 5 | Dynamic return (`LAST_MAP`) | 4 |
| 5 | 6, 8 | [Route11Gate2F](Route11Gate2F.md) | 1 |
