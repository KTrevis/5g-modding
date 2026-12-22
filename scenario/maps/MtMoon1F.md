# MtMoon1F

[Routes 3 and 4](../mt-moon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 15, 23 | Scenery | — | `TEXT_MTMOON1F_BEWARE_ZUBAT_SIGN` | [`MtMoon1FBewareZubatSign`](MtMoon1F.md#mtmoon1fbewarezubatsign) |
| 5, 6 | `MTMOON1F_HIKER` | Stationary, facing south | `TEXT_MTMOON1F_HIKER` | `MtMoon1FHikerText` |
| 12, 16 | `MTMOON1F_YOUNGSTER1` | Stationary, facing east | `TEXT_MTMOON1F_YOUNGSTER1` | `MtMoon1FYoungster1Text` |
| 30, 4 | `MTMOON1F_COOLTRAINER_F1` | Stationary, facing south | `TEXT_MTMOON1F_COOLTRAINER_F1` | `MtMoon1FCooltrainerF1Text` |
| 24, 31 | `MTMOON1F_SUPER_NERD` | Stationary, facing north | `TEXT_MTMOON1F_SUPER_NERD` | `MtMoon1FSuperNerdText` |
| 16, 23 | `MTMOON1F_COOLTRAINER_F2` | Stationary, facing south | `TEXT_MTMOON1F_COOLTRAINER_F2` | `MtMoon1FCooltrainerF2Text` |
| 7, 22 | `MTMOON1F_YOUNGSTER2` | Stationary, facing south | `TEXT_MTMOON1F_YOUNGSTER2` | `MtMoon1FYoungster2Text` |
| 30, 27 | `MTMOON1F_YOUNGSTER3` | Stationary, facing east | `TEXT_MTMOON1F_YOUNGSTER3` | `MtMoon1FYoungster3Text` |
| 2, 20 | `MTMOON1F_POTION1` · initially visible (`TOGGLE_MT_MOON_1F_ITEM_1`) · item `POTION` | Stationary, any direction | `TEXT_MTMOON1F_POTION1` | `PickUpItemText` |
| 2, 2 | `MTMOON1F_MOON_STONE` · initially visible (`TOGGLE_MT_MOON_1F_ITEM_2`) · item `MOON_STONE` | Stationary, any direction | `TEXT_MTMOON1F_MOON_STONE` | `PickUpItemText` |
| 35, 31 | `MTMOON1F_RARE_CANDY` · initially visible (`TOGGLE_MT_MOON_1F_ITEM_3`) · item `RARE_CANDY` | Stationary, any direction | `TEXT_MTMOON1F_RARE_CANDY` | `PickUpItemText` |
| 36, 23 | `MTMOON1F_ESCAPE_ROPE` · initially visible (`TOGGLE_MT_MOON_1F_ITEM_4`) · item `ESCAPE_ROPE` | Stationary, any direction | `TEXT_MTMOON1F_ESCAPE_ROPE` | `PickUpItemText` |
| 20, 33 | `MTMOON1F_POTION2` · initially visible (`TOGGLE_MT_MOON_1F_ITEM_5`) · item `POTION` | Stationary, any direction | `TEXT_MTMOON1F_POTION2` | `PickUpItemText` |
| 5, 32 | `MTMOON1F_TM_WATER_GUN` · initially visible (`TOGGLE_MT_MOON_1F_ITEM_6`) · item `TM_WATER_GUN` | Stationary, any direction | `TEXT_MTMOON1F_TM_WATER_GUN` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `MTMOON1F_HIKER` | `OPP_HIKER` 1 | Geodude 10, Geodude 10, Onix 10 |
| `MTMOON1F_YOUNGSTER1` | `OPP_YOUNGSTER` 3 | Rattata 10, Rattata 10, Zubat 10 |
| `MTMOON1F_COOLTRAINER_F1` | `OPP_LASS` 5 | Oddish 11, Bellsprout 11 |
| `MTMOON1F_SUPER_NERD` | `OPP_SUPER_NERD` 1 | Magnemite 11, Voltorb 11 |
| `MTMOON1F_COOLTRAINER_F2` | `OPP_LASS` 6 | Clefairy 14 |
| `MTMOON1F_YOUNGSTER2` | `OPP_BUG_CATCHER` 7 | Weedle 11, Kakuna 11 |
| `MTMOON1F_YOUNGSTER3` | `OPP_BUG_CATCHER` 8 | Caterpie 10, Metapod 10, Caterpie 10 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `MTMOON1F_HIKER` | 2 | `EVENT_BEAT_MT_MOON_1_TRAINER_0` | [`MtMoon1FHikerBattleText`](MtMoon1F.md#mtmoon1fhikerbattletext) | [`MtMoon1FHikerEndBattleText`](MtMoon1F.md#mtmoon1fhikerendbattletext) | [`MtMoon1FHikerAfterBattleText`](MtMoon1F.md#mtmoon1fhikerafterbattletext) |
| `MTMOON1F_YOUNGSTER1` | 3 | `EVENT_BEAT_MT_MOON_1_TRAINER_1` | [`MtMoon1FYoungster1BattleText`](MtMoon1F.md#mtmoon1fyoungster1battletext) | [`MtMoon1FYoungster1EndBattleText`](MtMoon1F.md#mtmoon1fyoungster1endbattletext) | [`MtMoon1FYoungster1AfterBattleText`](MtMoon1F.md#mtmoon1fyoungster1afterbattletext) |
| `MTMOON1F_COOLTRAINER_F1` | 3 | `EVENT_BEAT_MT_MOON_1_TRAINER_2` | [`MtMoon1FCooltrainerF1BattleText`](MtMoon1F.md#mtmoon1fcooltrainerf1battletext) | [`MtMoon1FCooltrainerF1EndBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf1endbattletext) | [`MtMoon1FCooltrainerF1AfterBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf1afterbattletext) |
| `MTMOON1F_SUPER_NERD` | 3 | `EVENT_BEAT_MT_MOON_1_TRAINER_3` | [`MtMoon1FSuperNerdBattleText`](MtMoon1F.md#mtmoon1fsupernerdbattletext) | [`MtMoon1FSuperNerdEndBattleText`](MtMoon1F.md#mtmoon1fsupernerdendbattletext) | [`MtMoon1FSuperNerdAfterBattleText`](MtMoon1F.md#mtmoon1fsupernerdafterbattletext) |
| `MTMOON1F_COOLTRAINER_F2` | 3 | `EVENT_BEAT_MT_MOON_1_TRAINER_4` | [`MtMoon1FCooltrainerF2BattleText`](MtMoon1F.md#mtmoon1fcooltrainerf2battletext) | [`MtMoon1FCooltrainerF2EndBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf2endbattletext) | [`MtMoon1FCooltrainerF2AfterBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf2afterbattletext) |
| `MTMOON1F_YOUNGSTER2` | 3 | `EVENT_BEAT_MT_MOON_1_TRAINER_5` | [`MtMoon1FYoungster2BattleText`](MtMoon1F.md#mtmoon1fyoungster2battletext) | [`MtMoon1FYoungster2EndBattleText`](MtMoon1F.md#mtmoon1fyoungster2endbattletext) | [`MtMoon1FYoungster2AfterBattleText`](MtMoon1F.md#mtmoon1fyoungster2afterbattletext) |
| `MTMOON1F_YOUNGSTER3` | 3 | `EVENT_BEAT_MT_MOON_1_TRAINER_6` | [`MtMoon1FYoungster3BattleText`](MtMoon1F.md#mtmoon1fyoungster3battletext) | [`MtMoon1FYoungster3EndBattleText`](MtMoon1F.md#mtmoon1fyoungster3endbattletext) | [`MtMoon1FYoungster3AfterBattleText`](MtMoon1F.md#mtmoon1fyoungster3afterbattletext) |

## Conditions and sequence

### `scripts/MtMoon1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `MtMoon1TrainerHeader0` | 36 | `EVENT_BEAT_MT_MOON_1_TRAINER_0` · range 2 · opening, defeat, after battle → [`_MtMoon1FHikerBattleText`](MtMoon1F.md#mtmoon1fhikerbattletext) / [`_MtMoon1FHikerEndBattleText`](MtMoon1F.md#mtmoon1fhikerendbattletext) / [`_MtMoon1FHikerAfterBattleText`](MtMoon1F.md#mtmoon1fhikerafterbattletext) |
| `MtMoon1TrainerHeader1` | 38 | `EVENT_BEAT_MT_MOON_1_TRAINER_1` · range 3 · opening, defeat, after battle → [`_MtMoon1FYoungster1BattleText`](MtMoon1F.md#mtmoon1fyoungster1battletext) / [`_MtMoon1FYoungster1EndBattleText`](MtMoon1F.md#mtmoon1fyoungster1endbattletext) / [`_MtMoon1FYoungster1AfterBattleText`](MtMoon1F.md#mtmoon1fyoungster1afterbattletext) |
| `MtMoon1TrainerHeader2` | 40 | `EVENT_BEAT_MT_MOON_1_TRAINER_2` · range 3 · opening, defeat, after battle → [`_MtMoon1FCooltrainerF1BattleText`](MtMoon1F.md#mtmoon1fcooltrainerf1battletext) / [`_MtMoon1FCooltrainerF1EndBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf1endbattletext) / [`_MtMoon1FCooltrainerF1AfterBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf1afterbattletext) |
| `MtMoon1TrainerHeader3` | 42 | `EVENT_BEAT_MT_MOON_1_TRAINER_3` · range 3 · opening, defeat, after battle → [`_MtMoon1FSuperNerdBattleText`](MtMoon1F.md#mtmoon1fsupernerdbattletext) / [`_MtMoon1FSuperNerdEndBattleText`](MtMoon1F.md#mtmoon1fsupernerdendbattletext) / [`_MtMoon1FSuperNerdAfterBattleText`](MtMoon1F.md#mtmoon1fsupernerdafterbattletext) |
| `MtMoon1TrainerHeader4` | 44 | `EVENT_BEAT_MT_MOON_1_TRAINER_4` · range 3 · opening, defeat, after battle → [`_MtMoon1FCooltrainerF2BattleText`](MtMoon1F.md#mtmoon1fcooltrainerf2battletext) / [`_MtMoon1FCooltrainerF2EndBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf2endbattletext) / [`_MtMoon1FCooltrainerF2AfterBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf2afterbattletext) |
| `MtMoon1TrainerHeader5` | 46 | `EVENT_BEAT_MT_MOON_1_TRAINER_5` · range 3 · opening, defeat, after battle → [`_MtMoon1FYoungster2BattleText`](MtMoon1F.md#mtmoon1fyoungster2battletext) / [`_MtMoon1FYoungster2EndBattleText`](MtMoon1F.md#mtmoon1fyoungster2endbattletext) / [`_MtMoon1FYoungster2AfterBattleText`](MtMoon1F.md#mtmoon1fyoungster2afterbattletext) |
| `MtMoon1TrainerHeader6` | 48–49 | `EVENT_BEAT_MT_MOON_1_TRAINER_6` · range 3 · opening, defeat, after battle → [`_MtMoon1FYoungster3BattleText`](MtMoon1F.md#mtmoon1fyoungster3battletext) / [`_MtMoon1FYoungster3EndBattleText`](MtMoon1F.md#mtmoon1fyoungster3endbattletext) / [`_MtMoon1FYoungster3AfterBattleText`](MtMoon1F.md#mtmoon1fyoungster3afterbattletext) |

## English dialogue

### MtMoon1FHikerBattleText

`_MtMoon1FHikerBattleText` · [text/MtMoon1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L1) · `MtMoon1FHikerBattleText`

~~~text
WHOA! You shocked
me! Oh, you're
just a kid!
~~~

### MtMoon1FHikerEndBattleText

`_MtMoon1FHikerEndBattleText` · [text/MtMoon1F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L7) · `MtMoon1FHikerEndBattleText`

~~~text
Wow!
Shocked again!
~~~

### MtMoon1FHikerAfterBattleText

`_MtMoon1FHikerAfterBattleText` · [text/MtMoon1F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L12) · `MtMoon1FHikerAfterBattleText`

~~~text
Kids like you
shouldn't be
here!
~~~

### MtMoon1FYoungster1BattleText

`_MtMoon1FYoungster1BattleText` · [text/MtMoon1F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L18) · `MtMoon1FYoungster1BattleText`

~~~text
Did you come to
explore too?
~~~

### MtMoon1FYoungster1EndBattleText

`_MtMoon1FYoungster1EndBattleText` · [text/MtMoon1F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L23) · `MtMoon1FYoungster1EndBattleText`

~~~text
Losing
stinks!
~~~

### MtMoon1FYoungster1AfterBattleText

`_MtMoon1FYoungster1AfterBattleText` · [text/MtMoon1F.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L28) · `MtMoon1FYoungster1AfterBattleText`

~~~text
I came down here
to show off to
girls.
~~~

### MtMoon1FCooltrainerF1BattleText

`_MtMoon1FCooltrainerF1BattleText` · [text/MtMoon1F.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L34) · `MtMoon1FCooltrainerF1BattleText`

~~~text
Wow! It's way
bigger in here
than I thought!
~~~

### MtMoon1FCooltrainerF1EndBattleText

`_MtMoon1FCooltrainerF1EndBattleText` · [text/MtMoon1F.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L40) · `MtMoon1FCooltrainerF1EndBattleText`

~~~text
Oh!
I lost it!
~~~

### MtMoon1FCooltrainerF1AfterBattleText

`_MtMoon1FCooltrainerF1AfterBattleText` · [text/MtMoon1F.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L45) · `MtMoon1FCooltrainerF1AfterBattleText`

~~~text
How do you get
out of here?
~~~

### MtMoon1FSuperNerdBattleText

`_MtMoon1FSuperNerdBattleText` · [text/MtMoon1F.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L50) · `MtMoon1FSuperNerdBattleText`

~~~text
What! Don't sneak
up on me!
~~~

### MtMoon1FSuperNerdEndBattleText

`_MtMoon1FSuperNerdEndBattleText` · [text/MtMoon1F.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L55) · `MtMoon1FSuperNerdEndBattleText`

~~~text
My
POKéMON won't do!
~~~

### MtMoon1FSuperNerdAfterBattleText

`_MtMoon1FSuperNerdAfterBattleText` · [text/MtMoon1F.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L60) · `MtMoon1FSuperNerdAfterBattleText`

~~~text
I have to find
stronger POKéMON.
~~~

### MtMoon1FCooltrainerF2BattleText

`_MtMoon1FCooltrainerF2BattleText` · [text/MtMoon1F.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L65) · `MtMoon1FCooltrainerF2BattleText`

~~~text
What? I'm waiting
for my friends to
find me here.
~~~

### MtMoon1FCooltrainerF2EndBattleText

`_MtMoon1FCooltrainerF2EndBattleText` · [text/MtMoon1F.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L71) · `MtMoon1FCooltrainerF2EndBattleText`

~~~text
I lost?
~~~

### MtMoon1FCooltrainerF2AfterBattleText

`_MtMoon1FCooltrainerF2AfterBattleText` · [text/MtMoon1F.asm:75](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L75) · `MtMoon1FCooltrainerF2AfterBattleText`

~~~text
I heard there are
some very rare
fossils here.
~~~

### MtMoon1FYoungster2BattleText

`_MtMoon1FYoungster2BattleText` · [text/MtMoon1F.asm:81](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L81) · `MtMoon1FYoungster2BattleText`

~~~text
Suspicious men
are in the cave.
What about you?
~~~

### MtMoon1FYoungster2EndBattleText

`_MtMoon1FYoungster2EndBattleText` · [text/MtMoon1F.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L87) · `MtMoon1FYoungster2EndBattleText`

~~~text
You
got me!
~~~

### MtMoon1FYoungster2AfterBattleText

`_MtMoon1FYoungster2AfterBattleText` · [text/MtMoon1F.asm:92](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L92) · `MtMoon1FYoungster2AfterBattleText`

~~~text
I saw them! I'm
sure they're from
TEAM ROCKET!
~~~

### MtMoon1FYoungster3BattleText

`_MtMoon1FYoungster3BattleText` · [text/MtMoon1F.asm:98](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L98) · `MtMoon1FYoungster3BattleText`

~~~text
Go through this
cave to get to
CERULEAN CITY!
~~~

### MtMoon1FYoungster3EndBattleText

`_MtMoon1FYoungster3EndBattleText` · [text/MtMoon1F.asm:104](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L104) · `MtMoon1FYoungster3EndBattleText`

~~~text
I
lost.
~~~

### MtMoon1FYoungster3AfterBattleText

`_MtMoon1FYoungster3AfterBattleText` · [text/MtMoon1F.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L109) · `MtMoon1FYoungster3AfterBattleText`

~~~text
ZUBAT is tough!
But, it can be
useful if you
catch one.
~~~

### MtMoon1FBewareZubatSign

`_MtMoon1FBewareZubatSign` · [text/MtMoon1F.asm:116](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L116) · `MtMoon1FBewareZubatSign`

~~~text
Beware! ZUBAT is
a blood sucker!
~~~

## Exits and connections

Sources · `data/maps/objects/MtMoon1F.asm` and `data/maps/headers/MtMoon1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 14, 35 | Dynamic return (`LAST_MAP`) | 2 |
| 2 | 15, 35 | Dynamic return (`LAST_MAP`) | 2 |
| 3 | 5, 5 | [MtMoonB1F](MtMoonB1F.md) | 1 |
| 4 | 17, 11 | [MtMoonB1F](MtMoonB1F.md) | 3 |
| 5 | 25, 15 | [MtMoonB1F](MtMoonB1F.md) | 4 |
