# VermilionOldRodHouse

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 4 | `VERMILIONOLDRODHOUSE_FISHING_GURU` | Stationary, facing east | `TEXT_VERMILIONOLDRODHOUSE_FISHING_GURU` | [`VermilionOldRodHouseFishingGuruText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurudoyouliketofishtext) |

## Conditions and sequence

### `scripts/VermilionOldRodHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`VermilionOldRodHouseFishingGuruText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurudoyouliketofishtext) | 9–25 | Check `BIT_GOT_OLD_ROD` → active: `.got_old_rod` · Text [`_VermilionOldRodHouseFishingGuruDoYouLikeToFishText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurudoyouliketofishtext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.refused` · Offer `OLD_ROD` × 1 → failure: `.bag_full` |
| [`VermilionOldRodHouseFishingGuruText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurudoyouliketofishtext) | 9–25 | Set `BIT_GOT_OLD_ROD` · Text [`_VermilionOldRodHouseFishingGuruTakeThisText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurutakethistext) + [`_VermilionOldRodHouseFishingGuruFishingIsAWayOfLifeText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurufishingisawayoflifetext) · To `.print_text` |
| `VermilionOldRodHouseFishingGuruText.bag_full` | 27–28 | Text [`_VermilionOldRodHouseFishingGuruNoRoomText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurunoroomtext) · To `.print_text` |
| `VermilionOldRodHouseFishingGuruText.refused` | 30–31 | Text [`_VermilionOldRodHouseFishingGuruThatsSoDisappointingText`](VermilionOldRodHouse.md#vermilionoldrodhousefishingguruthatssodisappointingtext) · To `.print_text` |
| `VermilionOldRodHouseFishingGuruText.got_old_rod` | 33 | Text [`_VermilionOldRodHouseFishingGuruHowAreTheFishBitingText`](VermilionOldRodHouse.md#vermilionoldrodhousefishingguruhowarethefishbitingtext) |

## English dialogue

### VermilionOldRodHouseFishingGuruDoYouLikeToFishText

`_VermilionOldRodHouseFishingGuruDoYouLikeToFishText` · [text/VermilionOldRodHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionOldRodHouse.asm#L1) · `VermilionOldRodHouseFishingGuruText.DoYouLikeToFishText`

~~~text
I'm the FISHING
GURU!

I simply Looove
fishing!

Do you like to
fish?
~~~

### VermilionOldRodHouseFishingGuruTakeThisText

`_VermilionOldRodHouseFishingGuruTakeThisText` · [text/VermilionOldRodHouse.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionOldRodHouse.asm#L12) · `VermilionOldRodHouseFishingGuruText.TakeThisText`

~~~text
Grand! I like
your style!

Take this and
fish, young one!

<PLAYER> received
an <wStringBuffer>!
~~~

### VermilionOldRodHouseFishingGuruFishingIsAWayOfLifeText

`_VermilionOldRodHouseFishingGuruFishingIsAWayOfLifeText` · [text/VermilionOldRodHouse.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionOldRodHouse.asm#L25) · `VermilionOldRodHouseFishingGuruText.TakeThisText`

~~~text
Fishing is a way
of life!

From the seas to
rivers, go out
and land the big
one, young one!
~~~

### VermilionOldRodHouseFishingGuruThatsSoDisappointingText

`_VermilionOldRodHouseFishingGuruThatsSoDisappointingText` · [text/VermilionOldRodHouse.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionOldRodHouse.asm#L37) · `VermilionOldRodHouseFishingGuruText.ThatsSoDisappointingText`

~~~text
Oh... That's so
disappointing...
~~~

### VermilionOldRodHouseFishingGuruHowAreTheFishBitingText

`_VermilionOldRodHouseFishingGuruHowAreTheFishBitingText` · [text/VermilionOldRodHouse.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionOldRodHouse.asm#L42) · `VermilionOldRodHouseFishingGuruText.HowAreTheFishBitingText`

~~~text
Hello there,
<PLAYER>!

How are the fish
biting?
~~~

### VermilionOldRodHouseFishingGuruNoRoomText

`_VermilionOldRodHouseFishingGuruNoRoomText` · [text/VermilionOldRodHouse.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionOldRodHouse.asm#L50) · `VermilionOldRodHouseFishingGuruText.NoRoomText`

~~~text
Oh no!

You have no room
for my gift!
~~~

## Exits and connections

Sources · `data/maps/objects/VermilionOldRodHouse.asm` and `data/maps/headers/VermilionOldRodHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 9 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 9 |
