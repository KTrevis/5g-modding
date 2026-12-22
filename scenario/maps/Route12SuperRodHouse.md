# Route12SuperRodHouse

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 4 | `ROUTE12SUPERRODHOUSE_FISHING_GURU` | Stationary, facing east | `TEXT_ROUTE12SUPERRODHOUSE_FISHING_GURU` | [`Route12SuperRodHouseFishingGuruText`](Route12SuperRodHouse.md#route12superrodhousefishinggurudoyouliketofishtext) |

## Conditions and sequence

### `scripts/Route12SuperRodHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`Route12SuperRodHouseFishingGuruText`](Route12SuperRodHouse.md#route12superrodhousefishinggurudoyouliketofishtext) | 9–25 | Check `BIT_GOT_SUPER_ROD` → active: `.got_item` · Text [`_Route12SuperRodHouseFishingGuruDoYouLikeToFishText`](Route12SuperRodHouse.md#route12superrodhousefishinggurudoyouliketofishtext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.refused` · Offer `SUPER_ROD` × 1 → failure: `.bag_full` |
| [`Route12SuperRodHouseFishingGuruText`](Route12SuperRodHouse.md#route12superrodhousefishinggurudoyouliketofishtext) | 9–25 | Set `BIT_GOT_SUPER_ROD` · Text [`_Route12SuperRodHouseFishingGuruReceivedSuperRodText`](Route12SuperRodHouse.md#route12superrodhousefishinggurureceivedsuperrodtext) + [`_Route12SuperRodHouseFishingGuruFishingWayOfLifeText`](Route12SuperRodHouse.md#route12superrodhousefishinggurufishingwayoflifetext) |
| `Route12SuperRodHouseFishingGuruText.bag_full` | 27–28 | Text [`_Route12SuperRodHouseFishingGuruNoRoomText`](Route12SuperRodHouse.md#route12superrodhousefishinggurunoroomtext) |
| `Route12SuperRodHouseFishingGuruText.refused` | 30–31 | Text [`_Route12SuperRodHouseFishingGuruThatsDisappointingText`](Route12SuperRodHouse.md#route12superrodhousefishingguruthatsdisappointingtext) |
| `Route12SuperRodHouseFishingGuruText.got_item` | 33 | Text [`_Route12SuperRodHouseFishingGuruTryFishingText`](Route12SuperRodHouse.md#route12superrodhousefishinggurutryfishingtext) |

## English dialogue

### Route12SuperRodHouseFishingGuruDoYouLikeToFishText

`_Route12SuperRodHouseFishingGuruDoYouLikeToFishText` · [text/Route12SuperRodHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12SuperRodHouse.asm#L1) · `Route12SuperRodHouseFishingGuruText.DoYouLikeToFishText`

~~~text
I'm the FISHING
GURU's brother!

I simply Looove
fishing!

Do you like to
fish?
~~~

### Route12SuperRodHouseFishingGuruReceivedSuperRodText

`_Route12SuperRodHouseFishingGuruReceivedSuperRodText` · [text/Route12SuperRodHouse.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12SuperRodHouse.asm#L12) · `Route12SuperRodHouseFishingGuruText.ReceivedSuperRodText`

~~~text
Grand! I like
your style!

Take this and
fish, young one!

<PLAYER> received
a <wStringBuffer>!
~~~

### Route12SuperRodHouseFishingGuruFishingWayOfLifeText

`_Route12SuperRodHouseFishingGuruFishingWayOfLifeText` · [text/Route12SuperRodHouse.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12SuperRodHouse.asm#L25) · `Route12SuperRodHouseFishingGuruText.ReceivedSuperRodText`

~~~text
Fishing is a way
of life!

From the seas to
rivers, go out
and land the big
one!
~~~

### Route12SuperRodHouseFishingGuruThatsDisappointingText

`_Route12SuperRodHouseFishingGuruThatsDisappointingText` · [text/Route12SuperRodHouse.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12SuperRodHouse.asm#L37) · `Route12SuperRodHouseFishingGuruText.ThatsDisappointingText`

~~~text
Oh... That's so
disappointing...
~~~

### Route12SuperRodHouseFishingGuruTryFishingText

`_Route12SuperRodHouseFishingGuruTryFishingText` · [text/Route12SuperRodHouse.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12SuperRodHouse.asm#L42) · `Route12SuperRodHouseFishingGuruText.TryFishingText`

~~~text
Hello there,
<PLAYER>!

Use the SUPER ROD
in any water!
You can catch
different kinds
of POKéMON.

Try fishing
wherever you can!
~~~

### Route12SuperRodHouseFishingGuruNoRoomText

`_Route12SuperRodHouseFishingGuruNoRoomText` · [text/Route12SuperRodHouse.asm:56](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12SuperRodHouse.asm#L56) · `Route12SuperRodHouseFishingGuruText.NoRoomText`

~~~text
Oh no!

I had a gift for
you, but you have
no room for it!
~~~

## Exits and connections

Sources · `data/maps/objects/Route12SuperRodHouse.asm` and `data/maps/headers/Route12SuperRodHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 4 |
