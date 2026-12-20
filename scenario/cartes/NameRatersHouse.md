# NameRatersHouse

[Lavanville](../lavanville.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 3 | `NAMERATERSHOUSE_NAME_RATER` | Fixe, ouest | `TEXT_NAMERATERSHOUSE_NAME_RATER` | [`NameRatersHouseNameRaterText`](NameRatersHouse.md#nameratershousenameraterwantmetoratetext) |

## Conditions et déroulement

### `scripts/NameRatersHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `NameRatersHouseYesNoScript` | 5–9 | Choix oui/non · Lire `wCurrentMenuItem` |
| [`NameRatersHouseNameRaterText`](NameRatersHouse.md#nameratershousenameraterwantmetoratetext) | 46–75 | Texte [`_NameRatersHouseNameRaterWantMeToRateText`](NameRatersHouse.md#nameratershousenameraterwantmetoratetext) · Vers `NameRatersHouseYesNoScript` · Texte [`_NameRatersHouseNameRaterWhichPokemonText`](NameRatersHouse.md#nameratershousenameraterwhichpokemontext) · Vers `NameRatersHouseCheckMonOTScript` · Texte [`_NameRatersHouseNameRaterATrulyImpeccableNameText`](NameRatersHouse.md#nameratershousenamerateratrulyimpeccablenametext) · Texte [`_NameRatersHouseNameRaterGiveItANiceNameText`](NameRatersHouse.md#nameratershousenameratergiveitanicenametext) |
| [`NameRatersHouseNameRaterText`](NameRatersHouse.md#nameratershousenameraterwantmetoratetext) | 46–75 | Vers `NameRatersHouseYesNoScript` · Texte [`_NameRatersHouseNameRaterWhatShouldWeNameItText`](NameRatersHouse.md#nameratershousenameraterwhatshouldwenameittext) · Texte [`_NameRatersHouseNameRaterPokemonHasBeenRenamedText`](NameRatersHouse.md#nameratershousenameraterpokemonhasbeenrenamedtext) |
| `NameRatersHouseNameRaterText.did_not_rename` | 80–81 | Texte [`_NameRatersHouseNameRaterComeAnyTimeYouLikeText`](NameRatersHouse.md#nameratershousenameratercomeanytimeyouliketext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/NameRatersHouse.asm` et `data/maps/headers/NameRatersHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 6 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 6 |
