# CopycatsHouse1F

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 2 | `COPYCATSHOUSE1F_MIDDLE_AGED_WOMAN` | Stationary, facing south | `TEXT_COPYCATSHOUSE1F_MIDDLE_AGED_WOMAN` | [`CopycatsHouse1FMiddleAgedWomanText`](CopycatsHouse1F.md#copycatshouse1fmiddleagedwomantext) |
| 5, 4 | `COPYCATSHOUSE1F_MIDDLE_AGED_MAN` | Stationary, facing west | `TEXT_COPYCATSHOUSE1F_MIDDLE_AGED_MAN` | [`CopycatsHouse1FMiddleAgedManText`](CopycatsHouse1F.md#copycatshouse1fmiddleagedmantext) |
| 1, 4 | `COPYCATSHOUSE1F_CHANSEY` | Walks north–south | `TEXT_COPYCATSHOUSE1F_CHANSEY` | [`CopycatsHouse1FChanseyText`](CopycatsHouse1F.md#copycatshouse1fchanseytext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### CopycatsHouse1FMiddleAgedWomanText

`_CopycatsHouse1FMiddleAgedWomanText` · [text/CopycatsHouse1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse1F.asm#L1) · `CopycatsHouse1FMiddleAgedWomanText`

~~~text
My daughter is so
self-centered.
She only has a
few friends.
~~~

### CopycatsHouse1FMiddleAgedManText

`_CopycatsHouse1FMiddleAgedManText` · [text/CopycatsHouse1F.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse1F.asm#L8) · `CopycatsHouse1FMiddleAgedManText`

~~~text
My daughter likes
to mimic people.

Her mimicry has
earned her the
nickname COPYCAT
around here!
~~~

### CopycatsHouse1FChanseyText

`_CopycatsHouse1FChanseyText` · [text/CopycatsHouse1F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse1F.asm#L18) · `CopycatsHouse1FChanseyText`

~~~text
CHANSEY: Chaan!
Sii!
~~~

## Exits and connections

Sources · `data/maps/objects/CopycatsHouse1F.asm` and `data/maps/headers/CopycatsHouse1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 3 | 7, 1 | [CopycatsHouse2F](CopycatsHouse2F.md) | 1 |
