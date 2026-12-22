# MrFujisHouse

[Lavender Town](../lavender.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 5 | `MRFUJISHOUSE_SUPER_NERD` | Stationary, any direction | `TEXT_MRFUJISHOUSE_SUPER_NERD` | [`MrFujisHouseSuperNerdText`](MrFujisHouse.md#mrfujishousesupernerdmrfujiisntheretext) |
| 6, 3 | `MRFUJISHOUSE_LITTLE_GIRL` | Stationary, facing south | `TEXT_MRFUJISHOUSE_LITTLE_GIRL` | [`MrFujisHouseLittleGirlText`](MrFujisHouse.md#mrfujishouselittlegirlthisismrfujishousetext) |
| 6, 4 | `MRFUJISHOUSE_PSYDUCK` | Stationary, facing north | `TEXT_MRFUJISHOUSE_PSYDUCK` | [`MrFujisHousePsyduckText`](MrFujisHouse.md#mrfujishousepsyducktext) |
| 1, 3 | `MRFUJISHOUSE_NIDORINO` | Stationary, any direction | `TEXT_MRFUJISHOUSE_NIDORINO` | [`MrFujisHouseNidorinoText`](MrFujisHouse.md#mrfujishousenidorinotext) |
| 3, 1 | `MRFUJISHOUSE_MR_FUJI` · initially hidden (`TOGGLE_MR_FUJIS_HOUSE_MR_FUJI`) | Stationary, any direction | `TEXT_MRFUJISHOUSE_MR_FUJI` | [`MrFujisHouseMrFujiText`](MrFujisHouse.md#mrfujishousemrfujiithinkthismayhelpyourquesttext) |
| 3, 3 | `MRFUJISHOUSE_POKEDEX` | Stationary, any direction | `TEXT_MRFUJISHOUSE_POKEDEX` | [`MrFujisHouseMrFujiPokedexText`](MrFujisHouse.md#mrfujishousemrfujipokedextext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 1 | `PrintMagazinesText` | `SPRITE_FACING_DOWN` |
| 1, 1 | `PrintMagazinesText` | `SPRITE_FACING_DOWN` |
| 7, 1 | `PrintMagazinesText` | `SPRITE_FACING_DOWN` |

## Conditions and sequence

### `scripts/MrFujisHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`MrFujisHouseSuperNerdText`](MrFujisHouse.md#mrfujishousesupernerdmrfujiisntheretext) | 15–20 | Check `EVENT_RESCUED_MR_FUJI` → initially set: `.rescued_mr_fuji` · Text [`_MrFujisHouseSuperNerdMrFujiIsntHereText`](MrFujisHouse.md#mrfujishousesupernerdmrfujiisntheretext) |
| `MrFujisHouseSuperNerdText.rescued_mr_fuji` | 22–23 | Text [`_MrFujisHouseSuperNerdMrFujiHadBeenPrayingText`](MrFujisHouse.md#mrfujishousesupernerdmrfujihadbeenprayingtext) |
| [`MrFujisHouseLittleGirlText`](MrFujisHouse.md#mrfujishouselittlegirlthisismrfujishousetext) | 36–41 | Check `EVENT_RESCUED_MR_FUJI` → initially set: `.rescued_mr_fuji` · Text [`_MrFujisHouseLittleGirlThisIsMrFujisHouseText`](MrFujisHouse.md#mrfujishouselittlegirlthisismrfujishousetext) |
| `MrFujisHouseLittleGirlText.rescued_mr_fuji` | 43–44 | Text [`_MrFujisHouseLittleGirlPokemonAreNiceToHugText`](MrFujisHouse.md#mrfujishouselittlegirlpokemonarenicetohugtext) |
| [`MrFujisHouseMrFujiText`](MrFujisHouse.md#mrfujishousemrfujiithinkthismayhelpyourquesttext) | 71–82 | Check `EVENT_GOT_POKE_FLUTE` → initially set: `.got_item` · Text [`_MrFujisHouseMrFujiIThinkThisMayHelpYourQuestText`](MrFujisHouse.md#mrfujishousemrfujiithinkthismayhelpyourquesttext) · Offer `POKE_FLUTE` × 1 → failure: `.bag_full` · Text [`_MrFujisHouseMrFujiReceivedPokeFluteText`](MrFujisHouse.md#mrfujishousemrfujireceivedpokeflutetext) + [`_MrFujisHouseMrFujiPokeFluteExplanationText`](MrFujisHouse.md#mrfujishousemrfujipokefluteexplanationtext) · Set `EVENT_GOT_POKE_FLUTE` |
| `MrFujisHouseMrFujiText.bag_full` | 84–86 | Text [`_MrFujisHouseMrFujiPokeFluteNoRoomText`](MrFujisHouse.md#mrfujishousemrfujipokeflutenoroomtext) |
| `MrFujisHouseMrFujiText.got_item` | 88–89 | Text [`_MrFujisHouseMrFujiHasMyFluteHelpedYouText`](MrFujisHouse.md#mrfujishousemrfujihasmyflutehelpedyoutext) |

## English dialogue

### MrFujisHouseSuperNerdMrFujiIsntHereText

`_MrFujisHouseSuperNerdMrFujiIsntHereText` · [text/MrFujisHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L1) · `MrFujisHouseSuperNerdText.MrFujiIsntHereText`

~~~text
That's odd, MR.FUJI
isn't here.
Where'd he go?
~~~

### MrFujisHouseSuperNerdMrFujiHadBeenPrayingText

`_MrFujisHouseSuperNerdMrFujiHadBeenPrayingText` · [text/MrFujisHouse.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L7) · `MrFujisHouseSuperNerdText.MrFujiHadBeenPrayingText`

~~~text
MR.FUJI had been
praying alone for
CUBONE's mother.
~~~

### MrFujisHouseLittleGirlThisIsMrFujisHouseText

`_MrFujisHouseLittleGirlThisIsMrFujisHouseText` · [text/MrFujisHouse.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L13) · `MrFujisHouseLittleGirlText.ThisIsMrFujisHouseText`

~~~text
This is really
MR.FUJI's house.

He's really kind!

He looks after
abandoned and
orphaned POKéMON!
~~~

### MrFujisHouseLittleGirlPokemonAreNiceToHugText

`_MrFujisHouseLittleGirlPokemonAreNiceToHugText` · [text/MrFujisHouse.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L24) · `MrFujisHouseLittleGirlText.PokemonAreNiceToHugText`

~~~text
It's so warm!
POKéMON are so
nice to hug!
~~~

### MrFujisHousePsyduckText

`_MrFujisHousePsyduckText` · [text/MrFujisHouse.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L30) · `MrFujisHousePsyduckText`

~~~text
PSYDUCK: Gwappa!
~~~

### MrFujisHouseNidorinoText

`_MrFujisHouseNidorinoText` · [text/MrFujisHouse.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L34) · `MrFujisHouseNidorinoText`

~~~text
NIDORINO: Gaoo!
~~~

### MrFujisHouseMrFujiIThinkThisMayHelpYourQuestText

`_MrFujisHouseMrFujiIThinkThisMayHelpYourQuestText` · [text/MrFujisHouse.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L38) · `MrFujisHouseMrFujiText.IThinkThisMayHelpYourQuestText`

~~~text
MR.FUJI: <PLAYER>.

Your POKéDEX quest
may fail without
love for your
POKéMON.

I think this may
help your quest.
~~~

### MrFujisHouseMrFujiReceivedPokeFluteText

`_MrFujisHouseMrFujiReceivedPokeFluteText` · [text/MrFujisHouse.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L50) · `MrFujisHouseMrFujiText.ReceivedPokeFluteText`

~~~text
<PLAYER> received
a <wStringBuffer>!
~~~

### MrFujisHouseMrFujiPokeFluteExplanationText

`_MrFujisHouseMrFujiPokeFluteExplanationText` · [text/MrFujisHouse.asm:57](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L57) · `MrFujisHouseMrFujiText.ReceivedPokeFluteText`

~~~text
Upon hearing POKé
FLUTE, sleeping
POKéMON will
spring awake.

It works on all
sleeping POKéMON.
~~~

### MrFujisHouseMrFujiPokeFluteNoRoomText

`_MrFujisHouseMrFujiPokeFluteNoRoomText` · [text/MrFujisHouse.asm:69](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L69) · `MrFujisHouseMrFujiText.PokeFluteNoRoomText`

~~~text
You must make
room for this!
~~~

### MrFujisHouseMrFujiHasMyFluteHelpedYouText

`_MrFujisHouseMrFujiHasMyFluteHelpedYouText` · [text/MrFujisHouse.asm:74](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L74) · `MrFujisHouseMrFujiText.HasMyFluteHelpedYouText`

~~~text
MR.FUJI: Has my
FLUTE helped you?
~~~

### MrFujisHouseMrFujiPokedexText

`_MrFujisHouseMrFujiPokedexText` · [text/MrFujisHouse.asm:79](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L79) · `MrFujisHouseMrFujiPokedexText`

~~~text
POKéMON Monthly
Grand Prize
Drawing!

The application
form is...

Gone! It's been
clipped out!
~~~

## Exits and connections

Sources · `data/maps/objects/MrFujisHouse.asm` and `data/maps/headers/MrFujisHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 3 |
