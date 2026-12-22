# Route11

[Route 11, Diglett's Cave and the Rock Tunnel](../rock-tunnel.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 1, 5 | Scenery | — | `TEXT_ROUTE11_DIGLETTSCAVE_SIGN` | [`Route11DiglettsCaveSignText`](Route11.md#route11diglettscavesigntext) |
| 10, 14 | `ROUTE11_GAMBLER1` | Stationary, facing south | `TEXT_ROUTE11_GAMBLER1` | `Route11Gambler1Text` |
| 26, 9 | `ROUTE11_GAMBLER2` | Stationary, facing south | `TEXT_ROUTE11_GAMBLER2` | `Route11Gambler2Text` |
| 13, 5 | `ROUTE11_YOUNGSTER1` | Stationary, facing west | `TEXT_ROUTE11_YOUNGSTER1` | `Route11Youngster1Text` |
| 36, 11 | `ROUTE11_SUPER_NERD1` | Stationary, facing south | `TEXT_ROUTE11_SUPER_NERD1` | `Route11SuperNerd1Text` |
| 22, 4 | `ROUTE11_YOUNGSTER2` | Stationary, facing north | `TEXT_ROUTE11_YOUNGSTER2` | `Route11Youngster2Text` |
| 45, 7 | `ROUTE11_GAMBLER3` | Stationary, facing south | `TEXT_ROUTE11_GAMBLER3` | `Route11Gambler3Text` |
| 33, 3 | `ROUTE11_GAMBLER4` | Stationary, facing north | `TEXT_ROUTE11_GAMBLER4` | `Route11Gambler4Text` |
| 43, 5 | `ROUTE11_YOUNGSTER3` | Stationary, facing east | `TEXT_ROUTE11_YOUNGSTER3` | `Route11Youngster3Text` |
| 45, 16 | `ROUTE11_SUPER_NERD2` | Stationary, facing west | `TEXT_ROUTE11_SUPER_NERD2` | `Route11SuperNerd2Text` |
| 22, 12 | `ROUTE11_YOUNGSTER4` | Stationary, facing north | `TEXT_ROUTE11_YOUNGSTER4` | `Route11Youngster4Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE11_GAMBLER1` | `OPP_GAMBLER` 1 | Poliwag 18, Horsea 18 |
| `ROUTE11_GAMBLER2` | `OPP_GAMBLER` 2 | Bellsprout 18, Oddish 18 |
| `ROUTE11_YOUNGSTER1` | `OPP_YOUNGSTER` 9 | Ekans 21 |
| `ROUTE11_SUPER_NERD1` | `OPP_ENGINEER` 2 | Magnemite 21 |
| `ROUTE11_YOUNGSTER2` | `OPP_YOUNGSTER` 10 | Sandshrew 19, Zubat 19 |
| `ROUTE11_GAMBLER3` | `OPP_GAMBLER` 3 | Voltorb 18, Magnemite 18 |
| `ROUTE11_GAMBLER4` | `OPP_GAMBLER` 4 | Growlithe 18, Vulpix 18 |
| `ROUTE11_YOUNGSTER3` | `OPP_YOUNGSTER` 11 | Rattata 17, Rattata 17, Raticate 17 |
| `ROUTE11_SUPER_NERD2` | `OPP_ENGINEER` 3 | Magnemite 18, Magnemite 18, Magneton 18 |
| `ROUTE11_YOUNGSTER4` | `OPP_YOUNGSTER` 12 | Nidoran M 18, Nidorino 18 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE11_GAMBLER1` | 3 | `EVENT_BEAT_ROUTE_11_TRAINER_0` | [`Route11Gambler1BattleText`](Route11.md#route11gambler1battletext) | [`Route11Gambler1EndBattleText`](Route11.md#route11gambler1endbattletext) | [`Route11Gambler1AfterBattleText`](Route11.md#route11gambler1afterbattletext) |
| `ROUTE11_GAMBLER2` | 2 | `EVENT_BEAT_ROUTE_11_TRAINER_1` | [`Route11Gambler2BattleText`](Route11.md#route11gambler2battletext) | [`Route11Gambler2EndBattleText`](Route11.md#route11gambler2endbattletext) | [`Route11Gambler2AfterBattleText`](Route11.md#route11gambler2afterbattletext) |
| `ROUTE11_YOUNGSTER1` | 3 | `EVENT_BEAT_ROUTE_11_TRAINER_2` | [`Route11Youngster1BattleText`](Route11.md#route11youngster1battletext) | [`Route11Youngster1EndBattleText`](Route11.md#route11youngster1endbattletext) | [`Route11Youngster1AfterBattleText`](Route11.md#route11youngster1afterbattletext) |
| `ROUTE11_SUPER_NERD1` | 3 | `EVENT_BEAT_ROUTE_11_TRAINER_3` | [`Route11SuperNerd1BattleText`](Route11.md#route11supernerd1battletext) | [`Route11SuperNerd1EndBattleText`](Route11.md#route11supernerd1endbattletext) | [`Route11SuperNerd1AfterBattleText`](Route11.md#route11supernerd1afterbattletext) |
| `ROUTE11_YOUNGSTER2` | 4 | `EVENT_BEAT_ROUTE_11_TRAINER_4` | [`Route11Youngster2BattleText`](Route11.md#route11youngster2battletext) | [`Route11Youngster2EndBattleText`](Route11.md#route11youngster2endbattletext) | [`Route11Youngster2AfterBattleText`](Route11.md#route11youngster2afterbattletext5) |
| `ROUTE11_GAMBLER3` | 3 | `EVENT_BEAT_ROUTE_11_TRAINER_5` | [`Route11Gambler3BattleText`](Route11.md#route11gambler3battletext) | [`Route11Gambler3EndBattleText`](Route11.md#route11gambler3endbattletext) | [`Route11Gambler3AfterBattleText`](Route11.md#route11gambler3afterbattletext) |
| `ROUTE11_GAMBLER4` | 3 | `EVENT_BEAT_ROUTE_11_TRAINER_6` | [`Route11Gambler4BattleText`](Route11.md#route11gambler4battletext) | [`Route11Gambler4EndBattleText`](Route11.md#route11gambler4endbattletext) | [`Route11Gambler4AfterBattleText`](Route11.md#route11gambler4afterbattletext) |
| `ROUTE11_YOUNGSTER3` | 4 | `EVENT_BEAT_ROUTE_11_TRAINER_7` | [`Route11Youngster3BattleText`](Route11.md#route11youngster3battletext) | [`Route11Youngster3EndBattleText`](Route11.md#route11youngster3endbattletext) | [`Route11Youngster3AfterBattleText`](Route11.md#route11youngster3afterbattletext) |
| `ROUTE11_SUPER_NERD2` | 3 | `EVENT_BEAT_ROUTE_11_TRAINER_8` | [`Route11SuperNerd2BattleText`](Route11.md#route11supernerd2battletext) | [`Route11SuperNerd2EndBattleText`](Route11.md#route11supernerd2endbattletext) | [`Route11SuperNerd2AfterBattleText`](Route11.md#route11supernerd2afterbattletext) |
| `ROUTE11_YOUNGSTER4` | 4 | `EVENT_BEAT_ROUTE_11_TRAINER_9` | [`Route11Youngster4BattleText`](Route11.md#route11youngster4battletext) | [`Route11Youngster4EndBattleText`](Route11.md#route11youngster4endbattletext) | [`Route11Youngster4AfterBattleText`](Route11.md#route11youngster4afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 48, 5 | `HiddenItems` | `ESCAPE_ROPE` |

## Conditions and sequence

### `scripts/Route11.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route11TrainerHeader0` | 33 | `EVENT_BEAT_ROUTE_11_TRAINER_0` · range 3 · opening, defeat, after battle → [`_Route11Gambler1BattleText`](Route11.md#route11gambler1battletext) / [`_Route11Gambler1EndBattleText`](Route11.md#route11gambler1endbattletext) / [`_Route11Gambler1AfterBattleText`](Route11.md#route11gambler1afterbattletext) |
| `Route11TrainerHeader1` | 35 | `EVENT_BEAT_ROUTE_11_TRAINER_1` · range 2 · opening, defeat, after battle → [`_Route11Gambler2BattleText`](Route11.md#route11gambler2battletext) / [`_Route11Gambler2EndBattleText`](Route11.md#route11gambler2endbattletext) / [`_Route11Gambler2AfterBattleText`](Route11.md#route11gambler2afterbattletext) |
| `Route11TrainerHeader2` | 37 | `EVENT_BEAT_ROUTE_11_TRAINER_2` · range 3 · opening, defeat, after battle → [`_Route11Youngster1BattleText`](Route11.md#route11youngster1battletext) / [`_Route11Youngster1EndBattleText`](Route11.md#route11youngster1endbattletext) / [`_Route11Youngster1AfterBattleText`](Route11.md#route11youngster1afterbattletext) |
| `Route11TrainerHeader3` | 39 | `EVENT_BEAT_ROUTE_11_TRAINER_3` · range 3 · opening, defeat, after battle → [`_Route11SuperNerd1BattleText`](Route11.md#route11supernerd1battletext) / [`_Route11SuperNerd1EndBattleText`](Route11.md#route11supernerd1endbattletext) / [`_Route11SuperNerd1AfterBattleText`](Route11.md#route11supernerd1afterbattletext) |
| `Route11TrainerHeader4` | 41 | `EVENT_BEAT_ROUTE_11_TRAINER_4` · range 4 · opening, defeat, after battle → [`_Route11Youngster2BattleText`](Route11.md#route11youngster2battletext) / [`_Route11Youngster2EndBattleText`](Route11.md#route11youngster2endbattletext) / [`_Route11Youngster2AfterBattleText5`](Route11.md#route11youngster2afterbattletext5) |
| `Route11TrainerHeader5` | 43 | `EVENT_BEAT_ROUTE_11_TRAINER_5` · range 3 · opening, defeat, after battle → [`_Route11Gambler3BattleText`](Route11.md#route11gambler3battletext) / [`_Route11Gambler3EndBattleText`](Route11.md#route11gambler3endbattletext) / [`_Route11Gambler3AfterBattleText`](Route11.md#route11gambler3afterbattletext) |
| `Route11TrainerHeader6` | 45 | `EVENT_BEAT_ROUTE_11_TRAINER_6` · range 3 · opening, defeat, after battle → [`_Route11Gambler4BattleText`](Route11.md#route11gambler4battletext) / [`_Route11Gambler4EndBattleText`](Route11.md#route11gambler4endbattletext) / [`_Route11Gambler4AfterBattleText`](Route11.md#route11gambler4afterbattletext) |
| `Route11TrainerHeader7` | 47 | `EVENT_BEAT_ROUTE_11_TRAINER_7` · range 4 · opening, defeat, after battle → [`_Route11Youngster3BattleText`](Route11.md#route11youngster3battletext) / [`_Route11Youngster3EndBattleText`](Route11.md#route11youngster3endbattletext) / [`_Route11Youngster3AfterBattleText`](Route11.md#route11youngster3afterbattletext) |
| `Route11TrainerHeader8` | 49 | `EVENT_BEAT_ROUTE_11_TRAINER_8` · range 3 · opening, defeat, after battle → [`_Route11SuperNerd2BattleText`](Route11.md#route11supernerd2battletext) / [`_Route11SuperNerd2EndBattleText`](Route11.md#route11supernerd2endbattletext) / [`_Route11SuperNerd2AfterBattleText`](Route11.md#route11supernerd2afterbattletext) |
| `Route11TrainerHeader9` | 51–52 | `EVENT_BEAT_ROUTE_11_TRAINER_9` · range 4 · opening, defeat, after battle → [`_Route11Youngster4BattleText`](Route11.md#route11youngster4battletext) / [`_Route11Youngster4EndBattleText`](Route11.md#route11youngster4endbattletext) / [`_Route11Youngster4AfterBattleText`](Route11.md#route11youngster4afterbattletext) |

## English dialogue

### Route11Gambler1BattleText

`_Route11Gambler1BattleText` · [text/Route11.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L1) · `Route11Gambler1BattleText`

~~~text
Win, lose or draw!
~~~

### Route11Gambler1EndBattleText

`_Route11Gambler1EndBattleText` · [text/Route11.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L5) · `Route11Gambler1EndBattleText`

~~~text
Atcha!
Didn't go my way!
~~~

### Route11Gambler1AfterBattleText

`_Route11Gambler1AfterBattleText` · [text/Route11.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L10) · `Route11Gambler1AfterBattleText`

~~~text
POKéMON is life!
And to live is to
gamble!
~~~

### Route11Gambler2BattleText

`_Route11Gambler2BattleText` · [text/Route11.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L16) · `Route11Gambler2BattleText`

~~~text
Competition! I
can't get enough!
~~~

### Route11Gambler2EndBattleText

`_Route11Gambler2EndBattleText` · [text/Route11.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L21) · `Route11Gambler2EndBattleText`

~~~text
I had
a chance!
~~~

### Route11Gambler2AfterBattleText

`_Route11Gambler2AfterBattleText` · [text/Route11.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L26) · `Route11Gambler2AfterBattleText`

~~~text
You can't be a
coward in the
world of POKéMON!
~~~

### Route11Youngster1BattleText

`_Route11Youngster1BattleText` · [text/Route11.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L32) · `Route11Youngster1BattleText`

~~~text
Let's go, but
don't cheat!
~~~

### Route11Youngster1EndBattleText

`_Route11Youngster1EndBattleText` · [text/Route11.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L37) · `Route11Youngster1EndBattleText`

~~~text
Huh?
That's not right!
~~~

### Route11Youngster1AfterBattleText

`_Route11Youngster1AfterBattleText` · [text/Route11.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L42) · `Route11Youngster1AfterBattleText`

~~~text
I did my best! I
have no regrets!
~~~

### Route11SuperNerd1BattleText

`_Route11SuperNerd1BattleText` · [text/Route11.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L47) · `Route11SuperNerd1BattleText`

~~~text
Careful!
I'm laying down
some cables!
~~~

### Route11SuperNerd1EndBattleText

`_Route11SuperNerd1EndBattleText` · [text/Route11.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L53) · `Route11SuperNerd1EndBattleText`

~~~text
That
was electric!
~~~

### Route11SuperNerd1AfterBattleText

`_Route11SuperNerd1AfterBattleText` · [text/Route11.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L58) · `Route11SuperNerd1AfterBattleText`

~~~text
Spread the word
to save energy!
~~~

### Route11Youngster2BattleText

`_Route11Youngster2BattleText` · [text/Route11.asm:63](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L63) · `Route11Youngster2BattleText`

~~~text
I just became a
trainer! But, I
think I can win!
~~~

### Route11Youngster2EndBattleText

`_Route11Youngster2EndBattleText` · [text/Route11.asm:69](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L69) · `Route11Youngster2EndBattleText`

~~~text
My
POKéMON couldn't!
~~~

### Route11Youngster2AfterBattleText5

`_Route11Youngster2AfterBattleText5` · [text/Route11.asm:74](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L74) · `Route11Youngster2AfterBattleText`

~~~text
What do you want?
Leave me alone!
~~~

### Route11Gambler3BattleText

`_Route11Gambler3BattleText` · [text/Route11.asm:79](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L79) · `Route11Gambler3BattleText`

~~~text
Fwahaha! I have
never lost!
~~~

### Route11Gambler3EndBattleText

`_Route11Gambler3EndBattleText` · [text/Route11.asm:84](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L84) · `Route11Gambler3EndBattleText`

~~~text
My
first loss!
~~~

### Route11Gambler3AfterBattleText

`_Route11Gambler3AfterBattleText` · [text/Route11.asm:89](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L89) · `Route11Gambler3AfterBattleText`

~~~text
Luck of the draw!
Just luck!
~~~

### Route11Gambler4BattleText

`_Route11Gambler4BattleText` · [text/Route11.asm:94](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L94) · `Route11Gambler4BattleText`

~~~text
I have never won
before...
~~~

### Route11Gambler4EndBattleText

`_Route11Gambler4EndBattleText` · [text/Route11.asm:99](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L99) · `Route11Gambler4EndBattleText`

~~~text
I saw
this coming...
~~~

### Route11Gambler4AfterBattleText

`_Route11Gambler4AfterBattleText` · [text/Route11.asm:104](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L104) · `Route11Gambler4AfterBattleText`

~~~text
It's just luck.
Luck of the draw.
~~~

### Route11Youngster3BattleText

`_Route11Youngster3BattleText` · [text/Route11.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L109) · `Route11Youngster3BattleText`

~~~text
I'm the best in
my class!
~~~

### Route11Youngster3EndBattleText

`_Route11Youngster3EndBattleText` · [text/Route11.asm:114](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L114) · `Route11Youngster3EndBattleText`

~~~text
Darn!
I need to make my
POKéMON stronger!
~~~

### Route11Youngster3AfterBattleText

`_Route11Youngster3AfterBattleText` · [text/Route11.asm:120](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L120) · `Route11Youngster3AfterBattleText`

~~~text
There's a fat
POKéMON that
comes down from
the mountains.

It's strong if
you can get it.
~~~

### Route11SuperNerd2BattleText

`_Route11SuperNerd2BattleText` · [text/Route11.asm:130](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11.asm#L130) · `Route11SuperNerd2BattleText`

~~~text
Watch out for
live wires!
~~~

### Route11SuperNerd2EndBattleText

`_Route11SuperNerd2EndBattleText` · [text/Route11_2.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11_2.asm#L1) · `Route11SuperNerd2EndBattleText`

~~~text
Whoa!
You spark plug!
~~~

### Route11SuperNerd2AfterBattleText

`_Route11SuperNerd2AfterBattleText` · [text/Route11_2.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11_2.asm#L6) · `Route11SuperNerd2AfterBattleText`

~~~text
Well, better get
back to work.
~~~

### Route11Youngster4BattleText

`_Route11Youngster4BattleText` · [text/Route11_2.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11_2.asm#L11) · `Route11Youngster4BattleText`

~~~text
My POKéMON should
be ready by now!
~~~

### Route11Youngster4EndBattleText

`_Route11Youngster4EndBattleText` · [text/Route11_2.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11_2.asm#L16) · `Route11Youngster4EndBattleText`

~~~text
Too
much, too young!
~~~

### Route11Youngster4AfterBattleText

`_Route11Youngster4AfterBattleText` · [text/Route11_2.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11_2.asm#L21) · `Route11Youngster4AfterBattleText`

~~~text
I better go find
stronger ones!
~~~

### Route11DiglettsCaveSignText

`_Route11DiglettsCaveSignText` · [text/Route11_2.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11_2.asm#L26) · `Route11DiglettsCaveSignText`

~~~text
DIGLETT's CAVE
~~~

## Exits and connections

Sources · `data/maps/objects/Route11.asm` and `data/maps/headers/Route11.asm`

West → [VermilionCity](VermilionCity.md) · East → [Route12](Route12.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 49, 8 | [Route11Gate1F](Route11Gate1F.md) | 1 |
| 2 | 49, 9 | [Route11Gate1F](Route11Gate1F.md) | 2 |
| 3 | 58, 8 | [Route11Gate1F](Route11Gate1F.md) | 3 |
| 4 | 58, 9 | [Route11Gate1F](Route11Gate1F.md) | 4 |
| 5 | 4, 5 | [DiglettsCaveRoute11](DiglettsCaveRoute11.md) | 1 |
