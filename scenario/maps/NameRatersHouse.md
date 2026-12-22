# NameRatersHouse

[Lavender Town](../lavender.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 3 | `NAMERATERSHOUSE_NAME_RATER` | Stationary, facing west | `TEXT_NAMERATERSHOUSE_NAME_RATER` | [`NameRatersHouseNameRaterText`](NameRatersHouse.md#nameratershousenameraterwantmetoratetext) |

## Conditions and sequence

### `scripts/NameRatersHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `NameRatersHouseYesNoScript` | 5–9 | Choice yes/no · Read `wCurrentMenuItem` |
| [`NameRatersHouseNameRaterText`](NameRatersHouse.md#nameratershousenameraterwantmetoratetext) | 46–75 | Text [`_NameRatersHouseNameRaterWantMeToRateText`](NameRatersHouse.md#nameratershousenameraterwantmetoratetext) · To `NameRatersHouseYesNoScript` · Text [`_NameRatersHouseNameRaterWhichPokemonText`](NameRatersHouse.md#nameratershousenameraterwhichpokemontext) · To `NameRatersHouseCheckMonOTScript` · Text [`_NameRatersHouseNameRaterATrulyImpeccableNameText`](NameRatersHouse.md#nameratershousenamerateratrulyimpeccablenametext) · Text [`_NameRatersHouseNameRaterGiveItANiceNameText`](NameRatersHouse.md#nameratershousenameratergiveitanicenametext) |
| [`NameRatersHouseNameRaterText`](NameRatersHouse.md#nameratershousenameraterwantmetoratetext) | 46–75 | To `NameRatersHouseYesNoScript` · Text [`_NameRatersHouseNameRaterWhatShouldWeNameItText`](NameRatersHouse.md#nameratershousenameraterwhatshouldwenameittext) · Text [`_NameRatersHouseNameRaterPokemonHasBeenRenamedText`](NameRatersHouse.md#nameratershousenameraterpokemonhasbeenrenamedtext) |
| `NameRatersHouseNameRaterText.did_not_rename` | 80–81 | Text [`_NameRatersHouseNameRaterComeAnyTimeYouLikeText`](NameRatersHouse.md#nameratershousenameratercomeanytimeyouliketext) |

## English dialogue

### NameRatersHouseNameRaterWantMeToRateText

`_NameRatersHouseNameRaterWantMeToRateText` · [text/NameRatersHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/NameRatersHouse.asm#L1) · `NameRatersHouseNameRaterText.WantMeToRateText`

~~~text
Hello, hello!
I am the official
NAME RATER!

Want me to rate
the nicknames of
your POKéMON?
~~~

### NameRatersHouseNameRaterWhichPokemonText

`_NameRatersHouseNameRaterWhichPokemonText` · [text/NameRatersHouse.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/NameRatersHouse.asm#L11) · `NameRatersHouseNameRaterText.WhichPokemonText`

~~~text
Which POKéMON
should I look at?
~~~

### NameRatersHouseNameRaterGiveItANiceNameText

`_NameRatersHouseNameRaterGiveItANiceNameText` · [text/NameRatersHouse.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/NameRatersHouse.asm#L16) · `NameRatersHouseNameRaterText.GiveItANiceNameText`

~~~text
<wNameBuffer>, is it?
That is a decent
nickname!

But, would you
like me to give
it a nicer name?

How about it?
~~~

### NameRatersHouseNameRaterWhatShouldWeNameItText

`_NameRatersHouseNameRaterWhatShouldWeNameItText` · [text/NameRatersHouse.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/NameRatersHouse.asm#L29) · `NameRatersHouseNameRaterText.WhatShouldWeNameItText`

~~~text
Fine! What should
we name it?
~~~

### NameRatersHouseNameRaterPokemonHasBeenRenamedText

`_NameRatersHouseNameRaterPokemonHasBeenRenamedText` · [text/NameRatersHouse.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/NameRatersHouse.asm#L34) · `NameRatersHouseNameRaterText.PokemonHasBeenRenamedText`

~~~text
OK! This POKéMON
has been renamed
<wBuffer>!

That's a better
name than before!
~~~

### NameRatersHouseNameRaterComeAnyTimeYouLikeText

`_NameRatersHouseNameRaterComeAnyTimeYouLikeText` · [text/NameRatersHouse.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/NameRatersHouse.asm#L45) · `NameRatersHouseNameRaterText.ComeAnyTimeYouLikeText`

~~~text
Fine! Come any
time you like!
~~~

### NameRatersHouseNameRaterATrulyImpeccableNameText

`_NameRatersHouseNameRaterATrulyImpeccableNameText` · [text/NameRatersHouse.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/NameRatersHouse.asm#L50) · `NameRatersHouseNameRaterText.ATrulyImpeccableNameText`

~~~text
<wNameBuffer>, is it?
That is a truly
impeccable name!

Take good care of
<wNameBuffer>!
~~~

## Exits and connections

Sources · `data/maps/objects/NameRatersHouse.asm` and `data/maps/headers/NameRatersHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 6 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 6 |
