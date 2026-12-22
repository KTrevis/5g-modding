# ViridianNicknameHouse

[Viridian City](../viridian.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 3 | `VIRIDIANNICKNAMEHOUSE_BALDING_GUY` | Stationary, any direction | `TEXT_VIRIDIANNICKNAMEHOUSE_BALDING_GUY` | [`ViridianNicknameHouseBaldingGuyText`](ViridianNicknameHouse.md#viridiannicknamehousebaldingguytext) |
| 1, 4 | `VIRIDIANNICKNAMEHOUSE_LITTLE_GIRL` | Walks north–south | `TEXT_VIRIDIANNICKNAMEHOUSE_LITTLE_GIRL` | [`ViridianNicknameHouseLittleGirlText`](ViridianNicknameHouse.md#viridiannicknamehouselittlegirltext) |
| 5, 5 | `VIRIDIANNICKNAMEHOUSE_SPEAROW` | Walks east–west | `TEXT_VIRIDIANNICKNAMEHOUSE_SPEAROW` | [`ViridianNicknameHouseSpearowText`](ViridianNicknameHouse.md#viridiannicknamehousespearowtext) |
| 4, 0 | `VIRIDIANNICKNAMEHOUSE_SPEARY_SIGN` | Stationary, any direction | `TEXT_VIRIDIANNICKNAMEHOUSE_SPEARY_SIGN` | [`ViridianNicknameHouseSpearySignText`](ViridianNicknameHouse.md#viridiannicknamehousespearysigntext) |

## Conditions and sequence

### `scripts/ViridianNicknameHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`ViridianNicknameHouseSpearowText`](ViridianNicknameHouse.md#viridiannicknamehousespearowtext) | 20–26 | Text [`_ViridianNicknameHouseSpearowText`](ViridianNicknameHouse.md#viridiannicknamehousespearowtext) |

## English dialogue

### ViridianNicknameHouseBaldingGuyText

`_ViridianNicknameHouseBaldingGuyText` · [text/ViridianNicknameHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianNicknameHouse.asm#L1) · `ViridianNicknameHouseBaldingGuyText`

~~~text
Coming up with
nicknames is fun,
but hard.

Simple names are
the easiest to
remember.
~~~

### ViridianNicknameHouseLittleGirlText

`_ViridianNicknameHouseLittleGirlText` · [text/ViridianNicknameHouse.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianNicknameHouse.asm#L11) · `ViridianNicknameHouseLittleGirlText`

~~~text
My Daddy loves
POKéMON too.
~~~

### ViridianNicknameHouseSpearowText

`_ViridianNicknameHouseSpearowText` · [text/ViridianNicknameHouse.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianNicknameHouse.asm#L16) · `ViridianNicknameHouseSpearowText.Text`

~~~text
SPEARY: Tetweet!
~~~

### ViridianNicknameHouseSpearySignText

`_ViridianNicknameHouseSpearySignText` · [text/ViridianNicknameHouse.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianNicknameHouse.asm#L20) · `ViridianNicknameHouseSpearySignText`

~~~text
SPEAROW
Name: SPEARY
~~~

## Exits and connections

Sources · `data/maps/objects/ViridianNicknameHouse.asm` and `data/maps/headers/ViridianNicknameHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 4 |
