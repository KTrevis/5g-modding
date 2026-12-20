# Museum1F

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 12, 4 | `MUSEUM1F_SCIENTIST1` | Fixe, ouest | `TEXT_MUSEUM1F_SCIENTIST1` | [`Museum1FScientist1Text`](Museum1F.md#museum1fscientist1comeagaintext) |
| 1, 4 | `MUSEUM1F_GAMBLER` | Fixe, sans direction imposée | `TEXT_MUSEUM1F_GAMBLER` | [`Museum1FGamblerText`](Museum1F.md#museum1fgamblertext) |
| 15, 2 | `MUSEUM1F_SCIENTIST2` | Fixe, sud | `TEXT_MUSEUM1F_SCIENTIST2` | [`Museum1FScientist2Text`](Museum1F.md#museum1fscientist2takethistoapokemonlabtext) |
| 17, 4 | `MUSEUM1F_SCIENTIST3` | Fixe, sans direction imposée | `TEXT_MUSEUM1F_SCIENTIST3` | [`Museum1FScientist3Text`](Museum1F.md#museum1fscientist3text) |
| 16, 2 | `MUSEUM1F_OLD_AMBER` · visible au départ (`TOGGLE_OLD_AMBER`) | Fixe, sans direction imposée | `TEXT_MUSEUM1F_OLD_AMBER` | [`Museum1FOldAmberText`](Museum1F.md#museum1foldambertext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 2, 3 | `AerodactylFossil` | `SPRITE_FACING_UP` |
| 2, 6 | `KabutopsFossil` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/Museum1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Museum1FDefaultScript` | 16–24 | Comparer `wYCoord` à `4` → différent : retour · Comparer `wXCoord` à `9` → égal : `.continue` · Comparer `wXCoord` à `10` → différent : retour |
| `Museum1FDefaultScript.continue` | 26–30 | Texte [`Museum1FScientist1Text`](Museum1F.md#museum1fscientist1comeagaintext) |
| [`Museum1FScientist1Text`](Museum1F.md#museum1fscientist1comeagaintext) | 44–51 | Comparer `wYCoord` à `4` → différent : `.not_right_of_scientist` · Comparer `wXCoord` à `13` → égal : `.behind_counter` · Vers `.check_ticket` |
| `Museum1FScientist1Text.not_right_of_scientist` | 53–57 | Comparer à `3` → différent : `.not_behind_counter` · Comparer `wXCoord` à `12` → égal : `.behind_counter` |
| `Museum1FScientist1Text.not_behind_counter` | 59–63 | Tester `EVENT_BOUGHT_MUSEUM_TICKET` → actif au départ : `.already_bought_ticket` · Texte [`_Museum1FScientist1GoToOtherSideText`](Museum1F.md#museum1fscientist1gotoothersidetext) |
| `Museum1FScientist1Text.check_ticket` | 65–66 | Tester `EVENT_BOUGHT_MUSEUM_TICKET` → inactif au départ : `.no_ticket` |
| `Museum1FScientist1Text.already_bought_ticket` | 68–70 | Texte [`_Museum1FScientist1TakePlentyOfTimeText`](Museum1F.md#museum1fscientist1takeplentyoftimetext) |
| `Museum1FScientist1Text.no_ticket` | 72–92 | Texte [`_Museum1FScientist1WouldYouLikeToComeInText`](Museum1F.md#museum1fscientist1wouldyouliketocomeintext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.deny_entry` · Vérifier le solde · Texte [`_Museum1FScientist1DontHaveEnoughMoneyText`](Museum1F.md#museum1fscientist1donthaveenoughmoneytext) |
| `Museum1FScientist1Text.no_ticket` | 72–92 | Vers `.deny_entry` |
| `Museum1FScientist1Text.buy_ticket` | 94–112 | Texte [`_Museum1FScientist1ThankYouText`](Museum1F.md#museum1fscientist1thankyoutext) · Activer `EVENT_BOUGHT_MUSEUM_TICKET` · Vers `.allow_entry` |
| `Museum1FScientist1Text.deny_entry` | 114–122 | Texte [`_Museum1FScientist1ComeAgainText`](Museum1F.md#museum1fscientist1comeagaintext) · Direction `PAD_DOWN` · Marche imposée |
| `Museum1FScientist1Text.allow_entry` | 124–126 | Suite → `Museum1FNoopScript` |
| `Museum1FScientist1Text.behind_counter` | 129–137 | Texte [`_Museum1FScientist1DoYouKnowWhatAmberIsText`](Museum1F.md#museum1fscientist1doyouknowwhatamberistext) · Choix oui/non · Comparer `wCurrentMenuItem` à `$0` → différent : `.explain_amber` · Texte [`_Museum1FScientist1TheresALabSomewhereText`](Museum1F.md#museum1fscientist1theresalabsomewheretext) |
| `Museum1FScientist1Text.explain_amber` | 139–140 | Texte [`_Museum1FScientist1AmberIsFossilizedTreeSapText`](Museum1F.md#museum1fscientist1amberisfossilizedtreesaptext) |
| [`Museum1FGamblerText`](Museum1F.md#museum1fgamblertext) | 181–184 | Texte [`_Museum1FGamblerText`](Museum1F.md#museum1fgamblertext) |
| [`Museum1FScientist2Text`](Museum1F.md#museum1fscientist2takethistoapokemonlabtext) | 191–204 | Tester `EVENT_GOT_OLD_AMBER` → actif au départ : `.got_item` · Texte [`_Museum1FScientist2TakeThisToAPokemonLabText`](Museum1F.md#museum1fscientist2takethistoapokemonlabtext) · Proposer `OLD_AMBER` × 1 → échec : `.bag_full` · Activer `EVENT_GOT_OLD_AMBER` · Masquer `TOGGLE_OLD_AMBER` · Texte [`_Museum1FScientist2ReceivedOldAmberText`](Museum1F.md#museum1fscientist2receivedoldambertext) |
| `Museum1FScientist2Text.bag_full` | 206–207 | Texte [`_Museum1FScientist2YouDontHaveSpaceText`](Museum1F.md#museum1fscientist2youdonthavespacetext) |
| `Museum1FScientist2Text.got_item` | 209 | Texte [`_Museum1FScientist2GetTheOldAmberCheckText`](Museum1F.md#museum1fscientist2gettheoldamberchecktext) |
| [`Museum1FScientist3Text`](Museum1F.md#museum1fscientist3text) | 232–235 | Texte [`_Museum1FScientist3Text`](Museum1F.md#museum1fscientist3text) |
| [`Museum1FOldAmberText`](Museum1F.md#museum1foldambertext) | 242–245 | Texte [`_Museum1FOldAmberText`](Museum1F.md#museum1foldambertext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/Museum1F.asm` et `data/maps/headers/Museum1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 10, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 11, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 3 | 16, 7 | Retour dynamique (`LAST_MAP`) | 2 |
| 4 | 17, 7 | Retour dynamique (`LAST_MAP`) | 2 |
| 5 | 7, 7 | [Museum2F](Museum2F.md) | 1 |
