# CeladonMansion1F

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 9 | Scenery | — | `TEXT_CELADONMANSION1F_MANAGERS_SUITE_SIGN` | [`CeladonMansion1FManagersSuiteSignText`](CeladonMansion1F.md#celadonmansion1fmanagerssuitesigntext) |
| 0, 5 | `CELADONMANSION1F_MEOWTH` | Stationary, facing east | `TEXT_CELADONMANSION1F_MEOWTH` | [`CeladonMansion1FMeowthText`](CeladonMansion1F.md#celadonmansion1fmeowthtext) |
| 1, 5 | `CELADONMANSION1F_GRANNY` | Stationary, facing south | `TEXT_CELADONMANSION1F_GRANNY` | [`CeladonMansion1FGrannyText`](CeladonMansion1F.md#celadonmansion1fgrannytext) |
| 1, 8 | `CELADONMANSION1F_CLEFAIRY` | Walks east–west | `TEXT_CELADONMANSION1F_CLEFAIRY` | [`CeladonMansion1FClefairyText`](CeladonMansion1F.md#celadonmansion1fclefairytext) |
| 4, 4 | `CELADONMANSION1F_NIDORANF` | Walks north–south | `TEXT_CELADONMANSION1F_NIDORANF` | [`CeladonMansion1FNidoranFText`](CeladonMansion1F.md#celadonmansion1fnidoranftext) |

## Conditions and sequence

### `scripts/CeladonMansion1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`CeladonMansion1FMeowthText`](CeladonMansion1F.md#celadonmansion1fmeowthtext) | 17–20 | To `CeladonMansion1_PlayCryScript` |
| [`CeladonMansion1FClefairyText`](CeladonMansion1F.md#celadonmansion1fclefairytext) | 27–30 | To `CeladonMansion1_PlayCryScript` |
| [`CeladonMansion1FNidoranFText`](CeladonMansion1F.md#celadonmansion1fnidoranftext) | 33–36 | To `CeladonMansion1_PlayCryScript` |

## English dialogue

### CeladonMansion1FMeowthText

`_CeladonMansion1FMeowthText` · [text/CeladonMansion1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion1F.asm#L1) · `CeladonMansion1FMeowthText`

~~~text
MEOWTH: Meow!
~~~

### CeladonMansion1FGrannyText

`_CeladonMansion1FGrannyText` · [text/CeladonMansion1F.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion1F.asm#L5) · `CeladonMansion1FGrannyText`

~~~text
My dear POKéMON
keep me company.

MEOWTH even brings
money home!
~~~

### CeladonMansion1FClefairyText

`_CeladonMansion1FClefairyText` · [text/CeladonMansion1F.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion1F.asm#L13) · `CeladonMansion1FClefairyText`

~~~text
CLEFAIRY: Pi
pippippi!
~~~

### CeladonMansion1FNidoranFText

`_CeladonMansion1FNidoranFText` · [text/CeladonMansion1F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion1F.asm#L18) · `CeladonMansion1FNidoranFText`

~~~text
NIDORAN: Kya
kyaoo!
~~~

### CeladonMansion1FManagersSuiteSignText

`_CeladonMansion1FManagersSuiteSignText` · [text/CeladonMansion1F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion1F.asm#L23) · `CeladonMansion1FManagersSuiteSignText`

~~~text
CELADON MANSION
Manager's Suite
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonMansion1F.asm` and `data/maps/headers/CeladonMansion1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 11 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 5, 11 | Dynamic return (`LAST_MAP`) | 3 |
| 3 | 4, 0 | Dynamic return (`LAST_MAP`) | 5 |
| 4 | 7, 1 | [CeladonMansion2F](CeladonMansion2F.md) | 2 |
| 5 | 2, 1 | [CeladonMansion2F](CeladonMansion2F.md) | 3 |
