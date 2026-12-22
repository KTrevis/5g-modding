# RockTunnelB1F

[Route 11, Diglett's Cave and the Rock Tunnel](../rock-tunnel.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 11, 13 | `ROCKTUNNELB1F_COOLTRAINER_F1` | Stationary, facing south | `TEXT_ROCKTUNNELB1F_COOLTRAINER_F1` | `RockTunnelB1FCooltrainerF1Text` |
| 6, 10 | `ROCKTUNNELB1F_HIKER1` | Stationary, facing south | `TEXT_ROCKTUNNELB1F_HIKER1` | `RockTunnelB1FHiker1Text` |
| 3, 5 | `ROCKTUNNELB1F_SUPER_NERD1` | Stationary, facing south | `TEXT_ROCKTUNNELB1F_SUPER_NERD1` | `RockTunnelB1FSuperNerd1Text` |
| 20, 21 | `ROCKTUNNELB1F_SUPER_NERD2` | Stationary, facing east | `TEXT_ROCKTUNNELB1F_SUPER_NERD2` | `RockTunnelB1FSuperNerd2Text` |
| 30, 10 | `ROCKTUNNELB1F_HIKER2` | Stationary, facing south | `TEXT_ROCKTUNNELB1F_HIKER2` | `RockTunnelB1FHiker2Text` |
| 14, 28 | `ROCKTUNNELB1F_COOLTRAINER_F2` | Stationary, facing east | `TEXT_ROCKTUNNELB1F_COOLTRAINER_F2` | `RockTunnelB1FCooltrainerF2Text` |
| 33, 5 | `ROCKTUNNELB1F_HIKER3` | Stationary, facing east | `TEXT_ROCKTUNNELB1F_HIKER3` | `RockTunnelB1FHiker3Text` |
| 26, 30 | `ROCKTUNNELB1F_SUPER_NERD3` | Stationary, facing south | `TEXT_ROCKTUNNELB1F_SUPER_NERD3` | `RockTunnelB1FSuperNerd3Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROCKTUNNELB1F_COOLTRAINER_F1` | `OPP_JR_TRAINER_F` 9 | Jigglypuff 21, Pidgey 21, Meowth 21 |
| `ROCKTUNNELB1F_HIKER1` | `OPP_HIKER` 9 | Geodude 21, Geodude 21, Graveler 21 |
| `ROCKTUNNELB1F_SUPER_NERD1` | `OPP_POKEMANIAC` 3 | Slowpoke 20, Slowpoke 20, Slowpoke 20 |
| `ROCKTUNNELB1F_SUPER_NERD2` | `OPP_POKEMANIAC` 4 | Charmander 22, Cubone 22 |
| `ROCKTUNNELB1F_HIKER2` | `OPP_HIKER` 10 | Geodude 25 |
| `ROCKTUNNELB1F_COOLTRAINER_F2` | `OPP_JR_TRAINER_F` 10 | Oddish 22, Bulbasaur 22 |
| `ROCKTUNNELB1F_HIKER3` | `OPP_HIKER` 11 | Machop 20, Onix 20 |
| `ROCKTUNNELB1F_SUPER_NERD3` | `OPP_POKEMANIAC` 5 | Slowpoke 25 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROCKTUNNELB1F_COOLTRAINER_F1` | 4 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_0` | [`RockTunnelB1FCooltrainerF1BattleText`](RockTunnelB1F.md#rocktunnelb1fcooltrainerf1battletext) | [`RockTunnelB1FCooltrainerF1EndBattleText`](RockTunnelB1F.md#rocktunnelb1fcooltrainerf1endbattletext) | [`RockTunnelB1FCooltrainerF1AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fcooltrainerf1afterbattletext) |
| `ROCKTUNNELB1F_HIKER1` | 3 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_1` | [`RockTunnelB1FHiker1BattleText`](RockTunnelB1F.md#rocktunnelb1fhiker1battletext) | [`RockTunnelB1FHiker1EndBattleText`](RockTunnelB1F.md#rocktunnelb1fhiker1endbattletext) | [`RockTunnelB1FHiker1AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fhiker1afterbattletext) |
| `ROCKTUNNELB1F_SUPER_NERD1` | 3 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_2` | [`RockTunnelB1FSuperNerd1BattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd1battletext) | [`RockTunnelB1FSuperNerd1EndBattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd1endbattletext) | [`RockTunnelB1FSuperNerd1AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd1afterbattletext) |
| `ROCKTUNNELB1F_SUPER_NERD2` | 4 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_3` | [`RockTunnelB1FSuperNerd2BattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd2battletext) | [`RockTunnelB1FSuperNerd2EndBattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd2endbattletext) | [`RockTunnelB1FSuperNerd2AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd2afterbattletext) |
| `ROCKTUNNELB1F_HIKER2` | 3 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_4` | [`RockTunnelB1FHiker2BattleText`](RockTunnelB1F.md#rocktunnelb1fhiker2battletext) | [`RockTunnelB1FHiker2EndBattleText`](RockTunnelB1F.md#rocktunnelb1fhiker2endbattletext) | [`RockTunnelB1FHiker2AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fhiker2afterbattletext) |
| `ROCKTUNNELB1F_COOLTRAINER_F2` | 4 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_5` | [`RockTunnelB1FCooltrainerF2BattleText`](RockTunnelB1F.md#rocktunnelb1fcooltrainerf2battletext) | [`RockTunnelB1FCooltrainerF2EndBattleText`](RockTunnelB1F.md#rocktunnelb1fcooltrainerf2endbattletext) | [`RockTunnelB1FCooltrainerF2AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fcooltrainerf2afterbattletext) |
| `ROCKTUNNELB1F_HIKER3` | 3 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_6` | [`RockTunnelB1FHiker3BattleText`](RockTunnelB1F.md#rocktunnelb1fhiker3battletext) | [`RockTunnelB1FHiker3EndBattleText`](RockTunnelB1F.md#rocktunnelb1fhiker3endbattletext) | [`RockTunnelB1FHiker3AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fhiker3afterbattletext) |
| `ROCKTUNNELB1F_SUPER_NERD3` | 3 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_7` | [`RockTunnelB1FSuperNerd3BattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd3battletext) | [`RockTunnelB1FSuperNerd3EndBattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd3endbattletext) | [`RockTunnelB1FSuperNerd3AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd3afterbattletext) |

