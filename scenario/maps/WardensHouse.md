# WardensHouse

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext) · [`_BoulderText`](text_1.md#bouldertext) · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 3 | Scenery | — | `TEXT_WARDENSHOUSE_DISPLAY_LEFT` | [`WardensHouseDisplayText`](WardensHouse.md#wardenshousedisplayphotosandfossilstext) |
| 5, 3 | Scenery | — | `TEXT_WARDENSHOUSE_DISPLAY_RIGHT` | [`WardensHouseDisplayText`](WardensHouse.md#wardenshousedisplayphotosandfossilstext) |
| 2, 3 | `WARDENSHOUSE_WARDEN` | Stationary, any direction | `TEXT_WARDENSHOUSE_WARDEN` | [`WardensHouseWardenText`](WardensHouse.md#wardenshousewardengibberish1text) |
| 8, 3 | `WARDENSHOUSE_RARE_CANDY` · initially visible (`TOGGLE_WARDENS_HOUSE_ITEM`) · item `RARE_CANDY` | Stationary, any direction | `TEXT_WARDENSHOUSE_RARE_CANDY` | `PickUpItemText` |
| 8, 4 | `WARDENSHOUSE_BOULDER` | Fixed, moving rock | `TEXT_WARDENSHOUSE_BOULDER` | `BoulderText` |

## Conditions and sequence

### `scripts/WardensHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`WardensHouseWardenText`](WardensHouse.md#wardenshousewardengibberish1text) | 13–28 | Check `EVENT_GOT_HM04` → initially set: `.got_item` · Check the Bag `GOLD_TEETH` → present: `.have_gold_teeth` · Check `EVENT_GAVE_GOLD_TEETH` → initially set: `.gave_gold_teeth` · Text [`_WardensHouseWardenGibberish1Text`](WardensHouse.md#wardenshousewardengibberish1text) · Choice yes/no · Read `wCurrentMenuItem` |
| [`WardensHouseWardenText`](WardensHouse.md#wardenshousewardengibberish1text) | 13–28 | Text [`_WardensHouseWardenGibberish3Text`](WardensHouse.md#wardenshousewardengibberish3text) · Text [`_WardensHouseWardenGibberish2Text`](WardensHouse.md#wardenshousewardengibberish2text) |
| `WardensHouseWardenText.have_gold_teeth` | 33–38 | Text [`_WardensHouseWardenGaveTheGoldTeethText`](WardensHouse.md#wardenshousewardengavethegoldteethtext) · Remove Object · Set `EVENT_GAVE_GOLD_TEETH` |
| `WardensHouseWardenText.gave_gold_teeth` | 40–48 | Text [`_WardensHouseWardenThanksText`](WardensHouse.md#wardenshousewardenthankstext) · Offer `HM_STRENGTH` × 1 → failure: `.bag_full` · Text [`_WardensHouseWardenReceivedHM04Text`](WardensHouse.md#wardenshousewardenreceivedhm04text) · Set `EVENT_GOT_HM04` |
| `WardensHouseWardenText.got_item` | 50–52 | Text [`_WardensHouseWardenHM04ExplanationText`](WardensHouse.md#wardenshousewardenhm04explanationtext) |
| `WardensHouseWardenText.bag_full` | 54–55 | Text [`_WardensHouseWardenHM04NoRoomText`](WardensHouse.md#wardenshousewardenhm04noroomtext) |
| [`WardensHouseDisplayText`](WardensHouse.md#wardenshousedisplayphotosandfossilstext) | 97–102 | Text [`_WardensHouseDisplayMerchandiseText`](WardensHouse.md#wardenshousedisplaymerchandisetext) · Text [`_WardensHouseDisplayPhotosAndFossilsText`](WardensHouse.md#wardenshousedisplayphotosandfossilstext) |

## English dialogue

### WardensHouseWardenGibberish1Text

`_WardensHouseWardenGibberish1Text` · [text/WardensHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L1) · `WardensHouseWardenText.Gibberish1Text`

~~~text
WARDEN: Hif fuff
hefifoo!

Ha lof ha feef ee
hafahi ho. Heff
hee fwee!
~~~

### WardensHouseWardenGibberish2Text

`_WardensHouseWardenGibberish2Text` · [text/WardensHouse.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L10) · `WardensHouseWardenText.Gibberish2Text`

~~~text
Ah howhee ho hoo!
Eef ee hafahi ho!
~~~

### WardensHouseWardenGibberish3Text

`_WardensHouseWardenGibberish3Text` · [text/WardensHouse.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L15) · `WardensHouseWardenText.Gibberish3Text`

~~~text
Ha? He ohay heh
ha hoo ee haheh!
~~~

### WardensHouseWardenGaveTheGoldTeethText

`_WardensHouseWardenGaveTheGoldTeethText` · [text/WardensHouse.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L20) · `WardensHouseWardenText.GaveTheGoldTeethText`

~~~text
<PLAYER> gave the
GOLD TEETH to the
WARDEN!
~~~

### WardensHouseWardenTeethPoppedInHisTeethText

`_WardensHouseWardenTeethPoppedInHisTeethText` · [text/WardensHouse.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L26) · `WardensHouseWardenText.PoppedInHisTeethText`

~~~text
The WARDEN popped
in his teeth!
~~~

### WardensHouseWardenThanksText

`_WardensHouseWardenThanksText` · [text/WardensHouse.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L33) · `WardensHouseWardenText.ThanksText`

~~~text
WARDEN: Thanks,
kid! No one could
understand a word
that I said.

I couldn't work
that way.
Let me give you
something for
your trouble.
~~~

### WardensHouseWardenReceivedHM04Text

`_WardensHouseWardenReceivedHM04Text` · [text/WardensHouse.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L46) · `WardensHouseWardenText.ReceivedHM04Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### WardensHouseWardenHM04ExplanationText

`_WardensHouseWardenHM04ExplanationText` · [text/WardensHouse.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L53) · `WardensHouseWardenText.HM04ExplanationText`

~~~text
WARDEN: HM04
teaches STRENGTH!

It lets POKéMON
move boulders
when you're out-
side of battle.

Oh yes, did you
find SECRET HOUSE
in SAFARI ZONE?

If you do, you
win an HM!

I hear it's the
rare SURF HM.
~~~

### WardensHouseWardenHM04NoRoomText

`_WardensHouseWardenHM04NoRoomText` · [text/WardensHouse.asm:73](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L73) · `WardensHouseWardenText.HM04NoRoomText`

~~~text
Your pack is
stuffed full!
~~~

### WardensHouseDisplayPhotosAndFossilsText

`_WardensHouseDisplayPhotosAndFossilsText` · [text/WardensHouse.asm:78](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L78) · `WardensHouseDisplayText.PhotosAndFossilsText`

~~~text
POKéMON photos
and fossils.
~~~

### WardensHouseDisplayMerchandiseText

`_WardensHouseDisplayMerchandiseText` · [text/WardensHouse.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L83) · `WardensHouseDisplayText.MerchandiseText`

~~~text
Old POKéMON
merchandise.
~~~

## Exits and connections

Sources · `data/maps/objects/WardensHouse.asm` and `data/maps/headers/WardensHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 7 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 5, 7 | Dynamic return (`LAST_MAP`) | 4 |
