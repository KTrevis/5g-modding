# Daycare

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 3 | `DAYCARE_GENTLEMAN` | Fixe, est | `TEXT_DAYCARE_GENTLEMAN` | [`DaycareGentlemanText`](Daycare.md#daycaregentlemanintrotext) |

## Conditions et déroulement

### `scripts/Daycare.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`DaycareGentlemanText`](Daycare.md#daycaregentlemanintrotext) | 9–60 | Si non nul → `.daycareInUse` · Texte [`_DaycareGentlemanIntroText`](Daycare.md#daycaregentlemanintrotext) · Choix oui/non · Lire `wCurrentMenuItem` · Texte [`_DaycareGentlemanComeAgainText`](Daycare.md#daycaregentlemancomeagaintext) · Lire `wPartyCount` |
| [`DaycareGentlemanText`](Daycare.md#daycaregentlemanintrotext) | 9–60 | Texte [`_DaycareGentlemanOnlyHaveOneMonText`](Daycare.md#daycaregentlemanonlyhaveonemontext) · Texte [`_DaycareGentlemanWhichMonText`](Daycare.md#daycaregentlemanwhichmontext) · Texte [`_DaycareGentlemanAllRightThenText`](Daycare.md#daycaregentlemanallrightthentext) · Texte [`_DaycareGentlemanCantAcceptMonWithHMText`](Daycare.md#daycaregentlemancantacceptmonwithhmtext) · Texte [`_DaycareGentlemanWillLookAfterMonText`](Daycare.md#daycaregentlemanwilllookaftermontext) · Texte [`_DaycareGentlemanComeSeeMeInAWhileText`](Daycare.md#daycaregentlemancomeseemeinawhiletext) |
| `DaycareGentlemanText.daycareInUse` | 63–83 | Comparer à `MAX_LEVEL` → inférieur : `.skipCalcExp` |
| `DaycareGentlemanText.skipCalcExp` | 86–100 | Texte [`_DaycareGentlemanMonNeedsMoreTimeText`](Daycare.md#daycaregentlemanmonneedsmoretimetext) · Texte [`_DaycareGentlemanMonHasGrownText`](Daycare.md#daycaregentlemanmonhasgrowntext) |
| `DaycareGentlemanText.next` | 103–120 | Texte [`_DaycareGentlemanNoRoomForMonText`](Daycare.md#daycaregentlemannoroomformontext) |
| `DaycareGentlemanText.calcPriceLoop` | 122–150 | Texte [`_DaycareGentlemanOweMoneyText`](Daycare.md#daycaregentlemanowemoneytext) · Choix oui/non · Texte [`_DaycareGentlemanAllRightThenText`](Daycare.md#daycaregentlemanallrightthentext) · Lire `wCurrentMenuItem` · Si non nul → `.leaveMonInDayCare` · Vérifier le solde |
| `DaycareGentlemanText.calcPriceLoop` | 122–150 | Texte [`_DaycareGentlemanNotEnoughMoneyText`](Daycare.md#daycaregentlemannotenoughmoneytext) · Vers `.leaveMonInDayCare` |
| `DaycareGentlemanText.enoughMoney` | 153–204 | Texte [`_DaycareGentlemanHeresYourMonText`](Daycare.md#daycaregentlemanheresyourmontext) · Lire `wPartyCount` · Texte [`_DaycareGentlemanGotMonBackText`](Daycare.md#daycaregentlemangotmonbacktext) |

## Dialogues anglais

### DaycareGentlemanIntroText

`_DaycareGentlemanIntroText` · [text/Daycare.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare.asm#L1) · `DaycareGentlemanText.IntroText`

~~~text
I run a DAYCARE.
Would you like me
to raise one of
your POKéMON?
~~~

### DaycareGentlemanWhichMonText

`_DaycareGentlemanWhichMonText` · [text/Daycare.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare.asm#L8) · `DaycareGentlemanText.WhichMonText`

~~~text
Which POKéMON
should I raise?
~~~

### DaycareGentlemanWillLookAfterMonText

`_DaycareGentlemanWillLookAfterMonText` · [text/Daycare.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare.asm#L13) · `DaycareGentlemanText.WillLookAfterMonText`

~~~text
Fine, I'll look
after <wNameBuffer>
for a while.
~~~

### DaycareGentlemanComeSeeMeInAWhileText

`_DaycareGentlemanComeSeeMeInAWhileText` · [text/Daycare.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare.asm#L21) · `DaycareGentlemanText.ComeSeeMeInAWhileText`

~~~text
Come see me in
a while.
~~~

### DaycareGentlemanMonHasGrownText

`_DaycareGentlemanMonHasGrownText` · [text/Daycare.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare.asm#L26) · `DaycareGentlemanText.MonHasGrownText`

~~~text
Your <wNameBuffer>
has grown a lot!

By level, it's
grown by <wDayCareNumLevelsGrown>!

Aren't I great?
~~~

### DaycareGentlemanOweMoneyText

`_DaycareGentlemanOweMoneyText` · [text/Daycare.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare.asm#L40) · `DaycareGentlemanText.OweMoneyText`

~~~text
You owe me ¥<wDayCareTotalCost>
for the return
of this POKéMON.
~~~

### DaycareGentlemanGotMonBackText

`_DaycareGentlemanGotMonBackText` · [text/Daycare.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare.asm#L48) · `DaycareGentlemanText.GotMonBackText`

~~~text
<PLAYER> got
<wDayCareMonName> back!
~~~

### DaycareGentlemanMonNeedsMoreTimeText

`_DaycareGentlemanMonNeedsMoreTimeText` · [text/Daycare.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare.asm#L55) · `DaycareGentlemanText.MonNeedsMoreTimeText`

~~~text
Back already?
Your <wNameBuffer>
needs some more
time with me.
~~~

### DaycareGentlemanAllRightThenText

`_DaycareGentlemanAllRightThenText` · [text/Daycare_2.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare_2.asm#L1) · `DaycareGentlemanText.AllRightThenText`

~~~text
All right then,
~~~

### DaycareGentlemanComeAgainText

`_DaycareGentlemanComeAgainText` · [text/Daycare_2.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare_2.asm#L6) · `DaycareGentlemanText.ComeAgainText`

~~~text
come again.
~~~

### DaycareGentlemanNoRoomForMonText

`_DaycareGentlemanNoRoomForMonText` · [text/Daycare_2.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare_2.asm#L10) · `DaycareGentlemanText.NoRoomForMonText`

~~~text
You have no room
for this POKéMON!
~~~

### DaycareGentlemanOnlyHaveOneMonText

`_DaycareGentlemanOnlyHaveOneMonText` · [text/Daycare_2.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare_2.asm#L15) · `DaycareGentlemanText.OnlyHaveOneMonText`

~~~text
You only have one
POKéMON with you.
~~~

### DaycareGentlemanCantAcceptMonWithHMText

`_DaycareGentlemanCantAcceptMonWithHMText` · [text/Daycare_2.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare_2.asm#L20) · `DaycareGentlemanText.CantAcceptMonWithHMText`

~~~text
I can't accept a
POKéMON that
knows an HM move.
~~~

### DaycareGentlemanHeresYourMonText

`_DaycareGentlemanHeresYourMonText` · [text/Daycare_2.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare_2.asm#L26) · `DaycareGentlemanText.HeresYourMonText`

~~~text
Thank you! Here's
your POKéMON!
~~~

### DaycareGentlemanNotEnoughMoneyText

`_DaycareGentlemanNotEnoughMoneyText` · [text/Daycare_2.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Daycare_2.asm#L31) · `DaycareGentlemanText.NotEnoughMoneyText`

~~~text
Hey, you don't
have enough ¥!
~~~

## Accès et passages

Sources · `data/maps/objects/Daycare.asm` et `data/maps/headers/Daycare.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 5 |
