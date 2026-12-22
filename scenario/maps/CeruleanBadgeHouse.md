# CeruleanBadgeHouse

[Cerulean City](../cerulean.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 3 | `CERULEANBADGEHOUSE_MIDDLE_AGED_MAN` | Stationary, facing east | `TEXT_CERULEANBADGEHOUSE_MIDDLE_AGED_MAN` | [`CeruleanBadgeHouseMiddleAgedManText`](CeruleanBadgeHouse.md#ceruleanbadgehousemiddleagedmantext) |

## Conditions and sequence

### `scripts/CeruleanBadgeHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`CeruleanBadgeHouseMiddleAgedManText`](CeruleanBadgeHouse.md#ceruleanbadgehousemiddleagedmantext) | 13–18 | Text [`_CeruleanBadgeHouseMiddleAgedManText`](CeruleanBadgeHouse.md#ceruleanbadgehousemiddleagedmantext) |
| `CeruleanBadgeHouseMiddleAgedManText.loop` | 20–47 | Text [`_CeruleanBadgeHouseMiddleAgedManWhichBadgeText`](CeruleanBadgeHouse.md#ceruleanbadgehousemiddleagedmanwhichbadgetext) · See `CeruleanBadgeHouseBadgeTextPointers` |
| `CeruleanBadgeHouseMiddleAgedManText.done` | 49–53 | Text [`_CeruleanBadgeHouseMiddleAgedManVisitAnyTimeText`](CeruleanBadgeHouse.md#ceruleanbadgehousemiddleagedmanvisitanytimetext) |

## English dialogue

### CeruleanBadgeHouseMiddleAgedManText

`_CeruleanBadgeHouseMiddleAgedManText` · [text/CeruleanBadgeHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanBadgeHouse.asm#L1) · `CeruleanBadgeHouseMiddleAgedManText.Text`

~~~text
POKéMON BADGEs
are owned only by
skilled trainers.

I see you have
at least one.

Those BADGEs have
amazing secrets!
~~~

### CeruleanBadgeHouseMiddleAgedManWhichBadgeText

`_CeruleanBadgeHouseMiddleAgedManWhichBadgeText` · [text/CeruleanBadgeHouse.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanBadgeHouse.asm#L13) · `CeruleanBadgeHouseMiddleAgedManText.WhichBadgeText`

~~~text
Now then...

Which of the 8
BADGEs should I
describe?
~~~

### CeruleanBadgeHouseMiddleAgedManVisitAnyTimeText

`_CeruleanBadgeHouseMiddleAgedManVisitAnyTimeText` · [text/CeruleanBadgeHouse.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanBadgeHouse.asm#L21) · `CeruleanBadgeHouseMiddleAgedManText.VisitAnyTimeText`

~~~text
Come visit me any
time you wish.
~~~

### CeruleanBadgeHouseBoulderBadgeText

`_CeruleanBadgeHouseBoulderBadgeText` · [text/CeruleanBadgeHouse.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanBadgeHouse.asm#L26) · `CeruleanBadgeHouseBoulderBadgeText`

~~~text
The ATTACK of all
POKéMON increases
a little bit.

It also lets you
use FLASH any
time you desire.
~~~

### CeruleanBadgeHouseCascadeBadgeText

`_CeruleanBadgeHouseCascadeBadgeText` · [text/CeruleanBadgeHouse.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanBadgeHouse.asm#L36) · `CeruleanBadgeHouseCascadeBadgeText`

~~~text
POKéMON up to L30
will obey you.

Any higher, they
become unruly!

It also lets you
use CUT outside
of battle.
~~~

### CeruleanBadgeHouseThunderBadgeText

`_CeruleanBadgeHouseThunderBadgeText` · [text/CeruleanBadgeHouse.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanBadgeHouse.asm#L48) · `CeruleanBadgeHouseThunderBadgeText`

~~~text
The SPEED of all
POKéMON increases
a little bit.

It also lets you
use FLY outside
of battle.
~~~

### CeruleanBadgeHouseRainbowBadgeText

`_CeruleanBadgeHouseRainbowBadgeText` · [text/CeruleanBadgeHouse.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanBadgeHouse.asm#L58) · `CeruleanBadgeHouseRainbowBadgeText`

~~~text
POKéMON up to L50
will obey you.

Any higher, they
become unruly!

It also lets you
use STRENGTH out-
side of battle.
~~~

### CeruleanBadgeHouseSoulBadgeText

`_CeruleanBadgeHouseSoulBadgeText` · [text/CeruleanBadgeHouse.asm:70](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanBadgeHouse.asm#L70) · `CeruleanBadgeHouseSoulBadgeText`

~~~text
The DEFENSE of all
POKéMON increases
a little bit.

It also lets you
use SURF outside
of battle.
~~~

### CeruleanBadgeHouseMarshBadgeText

`_CeruleanBadgeHouseMarshBadgeText` · [text/CeruleanBadgeHouse.asm:80](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanBadgeHouse.asm#L80) · `CeruleanBadgeHouseMarshBadgeText`

~~~text
POKéMON up to L70
will obey you.

Any higher, they
become unruly!
~~~

### CeruleanBadgeHouseVolcanoBadgeText

`_CeruleanBadgeHouseVolcanoBadgeText` · [text/CeruleanBadgeHouse.asm:88](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanBadgeHouse.asm#L88) · `CeruleanBadgeHouseVolcanoBadgeText`

~~~text
Your POKéMON's
SPECIAL abilities
increase a bit.
~~~

### CeruleanBadgeHouseEarthBadgeText

`_CeruleanBadgeHouseEarthBadgeText` · [text/CeruleanBadgeHouse.asm:94](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanBadgeHouse.asm#L94) · `CeruleanBadgeHouseEarthBadgeText`

~~~text
All POKéMON will
obey you!
~~~

## Exits and connections

Sources · `data/maps/objects/CeruleanBadgeHouse.asm` and `data/maps/headers/CeruleanBadgeHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 0 | Dynamic return (`LAST_MAP`) | 10 |
| 2 | 2, 7 | Dynamic return (`LAST_MAP`) | 9 |
| 3 | 3, 7 | Dynamic return (`LAST_MAP`) | 9 |