## Conditions and sequence

### `scripts/RockTunnelB1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `RockTunnel2TrainerHeader0` | 30 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_0` · range 4 · opening, defeat, after battle → [`_RockTunnelB1FCooltrainerF1BattleText`](RockTunnelB1F.md#rocktunnelb1fcooltrainerf1battletext) / [`_RockTunnelB1FCooltrainerF1EndBattleText`](RockTunnelB1F.md#rocktunnelb1fcooltrainerf1endbattletext) / [`_RockTunnelB1FCooltrainerF1AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fcooltrainerf1afterbattletext) |
| `RockTunnel2TrainerHeader1` | 32 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_1` · range 3 · opening, defeat, after battle → [`_RockTunnelB1FHiker1BattleText`](RockTunnelB1F.md#rocktunnelb1fhiker1battletext) / [`_RockTunnelB1FHiker1EndBattleText`](RockTunnelB1F.md#rocktunnelb1fhiker1endbattletext) / [`_RockTunnelB1FHiker1AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fhiker1afterbattletext) |
| `RockTunnel2TrainerHeader2` | 34 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_2` · range 3 · opening, defeat, after battle → [`_RockTunnelB1FSuperNerd1BattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd1battletext) / [`_RockTunnelB1FSuperNerd1EndBattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd1endbattletext) / [`_RockTunnelB1FSuperNerd1AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd1afterbattletext) |
| `RockTunnel2TrainerHeader3` | 36 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_3` · range 4 · opening, defeat, after battle → [`_RockTunnelB1FSuperNerd2BattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd2battletext) / [`_RockTunnelB1FSuperNerd2EndBattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd2endbattletext) / [`_RockTunnelB1FSuperNerd2AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd2afterbattletext) |
| `RockTunnel2TrainerHeader4` | 38 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_4` · range 3 · opening, defeat, after battle → [`_RockTunnelB1FHiker2BattleText`](RockTunnelB1F.md#rocktunnelb1fhiker2battletext) / [`_RockTunnelB1FHiker2EndBattleText`](RockTunnelB1F.md#rocktunnelb1fhiker2endbattletext) / [`_RockTunnelB1FHiker2AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fhiker2afterbattletext) |
| `RockTunnel2TrainerHeader5` | 40 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_5` · range 4 · opening, defeat, after battle → [`_RockTunnelB1FCooltrainerF2BattleText`](RockTunnelB1F.md#rocktunnelb1fcooltrainerf2battletext) / [`_RockTunnelB1FCooltrainerF2EndBattleText`](RockTunnelB1F.md#rocktunnelb1fcooltrainerf2endbattletext) / [`_RockTunnelB1FCooltrainerF2AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fcooltrainerf2afterbattletext) |
| `RockTunnel2TrainerHeader6` | 42 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_6` · range 3 · opening, defeat, after battle → [`_RockTunnelB1FHiker3BattleText`](RockTunnelB1F.md#rocktunnelb1fhiker3battletext) / [`_RockTunnelB1FHiker3EndBattleText`](RockTunnelB1F.md#rocktunnelb1fhiker3endbattletext) / [`_RockTunnelB1FHiker3AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fhiker3afterbattletext) |
| `RockTunnel2TrainerHeader7` | 44–45 | `EVENT_BEAT_ROCK_TUNNEL_2_TRAINER_7` · range 3 · opening, defeat, after battle → [`_RockTunnelB1FSuperNerd3BattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd3battletext) / [`_RockTunnelB1FSuperNerd3EndBattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd3endbattletext) / [`_RockTunnelB1FSuperNerd3AfterBattleText`](RockTunnelB1F.md#rocktunnelb1fsupernerd3afterbattletext) |

## English dialogue

### RockTunnelB1FCooltrainerF1BattleText

`_RockTunnelB1FCooltrainerF1BattleText` · [text/RockTunnelB1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L1) · `RockTunnelB1FCooltrainerF1BattleText`

~~~text
Hikers leave twigs
as trail markers.
~~~

### RockTunnelB1FCooltrainerF1EndBattleText

`_RockTunnelB1FCooltrainerF1EndBattleText` · [text/RockTunnelB1F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L6) · `RockTunnelB1FCooltrainerF1EndBattleText`

~~~text
Ohhh!
I did my best!
~~~

### RockTunnelB1FCooltrainerF1AfterBattleText

`_RockTunnelB1FCooltrainerF1AfterBattleText` · [text/RockTunnelB1F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L11) · `RockTunnelB1FCooltrainerF1AfterBattleText`

~~~text
I want to go
home!
~~~

### RockTunnelB1FHiker1BattleText

`_RockTunnelB1FHiker1BattleText` · [text/RockTunnelB1F.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L16) · `RockTunnelB1FHiker1BattleText`

~~~text
Hahaha! Can you
beat my power?
~~~

### RockTunnelB1FHiker1EndBattleText

`_RockTunnelB1FHiker1EndBattleText` · [text/RockTunnelB1F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L21) · `RockTunnelB1FHiker1EndBattleText`

~~~text
Oops!
Out-muscled!
~~~

### RockTunnelB1FHiker1AfterBattleText

`_RockTunnelB1FHiker1AfterBattleText` · [text/RockTunnelB1F.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L26) · `RockTunnelB1FHiker1AfterBattleText`

~~~text
I go for power
because I hate
thinking!
~~~

### RockTunnelB1FSuperNerd1BattleText

`_RockTunnelB1FSuperNerd1BattleText` · [text/RockTunnelB1F.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L32) · `RockTunnelB1FSuperNerd1BattleText`

~~~text
You have a
POKéDEX?
I want one too!
~~~

### RockTunnelB1FSuperNerd1EndBattleText

`_RockTunnelB1FSuperNerd1EndBattleText` · [text/RockTunnelB1F.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L38) · `RockTunnelB1FSuperNerd1EndBattleText`

~~~text
Shoot!
I'm so jealous!
~~~

### RockTunnelB1FSuperNerd1AfterBattleText

`_RockTunnelB1FSuperNerd1AfterBattleText` · [text/RockTunnelB1F.asm:43](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L43) · `RockTunnelB1FSuperNerd1AfterBattleText`

~~~text
When you finish
your POKéDEX, can
I have it?
~~~

### RockTunnelB1FSuperNerd2BattleText

`_RockTunnelB1FSuperNerd2BattleText` · [text/RockTunnelB1F.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L49) · `RockTunnelB1FSuperNerd2BattleText`

~~~text
Do you know about
costume players?
~~~

### RockTunnelB1FSuperNerd2EndBattleText

`_RockTunnelB1FSuperNerd2EndBattleText` · [text/RockTunnelB1F.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L54) · `RockTunnelB1FSuperNerd2EndBattleText`

~~~text
Well,
that's that.
~~~

### RockTunnelB1FSuperNerd2AfterBattleText

`_RockTunnelB1FSuperNerd2AfterBattleText` · [text/RockTunnelB1F.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L59) · `RockTunnelB1FSuperNerd2AfterBattleText`

~~~text
Costume players
dress up as
POKéMON for fun.
~~~

### RockTunnelB1FHiker2BattleText

`_RockTunnelB1FHiker2BattleText` · [text/RockTunnelB1F.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L65) · `RockTunnelB1FHiker2BattleText`

~~~text
My POKéMON
techniques will
leave you crying!
~~~

### RockTunnelB1FHiker2EndBattleText

`_RockTunnelB1FHiker2EndBattleText` · [text/RockTunnelB1F.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L71) · `RockTunnelB1FHiker2EndBattleText`

~~~text
I give!
You're a better
technician!
~~~

### RockTunnelB1FHiker2AfterBattleText

`_RockTunnelB1FHiker2AfterBattleText` · [text/RockTunnelB1F.asm:77](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L77) · `RockTunnelB1FHiker2AfterBattleText`

~~~text
In mountains,
you'll often find
rock-type POKéMON.
~~~

### RockTunnelB1FCooltrainerF2BattleText

`_RockTunnelB1FCooltrainerF2BattleText` · [text/RockTunnelB1F.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L83) · `RockTunnelB1FCooltrainerF2BattleText`

~~~text
I don't often
come here, but I
will fight you.
~~~

### RockTunnelB1FCooltrainerF2EndBattleText

`_RockTunnelB1FCooltrainerF2EndBattleText` · [text/RockTunnelB1F.asm:89](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L89) · `RockTunnelB1FCooltrainerF2EndBattleText`

~~~text
Oh!
I lost!
~~~

### RockTunnelB1FCooltrainerF2AfterBattleText

`_RockTunnelB1FCooltrainerF2AfterBattleText` · [text/RockTunnelB1F.asm:94](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L94) · `RockTunnelB1FCooltrainerF2AfterBattleText`

~~~text
I like tiny
POKéMON, big ones
are too scary!
~~~

### RockTunnelB1FHiker3BattleText

`_RockTunnelB1FHiker3BattleText` · [text/RockTunnelB1F.asm:100](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L100) · `RockTunnelB1FHiker3BattleText`

~~~text
Hit me with your
best shot!
~~~

### RockTunnelB1FHiker3EndBattleText

`_RockTunnelB1FHiker3EndBattleText` · [text/RockTunnelB1F.asm:105](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F.asm#L105) · `RockTunnelB1FHiker3EndBattleText`

~~~text
Fired
away!
~~~

### RockTunnelB1FHiker3AfterBattleText

`_RockTunnelB1FHiker3AfterBattleText` · [text/RockTunnelB1F_2.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F_2.asm#L1) · `RockTunnelB1FHiker3AfterBattleText`

~~~text
I'll raise my
POKéMON to beat
yours, kid!
~~~

### RockTunnelB1FSuperNerd3BattleText

`_RockTunnelB1FSuperNerd3BattleText` · [text/RockTunnelB1F_2.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F_2.asm#L7) · `RockTunnelB1FSuperNerd3BattleText`

~~~text
I draw POKéMON
when I'm home.
~~~

### RockTunnelB1FSuperNerd3EndBattleText

`_RockTunnelB1FSuperNerd3EndBattleText` · [text/RockTunnelB1F_2.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F_2.asm#L12) · `RockTunnelB1FSuperNerd3EndBattleText`

~~~text
Whew!
I'm exhausted!
~~~

### RockTunnelB1FSuperNerd3AfterBattleText

`_RockTunnelB1FSuperNerd3AfterBattleText` · [text/RockTunnelB1F_2.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelB1F_2.asm#L17) · `RockTunnelB1FSuperNerd3AfterBattleText`

~~~text
I'm an artist,
not a fighter.
~~~

## Exits and connections

Sources · `data/maps/objects/RockTunnelB1F.asm` and `data/maps/headers/RockTunnelB1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 33, 25 | [RockTunnel1F](RockTunnel1F.md) | 5 |
| 2 | 27, 3 | [RockTunnel1F](RockTunnel1F.md) | 6 |
| 3 | 23, 11 | [RockTunnel1F](RockTunnel1F.md) | 7 |
| 4 | 3, 3 | [RockTunnel1F](RockTunnel1F.md) | 8 |
