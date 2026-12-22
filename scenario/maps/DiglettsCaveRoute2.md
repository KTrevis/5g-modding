# DiglettsCaveRoute2

[Route 11, Diglett's Cave and the Rock Tunnel](../rock-tunnel.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 3 | `DIGLETTSCAVEROUTE2_FISHING_GURU` | Stationary, any direction | `TEXT_DIGLETTSCAVEROUTE2_FISHING_GURU` | [`DiglettsCaveRoute2FishingGuruText`](DiglettsCaveRoute2.md#diglettscaveroute2fishinggurutext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### DiglettsCaveRoute2FishingGuruText

`_DiglettsCaveRoute2FishingGuruText` · [text/DiglettsCaveRoute2.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/DiglettsCaveRoute2.asm#L1) · `DiglettsCaveRoute2FishingGuruText`

~~~text
I went to ROCK
TUNNEL, but it's
dark and scary.

If a POKéMON's
FLASH could light
it up...
~~~

## Exits and connections

Sources · `data/maps/objects/DiglettsCaveRoute2.asm` and `data/maps/headers/DiglettsCaveRoute2.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 3 | 4, 4 | [DiglettsCave](DiglettsCave.md) | 1 |
