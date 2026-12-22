# RockTunnel1F

[Route 11, Diglett's Cave and the Rock Tunnel](../rock-tunnel.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 11, 29 | Scenery | — | `TEXT_ROCKTUNNEL1F_SIGN` | [`RockTunnel1FSignText`](RockTunnel1F.md#rocktunnel1fsigntext) |
| 7, 5 | `ROCKTUNNEL1F_HIKER1` | Stationary, facing south | `TEXT_ROCKTUNNEL1F_HIKER1` | `RockTunnel1FHiker1Text` |
| 5, 16 | `ROCKTUNNEL1F_HIKER2` | Stationary, facing south | `TEXT_ROCKTUNNEL1F_HIKER2` | `RockTunnel1FHiker2Text` |
| 17, 15 | `ROCKTUNNEL1F_HIKER3` | Stationary, facing west | `TEXT_ROCKTUNNEL1F_HIKER3` | `RockTunnel1FHiker3Text` |
| 23, 8 | `ROCKTUNNEL1F_SUPER_NERD` | Stationary, facing west | `TEXT_ROCKTUNNEL1F_SUPER_NERD` | `RockTunnel1FSuperNerdText` |
| 37, 21 | `ROCKTUNNEL1F_COOLTRAINER_F1` | Stationary, facing west | `TEXT_ROCKTUNNEL1F_COOLTRAINER_F1` | `RockTunnel1FCooltrainerF1Text` |
| 22, 24 | `ROCKTUNNEL1F_COOLTRAINER_F2` | Stationary, facing south | `TEXT_ROCKTUNNEL1F_COOLTRAINER_F2` | `RockTunnel1FCooltrainerF2Text` |
| 32, 24 | `ROCKTUNNEL1F_COOLTRAINER_F3` | Stationary, facing east | `TEXT_ROCKTUNNEL1F_COOLTRAINER_F3` | `RockTunnel1FCooltrainerF3Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROCKTUNNEL1F_HIKER1` | `OPP_HIKER` 12 | Geodude 19, Machop 19, Geodude 19, Geodude 19 |
| `ROCKTUNNEL1F_HIKER2` | `OPP_HIKER` 13 | Onix 20, Onix 20, Geodude 20 |
| `ROCKTUNNEL1F_HIKER3` | `OPP_HIKER` 14 | Geodude 21, Graveler 21 |
| `ROCKTUNNEL1F_SUPER_NERD` | `OPP_POKEMANIAC` 7 | Cubone 23, Slowpoke 23 |
| `ROCKTUNNEL1F_COOLTRAINER_F1` | `OPP_JR_TRAINER_F` 17 | Bellsprout 22, Clefairy 22 |
| `ROCKTUNNEL1F_COOLTRAINER_F2` | `OPP_JR_TRAINER_F` 18 | Meowth 20, Oddish 20, Pidgey 20 |
| `ROCKTUNNEL1F_COOLTRAINER_F3` | `OPP_JR_TRAINER_F` 19 | Pidgey 19, Rattata 19, Rattata 19, Bellsprout 19 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROCKTUNNEL1F_HIKER1` | 4 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_0` | [`RockTunnel1FHiker1BattleText`](RockTunnel1F.md#rocktunnel1fhiker1battletext) | [`RockTunnel1FHiker1EndBattleText`](RockTunnel1F.md#rocktunnel1fhiker1endbattletext) | [`RockTunnel1FHiker1AfterBattleText`](RockTunnel1F.md#rocktunnel1fhiker1afterbattletext) |
| `ROCKTUNNEL1F_HIKER2` | 4 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_1` | [`RockTunnel1FHiker2BattleText`](RockTunnel1F.md#rocktunnel1fhiker2battletext) | [`RockTunnel1FHiker2EndBattleText`](RockTunnel1F.md#rocktunnel1fhiker2endbattletext) | [`RockTunnel1FHiker2AfterBattleText`](RockTunnel1F.md#rocktunnel1fhiker2afterbattletext) |
| `ROCKTUNNEL1F_HIKER3` | 3 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_2` | [`RockTunnel1FHiker3BattleText`](RockTunnel1F.md#rocktunnel1fhiker3battletext) | [`RockTunnel1FHiker3EndBattleText`](RockTunnel1F.md#rocktunnel1fhiker3endbattletext) | [`RockTunnel1FHiker3AfterBattleText`](RockTunnel1F.md#rocktunnel1fhiker3afterbattletext) |
| `ROCKTUNNEL1F_SUPER_NERD` | 3 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_3` | [`RockTunnel1FSuperNerdBattleText`](RockTunnel1F.md#rocktunnel1fsupernerdbattletext) | [`RockTunnel1FSuperNerdEndBattleText`](RockTunnel1F.md#rocktunnel1fsupernerdendbattletext) | [`RockTunnel1FSuperNerdAfterBattleText`](RockTunnel1F.md#rocktunnel1fsupernerdafterbattletext) |
| `ROCKTUNNEL1F_COOLTRAINER_F1` | 4 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_4` | [`RockTunnel1FCooltrainerF1BattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf1battletext) | [`RockTunnel1FCooltrainerF1EndBattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf1endbattletext) | [`RockTunnel1FCooltrainerF1AfterBattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf1afterbattletext) |
| `ROCKTUNNEL1F_COOLTRAINER_F2` | 4 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_5` | [`RockTunnel1FCooltrainerF2BattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf2battletext) | [`RockTunnel1FCooltrainerF2EndBattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf2endbattletext) | [`RockTunnel1FCooltrainerF2AfterBattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf2afterbattletext) |
| `ROCKTUNNEL1F_COOLTRAINER_F3` | 4 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_6` | [`RockTunnel1FCooltrainerF3BattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf3battletext) | [`RockTunnel1FCooltrainerF3EndBattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf3endbattletext) | [`RockTunnel1FCooltrainerF3AfterBattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf3afterbattletext) |

## Conditions and sequence

### `scripts/RockTunnel1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `RockTunnel1TrainerHeader0` | 30 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_0` · range 4 · opening, defeat, after battle → [`_RockTunnel1FHiker1BattleText`](RockTunnel1F.md#rocktunnel1fhiker1battletext) / [`_RockTunnel1FHiker1EndBattleText`](RockTunnel1F.md#rocktunnel1fhiker1endbattletext) / [`_RockTunnel1FHiker1AfterBattleText`](RockTunnel1F.md#rocktunnel1fhiker1afterbattletext) |
| `RockTunnel1TrainerHeader1` | 32 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_1` · range 4 · opening, defeat, after battle → [`_RockTunnel1FHiker2BattleText`](RockTunnel1F.md#rocktunnel1fhiker2battletext) / [`_RockTunnel1FHiker2EndBattleText`](RockTunnel1F.md#rocktunnel1fhiker2endbattletext) / [`_RockTunnel1FHiker2AfterBattleText`](RockTunnel1F.md#rocktunnel1fhiker2afterbattletext) |
| `RockTunnel1TrainerHeader2` | 34 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_2` · range 3 · opening, defeat, after battle → [`_RockTunnel1FHiker3BattleText`](RockTunnel1F.md#rocktunnel1fhiker3battletext) / [`_RockTunnel1FHiker3EndBattleText`](RockTunnel1F.md#rocktunnel1fhiker3endbattletext) / [`_RockTunnel1FHiker3AfterBattleText`](RockTunnel1F.md#rocktunnel1fhiker3afterbattletext) |
| `RockTunnel1TrainerHeader3` | 36 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_3` · range 3 · opening, defeat, after battle → [`_RockTunnel1FSuperNerdBattleText`](RockTunnel1F.md#rocktunnel1fsupernerdbattletext) / [`_RockTunnel1FSuperNerdEndBattleText`](RockTunnel1F.md#rocktunnel1fsupernerdendbattletext) / [`_RockTunnel1FSuperNerdAfterBattleText`](RockTunnel1F.md#rocktunnel1fsupernerdafterbattletext) |
| `RockTunnel1TrainerHeader4` | 38 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_4` · range 4 · opening, defeat, after battle → [`_RockTunnel1FCooltrainerF1BattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf1battletext) / [`_RockTunnel1FCooltrainerF1EndBattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf1endbattletext) / [`_RockTunnel1FCooltrainerF1AfterBattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf1afterbattletext) |
| `RockTunnel1TrainerHeader5` | 40 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_5` · range 4 · opening, defeat, after battle → [`_RockTunnel1FCooltrainerF2BattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf2battletext) / [`_RockTunnel1FCooltrainerF2EndBattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf2endbattletext) / [`_RockTunnel1FCooltrainerF2AfterBattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf2afterbattletext) |
| `RockTunnel1TrainerHeader6` | 42–43 | `EVENT_BEAT_ROCK_TUNNEL_1_TRAINER_6` · range 4 · opening, defeat, after battle → [`_RockTunnel1FCooltrainerF3BattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf3battletext) / [`_RockTunnel1FCooltrainerF3EndBattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf3endbattletext) / [`_RockTunnel1FCooltrainerF3AfterBattleText`](RockTunnel1F.md#rocktunnel1fcooltrainerf3afterbattletext) |

## English dialogue

### RockTunnel1FHiker1BattleText

`_RockTunnel1FHiker1BattleText` · [text/RockTunnel1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L1) · `RockTunnel1FHiker1BattleText`

~~~text
This tunnel goes
a long way, kid!
~~~

### RockTunnel1FHiker1EndBattleText

`_RockTunnel1FHiker1EndBattleText` · [text/RockTunnel1F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L6) · `RockTunnel1FHiker1EndBattleText`

~~~text
Doh!
You win!
~~~

### RockTunnel1FHiker1AfterBattleText

`_RockTunnel1FHiker1AfterBattleText` · [text/RockTunnel1F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L11) · `RockTunnel1FHiker1AfterBattleText`

~~~text
Watch for ONIX!
It can put the
squeeze on you!
~~~

### RockTunnel1FHiker2BattleText

`_RockTunnel1FHiker2BattleText` · [text/RockTunnel1F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L17) · `RockTunnel1FHiker2BattleText`

~~~text
Hmm. Maybe I'm
lost in here...
~~~

### RockTunnel1FHiker2EndBattleText

`_RockTunnel1FHiker2EndBattleText` · [text/RockTunnel1F.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L22) · `RockTunnel1FHiker2EndBattleText`

~~~text
Ease up!
What am I doing?
Which way is out?
~~~

### RockTunnel1FHiker2AfterBattleText

`_RockTunnel1FHiker2AfterBattleText` · [text/RockTunnel1F.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L28) · `RockTunnel1FHiker2AfterBattleText`

~~~text
That sleeping
POKéMON on ROUTE
12 forced me to
take this detour.
~~~

### RockTunnel1FHiker3BattleText

`_RockTunnel1FHiker3BattleText` · [text/RockTunnel1F.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L35) · `RockTunnel1FHiker3BattleText`

~~~text
Outsiders like
you need to show
me some respect!
~~~

### RockTunnel1FHiker3EndBattleText

`_RockTunnel1FHiker3EndBattleText` · [text/RockTunnel1F.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L41) · `RockTunnel1FHiker3EndBattleText`

~~~text
I give!
~~~

### RockTunnel1FHiker3AfterBattleText

`_RockTunnel1FHiker3AfterBattleText` · [text/RockTunnel1F.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L45) · `RockTunnel1FHiker3AfterBattleText`

~~~text
You're talented
enough to hike!
~~~

### RockTunnel1FSuperNerdBattleText

`_RockTunnel1FSuperNerdBattleText` · [text/RockTunnel1F.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L50) · `RockTunnel1FSuperNerdBattleText`

~~~text
POKéMON fight!
Ready, go!
~~~

### RockTunnel1FSuperNerdEndBattleText

`_RockTunnel1FSuperNerdEndBattleText` · [text/RockTunnel1F.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L55) · `RockTunnel1FSuperNerdEndBattleText`

~~~text
Game
over!
~~~

### RockTunnel1FSuperNerdAfterBattleText

`_RockTunnel1FSuperNerdAfterBattleText` · [text/RockTunnel1F.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L60) · `RockTunnel1FSuperNerdAfterBattleText`

~~~text
Oh well, I'll get
a ZUBAT as I go!
~~~

### RockTunnel1FCooltrainerF1BattleText

`_RockTunnel1FCooltrainerF1BattleText` · [text/RockTunnel1F.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L65) · `RockTunnel1FCooltrainerF1BattleText`

~~~text
Eek! Don't try
anything funny in
the dark!
~~~

### RockTunnel1FCooltrainerF1EndBattleText

`_RockTunnel1FCooltrainerF1EndBattleText` · [text/RockTunnel1F.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L71) · `RockTunnel1FCooltrainerF1EndBattleText`

~~~text
It
was too dark!
~~~

### RockTunnel1FCooltrainerF1AfterBattleText

`_RockTunnel1FCooltrainerF1AfterBattleText` · [text/RockTunnel1F.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L76) · `RockTunnel1FCooltrainerF1AfterBattleText`

~~~text
I saw a MACHOP
in this tunnel!
~~~

### RockTunnel1FCooltrainerF2BattleText

`_RockTunnel1FCooltrainerF2BattleText` · [text/RockTunnel1F.asm:81](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L81) · `RockTunnel1FCooltrainerF2BattleText`

~~~text
I came this far
for POKéMON!
~~~

### RockTunnel1FCooltrainerF2EndBattleText

`_RockTunnel1FCooltrainerF2EndBattleText` · [text/RockTunnel1F.asm:86](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L86) · `RockTunnel1FCooltrainerF2EndBattleText`

~~~text
I'm
out of POKéMON!
~~~

### RockTunnel1FCooltrainerF2AfterBattleText

`_RockTunnel1FCooltrainerF2AfterBattleText` · [text/RockTunnel1F.asm:91](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L91) · `RockTunnel1FCooltrainerF2AfterBattleText`

~~~text
You looked cute
and harmless!
~~~

### RockTunnel1FCooltrainerF3BattleText

`_RockTunnel1FCooltrainerF3BattleText` · [text/RockTunnel1F.asm:96](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L96) · `RockTunnel1FCooltrainerF3BattleText`

~~~text
You have POKéMON!
Let's start!
~~~

### RockTunnel1FCooltrainerF3EndBattleText

`_RockTunnel1FCooltrainerF3EndBattleText` · [text/RockTunnel1F.asm:101](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L101) · `RockTunnel1FCooltrainerF3EndBattleText`

~~~text
You
play hard!
~~~

### RockTunnel1FCooltrainerF3AfterBattleText

`_RockTunnel1FCooltrainerF3AfterBattleText` · [text/RockTunnel1F.asm:106](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L106) · `RockTunnel1FCooltrainerF3AfterBattleText`

~~~text
Whew! I'm all
sweaty now!
~~~

### RockTunnel1FSignText

`_RockTunnel1FSignText` · [text/RockTunnel1F.asm:111](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnel1F.asm#L111) · `RockTunnel1FSignText`

~~~text
ROCK TUNNEL
CERULEAN CITY -
LAVENDER TOWN
~~~

## Exits and connections

Sources · `data/maps/objects/RockTunnel1F.asm` and `data/maps/headers/RockTunnel1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 15, 3 | Dynamic return (`LAST_MAP`) | 2 |
| 2 | 15, 0 | Dynamic return (`LAST_MAP`) | 2 |
| 3 | 15, 33 | Dynamic return (`LAST_MAP`) | 3 |
| 4 | 15, 35 | Dynamic return (`LAST_MAP`) | 3 |
| 5 | 37, 3 | [RockTunnelB1F](RockTunnelB1F.md) | 1 |
| 6 | 5, 3 | [RockTunnelB1F](RockTunnelB1F.md) | 2 |
| 7 | 17, 11 | [RockTunnelB1F](RockTunnelB1F.md) | 3 |
| 8 | 37, 17 | [RockTunnelB1F](RockTunnelB1F.md) | 4 |
