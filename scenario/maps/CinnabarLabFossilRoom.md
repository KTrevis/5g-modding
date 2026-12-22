# CinnabarLabFossilRoom

[Cinnabar Island](../cinnabar-island.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_WannaTrade1Text`](text_7.md#wannatrade1text)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 2 | `CINNABARLABFOSSILROOM_SCIENTIST1` | Walks east–west | `TEXT_CINNABARLABFOSSILROOM_SCIENTIST1` | [`CinnabarLabFossilRoomScientist1Text`](CinnabarLabFossilRoom.md#cinnabarlabfossilroomscientist1text) |
| 7, 6 | `CINNABARLABFOSSILROOM_SCIENTIST2` | Stationary, facing north | `TEXT_CINNABARLABFOSSILROOM_SCIENTIST2` | `CinnabarLabFossilRoomScientist2Text` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |
| 2, 4 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/CinnabarLabFossilRoom.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Lab4Script_GetFossilsInBag.loop` | 16–37 | If zero → `.done` · If zero → `.loop` |
| [`CinnabarLabFossilRoomScientist1Text`](CinnabarLabFossilRoom.md#cinnabarlabfossilroomscientist1text) | 50–60 | Check `EVENT_GAVE_FOSSIL_TO_LAB` → initially set: `.check_done_reviving` · Text [`_CinnabarLabFossilRoomScientist1Text`](CinnabarLabFossilRoom.md#cinnabarlabfossilroomscientist1text) · If zero → `.no_fossils` |
| `CinnabarLabFossilRoomScientist1Text.no_fossils` | 62–63 | Text [`_CinnabarLabFossilRoomScientist1NoFossilsText`](CinnabarLabFossilRoom.md#cinnabarlabfossilroomscientist1nofossilstext) |
| `CinnabarLabFossilRoomScientist1Text.check_done_reviving` | 67–71 | Check `EVENT_LAB_STILL_REVIVING_FOSSIL` → initially clear: `.done_reviving` · Text [`_CinnabarLabFossilRoomScientist1GoForAWalkText`](CinnabarLabFossilRoom.md#cinnabarlabfossilroomscientist1goforawalktext) |
| `CinnabarLabFossilRoomScientist1Text.done_reviving` | 73–83 | Text [`_CinnabarLabFossilRoomScientist1FossilIsBackToLifeText`](CinnabarLabFossilRoom.md#cinnabarlabfossilroomscientist1fossilisbacktolifetext) · Set `EVENT_LAB_HANDING_OVER_FOSSIL_MON` · Propose Pokémon · Clear `EVENT_GAVE_FOSSIL_TO_LAB`, `EVENT_LAB_STILL_REVIVING_FOSSIL`, `EVENT_LAB_HANDING_OVER_FOSSIL_MON` |
| `CinnabarLabFossilRoomScientist2Text` | 102–106 | Trade `TRADE_FOR_SAILOR` · Propose an exchange |

## English dialogue

### CinnabarLabFossilRoomScientist1Text

`_CinnabarLabFossilRoomScientist1Text` · [text/CinnabarLabFossilRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabFossilRoom.asm#L1) · `CinnabarLabFossilRoomScientist1Text.Text`

~~~text
Hiya!

I am important
doctor!

I study here rare
POKéMON fossils!

You! Have you a
fossil for me?
~~~

### CinnabarLabFossilRoomScientist1NoFossilsText

`_CinnabarLabFossilRoomScientist1NoFossilsText` · [text/CinnabarLabFossilRoom.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabFossilRoom.asm#L14) · `CinnabarLabFossilRoomScientist1Text.NoFossilsText`

~~~text
No! Is too bad!
~~~

### CinnabarLabFossilRoomScientist1GoForAWalkText

`_CinnabarLabFossilRoomScientist1GoForAWalkText` · [text/CinnabarLabFossilRoom.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabFossilRoom.asm#L18) · `CinnabarLabFossilRoomScientist1Text.GoForAWalkText`

~~~text
I take a little
time!

You go for walk a
little while!
~~~

### CinnabarLabFossilRoomScientist1FossilIsBackToLifeText

`_CinnabarLabFossilRoomScientist1FossilIsBackToLifeText` · [text/CinnabarLabFossilRoom.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabFossilRoom.asm#L26) · `CinnabarLabFossilRoomScientist1Text.FossilIsBackToLifeText`

~~~text
Where were you?

Your fossil is
back to life!

It was <wStringBuffer>
like I think!
~~~

### CinnabarLabFossilRoomScientist1SeesFossilText

`_CinnabarLabFossilRoomScientist1SeesFossilText` · [text/CinnabarLabFossilRoom.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabFossilRoom.asm#L38)

~~~text
Oh! That is
<wNameBuffer>!

It is fossil of
<wStringBuffer>, a
POKéMON that is
already extinct!

My Resurrection
Machine will make
that POKéMON live
again!
~~~

### CinnabarLabFossilRoomScientist1TakesFossilText

`_CinnabarLabFossilRoomScientist1TakesFossilText` · [text/CinnabarLabFossilRoom.asm:57](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabFossilRoom.asm#L57)

~~~text
So! You hurry and
give me that!

<PLAYER> handed
over <wNameBuffer>!
~~~

### CinnabarLabFossilRoomScientist1GoForAWalkText2

`_CinnabarLabFossilRoomScientist1GoForAWalkText2` · [text/CinnabarLabFossilRoom.asm:67](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabFossilRoom.asm#L67)

~~~text
I take a little
time!

You go for walk a
little while!
~~~

### CinnabarLabFossilRoomScientist1ComeAgainText

`_CinnabarLabFossilRoomScientist1ComeAgainText` · [text/CinnabarLabFossilRoom.asm:75](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabFossilRoom.asm#L75)

~~~text
Aiyah! You come
again!
~~~

## Exits and connections

Sources · `data/maps/objects/CinnabarLabFossilRoom.asm` and `data/maps/headers/CinnabarLabFossilRoom.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | [CinnabarLab](CinnabarLab.md) | 5 |
| 2 | 3, 7 | [CinnabarLab](CinnabarLab.md) | 5 |
