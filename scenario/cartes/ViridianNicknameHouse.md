# ViridianNicknameHouse

[Jadielle](../jadielle.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 3 | `VIRIDIANNICKNAMEHOUSE_BALDING_GUY` | Fixe, sans direction imposée | `TEXT_VIRIDIANNICKNAMEHOUSE_BALDING_GUY` | [`ViridianNicknameHouseBaldingGuyText`](ViridianNicknameHouse.md#viridiannicknamehousebaldingguytext) |
| 1, 4 | `VIRIDIANNICKNAMEHOUSE_LITTLE_GIRL` | Marche, axe nord–sud | `TEXT_VIRIDIANNICKNAMEHOUSE_LITTLE_GIRL` | [`ViridianNicknameHouseLittleGirlText`](ViridianNicknameHouse.md#viridiannicknamehouselittlegirltext) |
| 5, 5 | `VIRIDIANNICKNAMEHOUSE_SPEAROW` | Marche, axe est–ouest | `TEXT_VIRIDIANNICKNAMEHOUSE_SPEAROW` | [`ViridianNicknameHouseSpearowText`](ViridianNicknameHouse.md#viridiannicknamehousespearowtext) |
| 4, 0 | `VIRIDIANNICKNAMEHOUSE_SPEARY_SIGN` | Fixe, sans direction imposée | `TEXT_VIRIDIANNICKNAMEHOUSE_SPEARY_SIGN` | [`ViridianNicknameHouseSpearySignText`](ViridianNicknameHouse.md#viridiannicknamehousespearysigntext) |

## Conditions et déroulement

### `scripts/ViridianNicknameHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`ViridianNicknameHouseSpearowText`](ViridianNicknameHouse.md#viridiannicknamehousespearowtext) | 20–26 | Texte [`_ViridianNicknameHouseSpearowText`](ViridianNicknameHouse.md#viridiannicknamehousespearowtext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/ViridianNicknameHouse.asm` et `data/maps/headers/ViridianNicknameHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 4 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 4 |
