# SSAnneCaptainsRoom

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 1 | Scenery | — | `TEXT_SSANNECAPTAINSROOM_TRASH` | [`SSAnneCaptainsRoomTrashText`](SSAnneCaptainsRoom.md#ssannecaptainsroomtrashtext) |
| 1, 2 | Scenery | — | `TEXT_SSANNECAPTAINSROOM_SEASICK_BOOK` | [`SSAnneCaptainsRoomSeasickBookText`](SSAnneCaptainsRoom.md#ssannecaptainsroomseasickbooktext) |
| 4, 2 | `SSANNECAPTAINSROOM_CAPTAIN` | Stationary, facing north | `TEXT_SSANNECAPTAINSROOM_CAPTAIN` | `SSAnneCaptainsRoomCaptainText` |

## Conditions and sequence

### `scripts/SSAnneCaptainsRoom.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SSAnneCaptainsRoom_Script` | 2–3 | To `SSAnneCaptainsRoomEventScript` |
| `SSAnneCaptainsRoomEventScript` | 6–10 | Check `EVENT_RUBBED_CAPTAINS_BACK` → active at the start: return · Set `BIT_NO_NPC_FACE_PLAYER` |
| `SSAnneCaptainsRoomCaptainText` | 19–32 | Check `EVENT_GOT_HM01` → initially set: `.got_item` · Text [`_SSAnneCaptainsRoomRubCaptainsBackText`](SSAnneCaptainsRoom.md#ssannecaptainsroomrubcaptainsbacktext) · Text [`_SSAnneCaptainsRoomCaptainIFeelMuchBetterText`](SSAnneCaptainsRoom.md#ssannecaptainsroomcaptainifeelmuchbettertext) · Offer `HM_CUT` × 1 → failure: `.bag_full` · Text [`_SSAnneCaptainsRoomCaptainReceivedHM01Text`](SSAnneCaptainsRoom.md#ssannecaptainsroomcaptainreceivedhm01text) · Set `EVENT_GOT_HM01` |
| `SSAnneCaptainsRoomCaptainText.bag_full` | 34–38 | Text [`_SSAnneCaptainsRoomCaptainHM01NoRoomText`](SSAnneCaptainsRoom.md#ssannecaptainsroomcaptainhm01noroomtext) · Set `BIT_NO_NPC_FACE_PLAYER` |
| `SSAnneCaptainsRoomCaptainText.got_item` | 40–41 | Text [`_SSAnneCaptainsRoomCaptainNotSickAnymoreText`](SSAnneCaptainsRoom.md#ssannecaptainsroomcaptainnotsickanymoretext) |
| `SSAnneCaptainsRoomRubCaptainsBackText.loop` | 62–69 | Compare `wChannelSoundIDs` to `MUSIC_PKMN_HEALED` → equal: `.loop` · Set `EVENT_RUBBED_CAPTAINS_BACK` · Clear `BIT_NO_NPC_FACE_PLAYER` |

## English dialogue

### SSAnneCaptainsRoomRubCaptainsBackText

`_SSAnneCaptainsRoomRubCaptainsBackText` · [text/SSAnneCaptainsRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L1) · `SSAnneCaptainsRoomRubCaptainsBackText`

~~~text
CAPTAIN: Ooargh...
I feel hideous...
Urrp! Seasick...

<PLAYER> rubbed
the CAPTAIN's
back!

Rub-rub...
Rub-rub...
~~~

### SSAnneCaptainsRoomCaptainIFeelMuchBetterText

`_SSAnneCaptainsRoomCaptainIFeelMuchBetterText` · [text/SSAnneCaptainsRoom.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L14) · `SSAnneCaptainsRoomCaptainIFeelMuchBetterText`

~~~text
CAPTAIN: Whew!
Thank you! I
feel much better!

You want to see
my CUT technique?

I could show you
if I wasn't ill...

I know! You can
have this!

Teach it to your
POKéMON and you
can see it CUT
any time!
~~~

### SSAnneCaptainsRoomCaptainReceivedHM01Text

`_SSAnneCaptainsRoomCaptainReceivedHM01Text` · [text/SSAnneCaptainsRoom.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L34) · `SSAnneCaptainsRoomCaptainReceivedHM01Text`

~~~text
<PLAYER> got
<wStringBuffer>!
~~~

### SSAnneCaptainsRoomCaptainNotSickAnymoreText

`_SSAnneCaptainsRoomCaptainNotSickAnymoreText` · [text/SSAnneCaptainsRoom.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L41) · `SSAnneCaptainsRoomCaptainNotSickAnymoreText`

~~~text
CAPTAIN: Whew!

Now that I'm not
sick any more, I
guess it's time.
~~~

### SSAnneCaptainsRoomCaptainHM01NoRoomText

`_SSAnneCaptainsRoomCaptainHM01NoRoomText` · [text/SSAnneCaptainsRoom.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L49) · `SSAnneCaptainsRoomCaptainHM01NoRoomText`

~~~text
Oh no! You have
no room for this!
~~~

### SSAnneCaptainsRoomTrashText

`_SSAnneCaptainsRoomTrashText` · [text/SSAnneCaptainsRoom.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L54) · `SSAnneCaptainsRoomTrashText`

~~~text
Yuck! Shouldn't
have looked!
~~~

### SSAnneCaptainsRoomSeasickBookText

`_SSAnneCaptainsRoomSeasickBookText` · [text/SSAnneCaptainsRoom.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L59) · `SSAnneCaptainsRoomSeasickBookText`

~~~text
How to Conquer
Seasickness...
The CAPTAIN's
reading this!
~~~

## Exits and connections

Sources · `data/maps/objects/SSAnneCaptainsRoom.asm` and `data/maps/headers/SSAnneCaptainsRoom.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 0, 7 | [SSAnne2F](SSAnne2F.md) | 9 |
