# RedsHouse1F

[Pallet Town](../pallet-town.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | Scenery | — | `TEXT_REDSHOUSE1F_TV` | [`RedsHouse1FTVText`](RedsHouse1F.md#redshouse1ftvstandbymemovietext) |
| 5, 4 | `REDSHOUSE1F_MOM` | Stationary, facing west | `TEXT_REDSHOUSE1F_MOM` | [`RedsHouse1FMomText`](RedsHouse1F.md#redshouse1fmomwakeuptext) |

## Conditions and sequence

### `scripts/RedsHouse1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`RedsHouse1FMomText`](RedsHouse1F.md#redshouse1fmomwakeuptext) | 10–16 | Check `BIT_GOT_STARTER` → active: `.heal` · Text [`_RedsHouse1FMomWakeUpText`](RedsHouse1F.md#redshouse1fmomwakeuptext) |
| `RedsHouse1FMomText.heal` | 18 | To `RedsHouse1FMomHealScript` |
| `RedsHouse1FMomHealScript` | 27–34 | Text [`_RedsHouse1FMomYouShouldRestText`](RedsHouse1F.md#redshouse1fmomyoushouldresttext) · Care Team |
| `RedsHouse1FMomHealScript.next` | 36–44 | Compare `wChannelSoundIDs` to `MUSIC_PKMN_HEALED` → equal: `.next` · Text [`_RedsHouse1FMomLookingGreatText`](RedsHouse1F.md#redshouse1fmomlookinggreattext) |
| [`RedsHouse1FTVText`](RedsHouse1F.md#redshouse1ftvstandbymemovietext) | 54–59 | Text [`_RedsHouse1FTVWrongSideText`](RedsHouse1F.md#redshouse1ftvwrongsidetext) · Text [`_RedsHouse1FTVStandByMeMovieText`](RedsHouse1F.md#redshouse1ftvstandbymemovietext) |

## English dialogue

### RedsHouse1FMomWakeUpText

`_RedsHouse1FMomWakeUpText` · [text/RedsHouse1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RedsHouse1F.asm#L1) · `RedsHouse1FMomText.WakeUpText`

~~~text
MOM: Right.
All boys leave
home some day.
It said so on TV.

PROF.OAK, next
door, is looking
for you.
~~~

### RedsHouse1FMomYouShouldRestText

`_RedsHouse1FMomYouShouldRestText` · [text/RedsHouse1F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RedsHouse1F.asm#L12) · `RedsHouse1FMomYouShouldRestText`

~~~text
MOM: <PLAYER>!
You should take a
quick rest.
~~~

### RedsHouse1FMomLookingGreatText

`_RedsHouse1FMomLookingGreatText` · [text/RedsHouse1F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RedsHouse1F.asm#L18) · `RedsHouse1FMomLookingGreatText`

~~~text
MOM: Oh good!
You and your
POKéMON are
looking great!
Take care now!
~~~

### RedsHouse1FTVStandByMeMovieText

`_RedsHouse1FTVStandByMeMovieText` · [text/RedsHouse1F.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RedsHouse1F.asm#L26) · `RedsHouse1FTVText.StandByMeMovieText`

~~~text
There's a movie
on TV. Four boys
are walking on
railroad tracks.

I better go too.
~~~

### RedsHouse1FTVWrongSideText

`_RedsHouse1FTVWrongSideText` · [text/RedsHouse1F.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RedsHouse1F.asm#L35) · `RedsHouse1FTVText.WrongSideText`

~~~text
Oops, wrong side.
~~~

## Exits and connections

Sources · `data/maps/objects/RedsHouse1F.asm` and `data/maps/headers/RedsHouse1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 3 | 7, 1 | [RedsHouse2F](RedsHouse2F.md) | 1 |
