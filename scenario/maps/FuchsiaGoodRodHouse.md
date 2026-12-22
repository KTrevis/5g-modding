# FuchsiaGoodRodHouse

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 3 | `FUCHSIAGOODRODHOUSE_FISHING_GURU` | Stationary, facing east | `TEXT_FUCHSIAGOODRODHOUSE_FISHING_GURU` | [`FuchsiaGoodRodHouseFishingGuruText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishinggurutext) |

## Conditions and sequence

### `scripts/FuchsiaGoodRodHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`FuchsiaGoodRodHouseFishingGuruText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishinggurutext) | 9–25 | Check `BIT_GOT_GOOD_ROD` → active: `.got_item` · Text [`_FuchsiaGoodRodHouseFishingGuruText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishinggurutext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.refused` · Offer `GOOD_ROD` × 1 → failure: `.bag_full` |
| [`FuchsiaGoodRodHouseFishingGuruText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishinggurutext) | 9–25 | Set `BIT_GOT_GOOD_ROD` · Text [`_FuchsiaGoodRodHouseFishingGuruReceivedGoodRodText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishinggurureceivedgoodrodtext) |
| `FuchsiaGoodRodHouseFishingGuruText.bag_full` | 27–28 | Text [`_FuchsiaGoodRodHouseFishingGuruNoRoomText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishinggurunoroomtext) |
| `FuchsiaGoodRodHouseFishingGuruText.refused` | 30–31 | Text [`_FuchsiaGoodRodHouseFishingGuruThatsSoDisappointingText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishingguruthatssodisappointingtext) |
| `FuchsiaGoodRodHouseFishingGuruText.got_item` | 33 | Text [`_FuchsiaGoodRodHouseFishingGuruHowAreTheFishText`](FuchsiaGoodRodHouse.md#fuchsiagoodrodhousefishingguruhowarethefishtext) |

## English dialogue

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

## Exits and connections

Sources · `data/maps/objects/FuchsiaGoodRodHouse.asm` and `data/maps/headers/FuchsiaGoodRodHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 0 | Dynamic return (`LAST_MAP`) | 9 |
| 2 | 2, 7 | Dynamic return (`LAST_MAP`) | 8 |
| 3 | 3, 7 | Dynamic return (`LAST_MAP`) | 8 |
