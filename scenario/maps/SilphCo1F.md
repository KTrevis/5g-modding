# SilphCo1F

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 2 | `SILPHCO1F_LINK_RECEPTIONIST` · initially hidden (`TOGGLE_SILPH_CO_1F_RECEPTIONIST`) | Stationary, facing south | `TEXT_SILPHCO1F_LINK_RECEPTIONIST` | [`SilphCo1FLinkReceptionistText`](SilphCo1F.md#silphco1flinkreceptionisttext) |

## Conditions and sequence

### `scripts/SilphCo1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SilphCo1F_Script` | 2–9 | Check `EVENT_BEAT_SILPH_CO_GIOVANNI` → inactive at departure: return · Check, then set `EVENT_SILPH_CO_RECEPTIONIST_AT_DESK` → active at the start: return · Show `TOGGLE_SILPH_CO_1F_RECEPTIONIST` |

## English dialogue

### SilphCo1FLinkReceptionistText

`_SilphCo1FLinkReceptionistText` · [text/SilphCo1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo1F.asm#L1) · `SilphCo1FLinkReceptionistText`

~~~text
Welcome!

The PRESIDENT is
in the boardroom
on 11F!
~~~

## Exits and connections

Sources · `data/maps/objects/SilphCo1F.asm` and `data/maps/headers/SilphCo1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 10, 17 | Dynamic return (`LAST_MAP`) | 6 |
| 2 | 11, 17 | Dynamic return (`LAST_MAP`) | 6 |
| 3 | 26, 0 | [SilphCo2F](SilphCo2F.md) | 1 |
| 4 | 20, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 5 | 16, 10 | [SilphCo3F](SilphCo3F.md) | 7 |
