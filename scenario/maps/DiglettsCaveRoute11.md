# DiglettsCaveRoute11

[Route 11, Diglett's Cave and the Rock Tunnel](../rock-tunnel.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 3 | `DIGLETTSCAVEROUTE11_GAMBLER` | Stationary, any direction | `TEXT_DIGLETTSCAVEROUTE11_GAMBLER` | [`DiglettsCaveRoute11GamblerText`](DiglettsCaveRoute11.md#diglettscaveroute11gamblertext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### DiglettsCaveRoute11GamblerText

`_DiglettsCaveRoute11GamblerText` · [text/DiglettsCaveRoute11.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/DiglettsCaveRoute11.asm#L1) · `DiglettsCaveRoute11GamblerText`

~~~text
What a surprise!
DIGLETTs dug this
long tunnel!

It goes right to
VIRIDIAN CITY!
~~~

## Exits and connections

Sources · `data/maps/objects/DiglettsCaveRoute11.asm` and `data/maps/headers/DiglettsCaveRoute11.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 5 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 5 |
| 3 | 4, 4 | [DiglettsCave](DiglettsCave.md) | 2 |
