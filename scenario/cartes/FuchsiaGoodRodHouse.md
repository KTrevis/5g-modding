# FuchsiaGoodRodHouse

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 3 | `FUCHSIAGOODRODHOUSE_FISHING_GURU` | Fixe, est | `TEXT_FUCHSIAGOODRODHOUSE_FISHING_GURU` | [`FuchsiaGoodRodHouseFishingGuruText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishinggurutext) |

## Conditions et déroulement

### `scripts/FuchsiaGoodRodHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`FuchsiaGoodRodHouseFishingGuruText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishinggurutext) | 9–25 | Tester `BIT_GOT_GOOD_ROD` → actif : `.got_item` · Texte [`_FuchsiaGoodRodHouseFishingGuruText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishinggurutext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.refused` · Proposer `GOOD_ROD` × 1 → échec : `.bag_full` |
| [`FuchsiaGoodRodHouseFishingGuruText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishinggurutext) | 9–25 | Activer `BIT_GOT_GOOD_ROD` · Texte [`_FuchsiaGoodRodHouseFishingGuruReceivedGoodRodText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishinggurureceivedgoodrodtext) |
| `FuchsiaGoodRodHouseFishingGuruText.bag_full` | 27–28 | Texte [`_FuchsiaGoodRodHouseFishingGuruNoRoomText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishinggurunoroomtext) |
| `FuchsiaGoodRodHouseFishingGuruText.refused` | 30–31 | Texte [`_FuchsiaGoodRodHouseFishingGuruThatsSoDisappointingText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishingguruthatssodisappointingtext) |
| `FuchsiaGoodRodHouseFishingGuruText.got_item` | 33 | Texte [`_FuchsiaGoodRodHouseFishingGuruHowAreTheFishText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishingguruhowarethefishtext) |

## Dialogues anglais

### FuchsiaGoodRodHouseFishingGuruText

`_FuchsiaGoodRodHouseFishingGuruText` · [text/FuchsiaGoodRodHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGoodRodHouse.asm#L1) · `FuchsiaGoodRodHouseFishingGuruText.Text`

~~~text
I'm the FISHING
GURU's older
brother!

I simply Looove
fishing!

Do you like to
fish?
~~~

### FuchsiaGoodRodHouseFishingGuruReceivedGoodRodText

`_FuchsiaGoodRodHouseFishingGuruReceivedGoodRodText` · [text/FuchsiaGoodRodHouse.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGoodRodHouse.asm#L13) · `FuchsiaGoodRodHouseFishingGuruText.ReceivedGoodRodText`

~~~text
Grand! I like
your style!

Take this and
fish, young one!

<PLAYER> received
a <wStringBuffer>!
~~~

### FuchsiaGoodRodHouseFishingGuruThatsSoDisappointingText

`_FuchsiaGoodRodHouseFishingGuruThatsSoDisappointingText` · [text/FuchsiaGoodRodHouse.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGoodRodHouse.asm#L26) · `FuchsiaGoodRodHouseFishingGuruText.ThatsSoDisappointingText`

~~~text
Oh... That's so
disappointing...
~~~

### FuchsiaGoodRodHouseFishingGuruHowAreTheFishText

`_FuchsiaGoodRodHouseFishingGuruHowAreTheFishText` · [text/FuchsiaGoodRodHouse.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGoodRodHouse.asm#L31) · `FuchsiaGoodRodHouseFishingGuruText.HowAreTheFishText`

~~~text
Hello there,
<PLAYER>!

How are the fish
biting?
~~~

### FuchsiaGoodRodHouseFishingGuruNoRoomText

`_FuchsiaGoodRodHouseFishingGuruNoRoomText` · [text/FuchsiaGoodRodHouse.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGoodRodHouse.asm#L39) · `FuchsiaGoodRodHouseFishingGuruText.NoRoomText`

~~~text
Oh no!

You have no room
for my gift!
~~~

## Accès et passages

Sources · `data/maps/objects/FuchsiaGoodRodHouse.asm` et `data/maps/headers/FuchsiaGoodRodHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 0 | Retour dynamique (`LAST_MAP`) | 9 |
| 2 | 2, 7 | Retour dynamique (`LAST_MAP`) | 8 |
| 3 | 3, 7 | Retour dynamique (`LAST_MAP`) | 8 |
