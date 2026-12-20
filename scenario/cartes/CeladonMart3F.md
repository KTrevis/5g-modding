# CeladonMart3F

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 4 | Décor | — | `TEXT_CELADONMART3F_SNES1` | [`CeladonMart3FSNESText`](CeladonMart3F.md#celadonmart3fsnestext) |
| 3, 4 | Décor | — | `TEXT_CELADONMART3F_RPG` | [`CeladonMart3FRPGText`](CeladonMart3F.md#celadonmart3frpgtext) |
| 5, 4 | Décor | — | `TEXT_CELADONMART3F_SNES2` | [`CeladonMart3FSNESText`](CeladonMart3F.md#celadonmart3fsnestext) |
| 6, 4 | Décor | — | `TEXT_CELADONMART3F_SPORTS_GAME` | [`CeladonMart3FSportsGameText`](CeladonMart3F.md#celadonmart3fsportsgametext) |
| 2, 6 | Décor | — | `TEXT_CELADONMART3F_SNES3` | [`CeladonMart3FSNESText`](CeladonMart3F.md#celadonmart3fsnestext) |
| 3, 6 | Décor | — | `TEXT_CELADONMART3F_PUZZLE_GAME` | [`CeladonMart3FPuzzleGameText`](CeladonMart3F.md#celadonmart3fpuzzlegametext) |
| 5, 6 | Décor | — | `TEXT_CELADONMART3F_SNES4` | [`CeladonMart3FSNESText`](CeladonMart3F.md#celadonmart3fsnestext) |
| 6, 6 | Décor | — | `TEXT_CELADONMART3F_FIGHTING_GAME` | [`CeladonMart3FFightingGameText`](CeladonMart3F.md#celadonmart3ffightinggametext) |
| 14, 1 | Décor | — | `TEXT_CELADONMART3F_CURRENT_FLOOR_SIGN` | [`CeladonMart3FCurrentFloorSignText`](CeladonMart3F.md#celadonmart3fcurrentfloorsigntext) |
| 4, 1 | Décor | — | `TEXT_CELADONMART3F_POKEMON_POSTER1` | [`CeladonMart3FPokemonPosterText`](CeladonMart3F.md#celadonmart3fpokemonpostertext) |
| 6, 1 | Décor | — | `TEXT_CELADONMART3F_POKEMON_POSTER2` | [`CeladonMart3FPokemonPosterText`](CeladonMart3F.md#celadonmart3fpokemonpostertext) |
| 10, 1 | Décor | — | `TEXT_CELADONMART3F_POKEMON_POSTER3` | [`CeladonMart3FPokemonPosterText`](CeladonMart3F.md#celadonmart3fpokemonpostertext) |
| 16, 5 | `CELADONMART3F_CLERK` | Fixe, sans direction imposée | `TEXT_CELADONMART3F_CLERK` | [`CeladonMart3FClerkText`](CeladonMart3F.md#celadonmart3fclerktm18prereceivetext) |
| 11, 6 | `CELADONMART3F_GAMEBOY_KID1` | Fixe, est | `TEXT_CELADONMART3F_GAMEBOY_KID1` | [`CeladonMart3FGameBoyKid1Text`](CeladonMart3F.md#celadonmart3fgameboykid1text) |
| 7, 2 | `CELADONMART3F_GAMEBOY_KID2` | Fixe, sud | `TEXT_CELADONMART3F_GAMEBOY_KID2` | [`CeladonMart3FGameBoyKid2Text`](CeladonMart3F.md#celadonmart3fgameboykid2text) |
| 8, 2 | `CELADONMART3F_GAMEBOY_KID3` | Fixe, sud | `TEXT_CELADONMART3F_GAMEBOY_KID3` | [`CeladonMart3FGameBoyKid3Text`](CeladonMart3F.md#celadonmart3fgameboykid3text) |
| 2, 5 | `CELADONMART3F_LITTLE_BOY` | Fixe, nord | `TEXT_CELADONMART3F_LITTLE_BOY` | [`CeladonMart3FLittleBoyText`](CeladonMart3F.md#celadonmart3flittleboytext) |

## Conditions et déroulement

### `scripts/CeladonMart3F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`CeladonMart3FClerkText`](CeladonMart3F.md#celadonmart3fclerktm18prereceivetext) | 25–35 | Tester `EVENT_GOT_TM18` → actif au départ : `.got_item` · Texte [`_CeladonMart3FClerkTM18PreReceiveText`](CeladonMart3F.md#celadonmart3fclerktm18prereceivetext) · Proposer `TM_COUNTER` × 1 → échec : `.bag_full` · Activer `EVENT_GOT_TM18` · Texte [`_CeladonMart3FClerkReceivedTM18Text`](CeladonMart3F.md#celadonmart3fclerkreceivedtm18text) |
| `CeladonMart3FClerkText.bag_full` | 37–38 | Texte [`_CeladonMart3FClerkTM18NoRoomText`](CeladonMart3F.md#celadonmart3fclerktm18noroomtext) |
| `CeladonMart3FClerkText.got_item` | 40 | Texte [`_CeladonMart3FClerkTM18ExplanationText`](CeladonMart3F.md#celadonmart3fclerktm18explanationtext) |

## Dialogues anglais

### CeladonMart3FClerkTM18PreReceiveText

`_CeladonMart3FClerkTM18PreReceiveText` · [text/CeladonMart3F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L1) · `CeladonMart3FClerkText.TM18PreReceiveText`

~~~text
Oh, hi! I finally
finished POKéMON!

Not done yet?
This might be
useful!
~~~

### CeladonMart3FClerkReceivedTM18Text

`_CeladonMart3FClerkReceivedTM18Text` · [text/CeladonMart3F.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L10) · `CeladonMart3FClerkText.ReceivedTM18Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### CeladonMart3FClerkTM18ExplanationText

`_CeladonMart3FClerkTM18ExplanationText` · [text/CeladonMart3F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L17) · `CeladonMart3FClerkText.TM18ExplanationText`

~~~text
TM18 is COUNTER!
Not like the one
I'm leaning on,
mind you!
~~~

### CeladonMart3FClerkTM18NoRoomText

`_CeladonMart3FClerkTM18NoRoomText` · [text/CeladonMart3F.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L24) · `CeladonMart3FClerkText.TM18NoRoomText`

~~~text
Your pack is full
of items!
~~~

### CeladonMart3FGameBoyKid1Text

`_CeladonMart3FGameBoyKid1Text` · [text/CeladonMart3F.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L29) · `CeladonMart3FGameBoyKid1Text`

~~~text
Captured POKéMON
are registered
with an ID No.
and OT, the name
of the Original
Trainer that
caught it!
~~~

### CeladonMart3FGameBoyKid2Text

`_CeladonMart3FGameBoyKid2Text` · [text/CeladonMart3F.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L39) · `CeladonMart3FGameBoyKid2Text`

~~~text
All right!

My buddy's going
to trade me his
KANGASKHAN for my
GRAVELER!
~~~

### CeladonMart3FGameBoyKid3Text

`_CeladonMart3FGameBoyKid3Text` · [text/CeladonMart3F.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L48) · `CeladonMart3FGameBoyKid3Text`

~~~text
Come on GRAVELER!

I love GRAVELER!
I collect them!

Huh?

GRAVELER turned
into a different
POKéMON!
~~~

### CeladonMart3FLittleBoyText

`_CeladonMart3FLittleBoyText` · [text/CeladonMart3F.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L61) · `CeladonMart3FLittleBoyText`

~~~text
You can identify
POKéMON you got
in trades by
their ID Numbers!
~~~

### CeladonMart3FSNESText

`_CeladonMart3FSNESText` · [text/CeladonMart3F.asm:68](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L68) · `CeladonMart3FSNESText`

~~~text
It's an SNES!
~~~

### CeladonMart3FRPGText

`_CeladonMart3FRPGText` · [text/CeladonMart3F.asm:72](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L72) · `CeladonMart3FRPGText`

~~~text
An RPG! There's
no time for that!
~~~

### CeladonMart3FSportsGameText

`_CeladonMart3FSportsGameText` · [text/CeladonMart3F.asm:77](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L77) · `CeladonMart3FSportsGameText`

~~~text
A sports game!
Dad'll like that!
~~~

### CeladonMart3FPuzzleGameText

`_CeladonMart3FPuzzleGameText` · [text/CeladonMart3F.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L82) · `CeladonMart3FPuzzleGameText`

~~~text
A puzzle game!
Looks addictive!
~~~

### CeladonMart3FFightingGameText

`_CeladonMart3FFightingGameText` · [text/CeladonMart3F.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L87) · `CeladonMart3FFightingGameText`

~~~text
A fighting game!
Looks tough!
~~~

### CeladonMart3FCurrentFloorSignText

`_CeladonMart3FCurrentFloorSignText` · [text/CeladonMart3F.asm:92](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L92) · `CeladonMart3FCurrentFloorSignText`

~~~text
3F: TV GAME SHOP
~~~

### CeladonMart3FPokemonPosterText

`_CeladonMart3FPokemonPosterText` · [text/CeladonMart3F.asm:96](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart3F.asm#L96) · `CeladonMart3FPokemonPosterText`

~~~text
Red and Blue!
Both are POKéMON!
~~~

## Accès et passages

Sources · `data/maps/objects/CeladonMart3F.asm` et `data/maps/headers/CeladonMart3F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 12, 1 | [CeladonMart4F](CeladonMart4F.md) | 1 |
| 2 | 16, 1 | [CeladonMart2F](CeladonMart2F.md) | 2 |
| 3 | 1, 1 | [CeladonMartElevator](CeladonMartElevator.md) | 1 |
