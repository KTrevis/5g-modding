# CinnabarMart

[Cinnabar Island](../cinnabar-island.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 0, 5 | `CINNABARMART_CLERK` | Stationary, facing east | `TEXT_CINNABARMART_CLERK` | `CinnabarMartClerkText` |
| 6, 2 | `CINNABARMART_SILPH_WORKER_F` | Stationary, any direction | `TEXT_CINNABARMART_SILPH_WORKER_F` | [`CinnabarMartSilphWorkerFText`](CinnabarMart.md#cinnabarmartsilphworkerftext) |
| 3, 4 | `CINNABARMART_SCIENTIST` | Stationary, any direction | `TEXT_CINNABARMART_SCIENTIST` | [`CinnabarMartScientistText`](CinnabarMart.md#cinnabarmartscientisttext) |

### Countlers

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Selection of seller](choices.md) · `data/items/marts.asm`

- `CinnabarMartClerkText` · ULTRA BALL, GREAT BALL, HYPER POTION, MAX REPEL, ESCAPE ROPE, FULL HEAL, REVIVE

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### CinnabarMartSilphWorkerFText

`_CinnabarMartSilphWorkerFText` · [text/CinnabarMart.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarMart.asm#L1) · `CinnabarMartSilphWorkerFText`

~~~text
Don't they have X
ATTACK? It's good
for battles!
~~~

### CinnabarMartScientistText

`_CinnabarMartScientistText` · [text/CinnabarMart.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarMart.asm#L7) · `CinnabarMartScientistText`

~~~text
It never hurts to
have extra items!
~~~

## Exits and connections

Sources · `data/maps/objects/CinnabarMart.asm` and `data/maps/headers/CinnabarMart.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 5 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 5 |
