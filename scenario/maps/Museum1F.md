# Museum1F

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 12, 4 | `MUSEUM1F_SCIENTIST1` | Stationary, facing west | `TEXT_MUSEUM1F_SCIENTIST1` | [`Museum1FScientist1Text`](Museum1F.md#museum1fscientist1comeagaintext) |
| 1, 4 | `MUSEUM1F_GAMBLER` | Stationary, any direction | `TEXT_MUSEUM1F_GAMBLER` | [`Museum1FGamblerText`](Museum1F.md#museum1fgamblertext) |
| 15, 2 | `MUSEUM1F_SCIENTIST2` | Stationary, facing south | `TEXT_MUSEUM1F_SCIENTIST2` | [`Museum1FScientist2Text`](Museum1F.md#museum1fscientist2takethistoapokemonlabtext) |
| 17, 4 | `MUSEUM1F_SCIENTIST3` | Stationary, any direction | `TEXT_MUSEUM1F_SCIENTIST3` | [`Museum1FScientist3Text`](Museum1F.md#museum1fscientist3text) |
| 16, 2 | `MUSEUM1F_OLD_AMBER` · initially visible (`TOGGLE_OLD_AMBER`) | Stationary, any direction | `TEXT_MUSEUM1F_OLD_AMBER` | [`Museum1FOldAmberText`](Museum1F.md#museum1foldambertext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 2, 3 | `AerodactylFossil` | `SPRITE_FACING_UP` |
| 2, 6 | `KabutopsFossil` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/Museum1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Museum1FDefaultScript` | 16–24 | Compare `wYCoord` to `4` → different: back · Compare `wXCoord` to `9` → equal: `.continue` · Compare `wXCoord` to `10` → different: back |
| `Museum1FDefaultScript.continue` | 26–30 | Text [`Museum1FScientist1Text`](Museum1F.md#museum1fscientist1comeagaintext) |
| [`Museum1FScientist1Text`](Museum1F.md#museum1fscientist1comeagaintext) | 44–51 | Compare `wYCoord` to `4` → different: `.not_right_of_scientist` · Compare `wXCoord` to `13` → equal: `.behind_counter` · To `.check_ticket` |
| `Museum1FScientist1Text.not_right_of_scientist` | 53–57 | Compare to `3` → different: `.not_behind_counter` · Compare `wXCoord` to `12` → equal: `.behind_counter` |
| `Museum1FScientist1Text.not_behind_counter` | 59–63 | Check `EVENT_BOUGHT_MUSEUM_TICKET` → initially set: `.already_bought_ticket` · Text [`_Museum1FScientist1GoToOtherSideText`](Museum1F.md#museum1fscientist1gotoothersidetext) |
| `Museum1FScientist1Text.check_ticket` | 65–66 | Check `EVENT_BOUGHT_MUSEUM_TICKET` → initially clear: `.no_ticket` |
| `Museum1FScientist1Text.already_bought_ticket` | 68–70 | Text [`_Museum1FScientist1TakePlentyOfTimeText`](Museum1F.md#museum1fscientist1takeplentyoftimetext) |
| `Museum1FScientist1Text.no_ticket` | 72–92 | Text [`_Museum1FScientist1WouldYouLikeToComeInText`](Museum1F.md#museum1fscientist1wouldyouliketocomeintext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.deny_entry` · Check balance · Text [`_Museum1FScientist1DontHaveEnoughMoneyText`](Museum1F.md#museum1fscientist1donthaveenoughmoneytext) |
| `Museum1FScientist1Text.no_ticket` | 72–92 | To `.deny_entry` |
| `Museum1FScientist1Text.buy_ticket` | 94–112 | Text [`_Museum1FScientist1ThankYouText`](Museum1F.md#museum1fscientist1thankyoutext) · Set `EVENT_BOUGHT_MUSEUM_TICKET` · To `.allow_entry` |
| `Museum1FScientist1Text.deny_entry` | 114–122 | Text [`_Museum1FScientist1ComeAgainText`](Museum1F.md#museum1fscientist1comeagaintext) · Directorate `PAD_DOWN` · Impaired procedure |
| `Museum1FScientist1Text.allow_entry` | 124–126 | Next → `Museum1FNoopScript` |
| `Museum1FScientist1Text.behind_counter` | 129–137 | Text [`_Museum1FScientist1DoYouKnowWhatAmberIsText`](Museum1F.md#museum1fscientist1doyouknowwhatamberistext) · Choice yes/no · Compare `wCurrentMenuItem` to `$0` → different: `.explain_amber` · Text [`_Museum1FScientist1TheresALabSomewhereText`](Museum1F.md#museum1fscientist1theresalabsomewheretext) |
| `Museum1FScientist1Text.explain_amber` | 139–140 | Text [`_Museum1FScientist1AmberIsFossilizedTreeSapText`](Museum1F.md#museum1fscientist1amberisfossilizedtreesaptext) |
| [`Museum1FGamblerText`](Museum1F.md#museum1fgamblertext) | 181–184 | Text [`_Museum1FGamblerText`](Museum1F.md#museum1fgamblertext) |
| [`Museum1FScientist2Text`](Museum1F.md#museum1fscientist2takethistoapokemonlabtext) | 191–204 | Check `EVENT_GOT_OLD_AMBER` → initially set: `.got_item` · Text [`_Museum1FScientist2TakeThisToAPokemonLabText`](Museum1F.md#museum1fscientist2takethistoapokemonlabtext) · Offer `OLD_AMBER` × 1 → failure: `.bag_full` · Set `EVENT_GOT_OLD_AMBER` · Hide `TOGGLE_OLD_AMBER` · Text [`_Museum1FScientist2ReceivedOldAmberText`](Museum1F.md#museum1fscientist2receivedoldambertext) |
| `Museum1FScientist2Text.bag_full` | 206–207 | Text [`_Museum1FScientist2YouDontHaveSpaceText`](Museum1F.md#museum1fscientist2youdonthavespacetext) |
| `Museum1FScientist2Text.got_item` | 209 | Text [`_Museum1FScientist2GetTheOldAmberCheckText`](Museum1F.md#museum1fscientist2gettheoldamberchecktext) |
| [`Museum1FScientist3Text`](Museum1F.md#museum1fscientist3text) | 232–235 | Text [`_Museum1FScientist3Text`](Museum1F.md#museum1fscientist3text) |
| [`Museum1FOldAmberText`](Museum1F.md#museum1foldambertext) | 242–245 | Text [`_Museum1FOldAmberText`](Museum1F.md#museum1foldambertext) |

## English dialogue

### Museum1FScientist1ComeAgainText

`_Museum1FScientist1ComeAgainText` · [text/Museum1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L1) · `Museum1FScientist1Text.ComeAgainText`

~~~text
Come again!
~~~

### Museum1FScientist1WouldYouLikeToComeInText

`_Museum1FScientist1WouldYouLikeToComeInText` · [text/Museum1F.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L5) · `Museum1FScientist1Text.WouldYouLikeToComeInText`

~~~text
It's ¥50 for a
child's ticket.

Would you like to
come in?
~~~

### Museum1FScientist1ThankYouText

`_Museum1FScientist1ThankYouText` · [text/Museum1F.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L13) · `Museum1FScientist1Text.ThankYouText`

~~~text
Right, ¥50!
Thank you!
~~~

### Museum1FScientist1DontHaveEnoughMoneyText

`_Museum1FScientist1DontHaveEnoughMoneyText` · [text/Museum1F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L18) · `Museum1FScientist1Text.DontHaveEnoughMoneyText`

~~~text
You don't have
enough money.
~~~

### Museum1FScientist1DoYouKnowWhatAmberIsText

`_Museum1FScientist1DoYouKnowWhatAmberIsText` · [text/Museum1F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L23) · `Museum1FScientist1Text.DoYouKnowWhatAmberIsText`

~~~text
You can't sneak
in the back way!

Oh, whatever!
Do you know what
AMBER is?
~~~

### Museum1FScientist1TheresALabSomewhereText

`_Museum1FScientist1TheresALabSomewhereText` · [text/Museum1F.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L32) · `Museum1FScientist1Text.TheresALabSomewhereText`

~~~text
There's a lab
somewhere trying
to resurrect
ancient POKéMON
from AMBER.
~~~

### Museum1FScientist1AmberIsFossilizedTreeSapText

`_Museum1FScientist1AmberIsFossilizedTreeSapText` · [text/Museum1F.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L40) · `Museum1FScientist1Text.AmberIsFossilizedTreeSapText`

~~~text
AMBER is fossil-
ized tree sap.
~~~

### Museum1FScientist1GoToOtherSideText

`_Museum1FScientist1GoToOtherSideText` · [text/Museum1F.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L45) · `Museum1FScientist1Text.GoToOtherSideText`

~~~text
Please go to the
other side!
~~~

### Museum1FScientist1TakePlentyOfTimeText

`_Museum1FScientist1TakePlentyOfTimeText` · [text/Museum1F.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L50) · `Museum1FScientist1Text.TakePlentyOfTimeText`

~~~text
Take plenty of
time to look!
~~~

### Museum1FGamblerText

`_Museum1FGamblerText` · [text/Museum1F.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L55) · `Museum1FGamblerText.Text`

~~~text
That is one
magnificent
fossil!
~~~

### Museum1FScientist2TakeThisToAPokemonLabText

`_Museum1FScientist2TakeThisToAPokemonLabText` · [text/Museum1F.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L61) · `Museum1FScientist2Text.TakeThisToAPokemonLabText`

~~~text
Ssh! I think that
this chunk of
AMBER contains
POKéMON DNA!

It would be great
if POKéMON could
be resurrected
from it!

But, my colleagues
just ignore me!

So I have a favor
to ask!

Take this to a
POKéMON LAB and
get it examined!
~~~

### Museum1FScientist2ReceivedOldAmberText

`_Museum1FScientist2ReceivedOldAmberText` · [text/Museum1F.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L83) · `Museum1FScientist2Text.ReceivedOldAmberText`

~~~text
<PLAYER> received
OLD AMBER!
~~~

### Museum1FScientist2GetTheOldAmberCheckText

`_Museum1FScientist2GetTheOldAmberCheckText` · [text/Museum1F.asm:88](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L88) · `Museum1FScientist2Text.GetTheOldAmberCheckText`

~~~text
Ssh! Get the OLD
AMBER checked!
~~~

### Museum1FScientist2YouDontHaveSpaceText

`_Museum1FScientist2YouDontHaveSpaceText` · [text/Museum1F.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L93) · `Museum1FScientist2Text.YouDontHaveSpaceText`

~~~text
You don't have
space for this!
~~~

### Museum1FScientist3Text

`_Museum1FScientist3Text` · [text/Museum1F.asm:98](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L98) · `Museum1FScientist3Text.Text`

~~~text
We are proud of 2
fossils of very
rare, prehistoric
POKéMON!
~~~

### Museum1FOldAmberText

`_Museum1FOldAmberText` · [text/Museum1F.asm:105](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Museum1F.asm#L105) · `Museum1FOldAmberText.Text`

~~~text
The AMBER is
clear and gold!
~~~

## Exits and connections

Sources · `data/maps/objects/Museum1F.asm` and `data/maps/headers/Museum1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 10, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 11, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 3 | 16, 7 | Dynamic return (`LAST_MAP`) | 2 |
| 4 | 17, 7 | Dynamic return (`LAST_MAP`) | 2 |
| 5 | 7, 7 | [Museum2F](Museum2F.md) | 1 |
