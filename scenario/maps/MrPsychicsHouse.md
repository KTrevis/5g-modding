# MrPsychicsHouse

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 3 | `MRPSYCHICSHOUSE_MR_PSYCHIC` | Stationary, facing west | `TEXT_MRPSYCHICSHOUSE_MR_PSYCHIC` | [`MrPsychicsHouseMrPsychicText`](MrPsychicsHouse.md#mrpsychicshousemrpsychicyouwantedthistext) |

## Conditions and sequence

### `scripts/MrPsychicsHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`MrPsychicsHouseMrPsychicText`](MrPsychicsHouse.md#mrpsychicshousemrpsychicyouwantedthistext) | 9–20 | Check `EVENT_GOT_TM29` → initially set: `.got_item` · Text [`_MrPsychicsHouseMrPsychicYouWantedThisText`](MrPsychicsHouse.md#mrpsychicshousemrpsychicyouwantedthistext) · Offer `TM_PSYCHIC_M` × 1 → failure: `.bag_full` · Text [`_MrPsychicsHouseMrPsychicReceivedTM29Text`](MrPsychicsHouse.md#mrpsychicshousemrpsychicreceivedtm29text) · Set `EVENT_GOT_TM29` |
| `MrPsychicsHouseMrPsychicText.bag_full` | 22–24 | Text [`_MrPsychicsHouseMrPsychicTM29NoRoomText`](MrPsychicsHouse.md#mrpsychicshousemrpsychictm29noroomtext) |
| `MrPsychicsHouseMrPsychicText.got_item` | 26–27 | Text [`_MrPsychicsHouseMrPsychicTM29ExplanationText`](MrPsychicsHouse.md#mrpsychicshousemrpsychictm29explanationtext) |

## English dialogue

### MrPsychicsHouseMrPsychicYouWantedThisText

`_MrPsychicsHouseMrPsychicYouWantedThisText` · [text/MrPsychicsHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrPsychicsHouse.asm#L1) · `MrPsychicsHouseMrPsychicText.YouWantedThisText`

~~~text
...Wait! Don't
say a word!

You wanted this!
~~~

### MrPsychicsHouseMrPsychicReceivedTM29Text

`_MrPsychicsHouseMrPsychicReceivedTM29Text` · [text/MrPsychicsHouse.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrPsychicsHouse.asm#L8) · `MrPsychicsHouseMrPsychicText.ReceivedTM29Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### MrPsychicsHouseMrPsychicTM29ExplanationText

`_MrPsychicsHouseMrPsychicTM29ExplanationText` · [text/MrPsychicsHouse.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrPsychicsHouse.asm#L15) · `MrPsychicsHouseMrPsychicText.TM29ExplanationText`

~~~text
TM29 is PSYCHIC!

It can lower the
target's SPECIAL
abilities.
~~~

### MrPsychicsHouseMrPsychicTM29NoRoomText

`_MrPsychicsHouseMrPsychicTM29NoRoomText` · [text/MrPsychicsHouse.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrPsychicsHouse.asm#L23) · `MrPsychicsHouseMrPsychicText.TM29NoRoomText`

~~~text
Where do you plan
to put this?
~~~

## Exits and connections

Sources · `data/maps/objects/MrPsychicsHouse.asm` and `data/maps/headers/MrPsychicsHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 8 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 8 |
