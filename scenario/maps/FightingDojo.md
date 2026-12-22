# FightingDojo

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 3 | `FIGHTINGDOJO_KARATE_MASTER` | Stationary, facing south | `TEXT_FIGHTINGDOJO_KARATE_MASTER` | [`FightingDojoKarateMasterText`](FightingDojo.md#fightingdojokaratemastertext) |
| 3, 4 | `FIGHTINGDOJO_BLACKBELT1` | Stationary, facing east | `TEXT_FIGHTINGDOJO_BLACKBELT1` | `FightingDojoBlackbelt1Text` |
| 3, 6 | `FIGHTINGDOJO_BLACKBELT2` | Stationary, facing east | `TEXT_FIGHTINGDOJO_BLACKBELT2` | `FightingDojoBlackbelt2Text` |
| 5, 5 | `FIGHTINGDOJO_BLACKBELT3` | Stationary, facing west | `TEXT_FIGHTINGDOJO_BLACKBELT3` | `FightingDojoBlackbelt3Text` |
| 5, 7 | `FIGHTINGDOJO_BLACKBELT4` | Stationary, facing west | `TEXT_FIGHTINGDOJO_BLACKBELT4` | `FightingDojoBlackbelt4Text` |
| 4, 1 | `FIGHTINGDOJO_HITMONLEE_POKE_BALL` · initially visible (`TOGGLE_FIGHTING_DOJO_GIFT_1`) | Stationary, any direction | `TEXT_FIGHTINGDOJO_HITMONLEE_POKE_BALL` | [`FightingDojoHitmonleePokeBallText`](FightingDojo.md#fightingdojohitmonleepokeballtext) |
| 5, 1 | `FIGHTINGDOJO_HITMONCHAN_POKE_BALL` · initially visible (`TOGGLE_FIGHTING_DOJO_GIFT_2`) | Stationary, any direction | `TEXT_FIGHTINGDOJO_HITMONCHAN_POKE_BALL` | [`FightingDojoHitmonchanPokeBallText`](FightingDojo.md#fightingdojohitmonchanpokeballtext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `FIGHTINGDOJO_KARATE_MASTER` | `OPP_BLACKBELT` 1 | Hitmonlee 37, Hitmonchan 37 |
| `FIGHTINGDOJO_BLACKBELT1` | `OPP_BLACKBELT` 2 | Mankey 31, Mankey 31, Primeape 31 |
| `FIGHTINGDOJO_BLACKBELT2` | `OPP_BLACKBELT` 3 | Machop 32, Machoke 32 |
| `FIGHTINGDOJO_BLACKBELT3` | `OPP_BLACKBELT` 4 | Primeape 36 |
| `FIGHTINGDOJO_BLACKBELT4` | `OPP_BLACKBELT` 5 | Machop 31, Mankey 31, Primeape 31 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `FIGHTINGDOJO_BLACKBELT1` | 4 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_0` | [`FightingDojoBlackbelt1BattleText`](FightingDojo.md#fightingdojoblackbelt1battletext) | [`FightingDojoBlackbelt1EndBattleText`](FightingDojo.md#fightingdojoblackbelt1endbattletext) | [`FightingDojoBlackbelt1AfterBattleText`](FightingDojo.md#fightingdojoblackbelt1afterbattletext) |
| `FIGHTINGDOJO_BLACKBELT2` | 4 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_1` | [`FightingDojoBlackbelt2BattleText`](FightingDojo.md#fightingdojoblackbelt2battletext) | [`FightingDojoBlackbelt2EndBattleText`](FightingDojo.md#fightingdojoblackbelt2endbattletext) | [`FightingDojoBlackbelt2AfterBattleText`](FightingDojo.md#fightingdojoblackbelt2afterbattletext) |
| `FIGHTINGDOJO_BLACKBELT3` | 3 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_2` | [`FightingDojoBlackbelt3BattleText`](FightingDojo.md#fightingdojoblackbelt3battletext) | [`FightingDojoBlackbelt3EndBattleText`](FightingDojo.md#fightingdojoblackbelt3endbattletext) | [`FightingDojoBlackbelt3AfterBattleText`](FightingDojo.md#fightingdojoblackbelt3afterbattletext) |
| `FIGHTINGDOJO_BLACKBELT4` | 3 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_3` | [`FightingDojoBlackbelt4BattleText`](FightingDojo.md#fightingdojoblackbelt4battletext) | [`FightingDojoBlackbelt4EndBattleText`](FightingDojo.md#fightingdojoblackbelt4endbattletext) | [`FightingDojoBlackbelt4AfterBattleText`](FightingDojo.md#fightingdojoblackbelt4afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 3, 9 | `PrintFightingDojoText` | `SPRITE_FACING_UP` |
| 6, 9 | `PrintFightingDojoText` | `SPRITE_FACING_UP` |
| 4, 0 | `PrintFightingDojoText2` | `SPRITE_FACING_UP` |
| 5, 0 | `PrintFightingDojoText3` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/FightingDojo.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `FightingDojoDefaultScript` | 25–54 | Check `EVENT_DEFEATED_FIGHTING_DOJO` → active at the start: return · Check `EVENT_BEAT_KARATE_MASTER` → active at the start: return · Compare `wYCoord` to `3` → different: back · Compare `wXCoord` to `4` → different: back · Facing `PLAYER_DIR_RIGHT` · Facing `SPRITE_FACING_LEFT` |
| `FightingDojoDefaultScript` | 25–54 | Text [`FightingDojoKarateMasterText`](FightingDojo.md#fightingdojokaratemastertext) |
| `FightingDojoKarateMasterPostBattleScript` | 57–69 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `FightingDojoResetScripts` · If zero → `.already_facing` · Facing `PLAYER_DIR_RIGHT` · Facing `SPRITE_FACING_LEFT` |
| `FightingDojoKarateMasterPostBattleScript.already_facing` | 71–81 | Set `EVENT_BEAT_KARATE_MASTER` to `EVENT_BEAT_FIGHTING_DOJO_TRAINER_3` · Text [`_FightingDojoKarateMasterIWillGiveYouAPokemonText`](FightingDojo.md#fightingdojokaratemasteriwillgiveyouapokemontext) |
| `FightingDojoTrainerHeader0` | 97 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_0` · range 4 · opening, defeat, after battle → [`_FightingDojoBlackbelt1BattleText`](FightingDojo.md#fightingdojoblackbelt1battletext) / [`_FightingDojoBlackbelt1EndBattleText`](FightingDojo.md#fightingdojoblackbelt1endbattletext) / [`_FightingDojoBlackbelt1AfterBattleText`](FightingDojo.md#fightingdojoblackbelt1afterbattletext) |
| `FightingDojoTrainerHeader1` | 99 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_1` · range 4 · opening, defeat, after battle → [`_FightingDojoBlackbelt2BattleText`](FightingDojo.md#fightingdojoblackbelt2battletext) / [`_FightingDojoBlackbelt2EndBattleText`](FightingDojo.md#fightingdojoblackbelt2endbattletext) / [`_FightingDojoBlackbelt2AfterBattleText`](FightingDojo.md#fightingdojoblackbelt2afterbattletext) |
| `FightingDojoTrainerHeader2` | 101 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_2` · range 3 · opening, defeat, after battle → [`_FightingDojoBlackbelt3BattleText`](FightingDojo.md#fightingdojoblackbelt3battletext) / [`_FightingDojoBlackbelt3EndBattleText`](FightingDojo.md#fightingdojoblackbelt3endbattletext) / [`_FightingDojoBlackbelt3AfterBattleText`](FightingDojo.md#fightingdojoblackbelt3afterbattletext) |
| `FightingDojoTrainerHeader3` | 103–104 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_3` · range 3 · opening, defeat, after battle → [`_FightingDojoBlackbelt4BattleText`](FightingDojo.md#fightingdojoblackbelt4battletext) / [`_FightingDojoBlackbelt4EndBattleText`](FightingDojo.md#fightingdojoblackbelt4endbattletext) / [`_FightingDojoBlackbelt4AfterBattleText`](FightingDojo.md#fightingdojoblackbelt4afterbattletext) |
| [`FightingDojoKarateMasterText`](FightingDojo.md#fightingdojokaratemastertext) | 107–127 | Check `EVENT_DEFEATED_FIGHTING_DOJO` → initially set: `.defeated_dojo` · Check `EVENT_BEAT_KARATE_MASTER` → initially set: `.defeated_master` · Text [`_FightingDojoKarateMasterText`](FightingDojo.md#fightingdojokaratemastertext) · Text [`_FightingDojoKarateMasterDefeatedText`](FightingDojo.md#fightingdojokaratemasterdefeatedtext) · Engage in the fight · Next → `FightingDojoKarateMasterPostBattleScript` |
| `FightingDojoKarateMasterText.defeated_dojo` | 129–131 | Text [`_FightingDojoKarateMasterStayAndTrainWithUsText`](FightingDojo.md#fightingdojokaratemasterstayandtrainwithustext) |
| `FightingDojoKarateMasterText.defeated_master` | 133–134 | Text [`_FightingDojoKarateMasterIWillGiveYouAPokemonText`](FightingDojo.md#fightingdojokaratemasteriwillgiveyouapokemontext) |
| [`FightingDojoHitmonleePokeBallText`](FightingDojo.md#fightingdojohitmonleepokeballtext) | 227–232 | Check `EVENT_GOT_HITMONLEE` or `EVENT_GOT_HITMONCHAN` → None: `.GetMon` · Text [`_FightingDojoBetterNotGetGreedyText`](FightingDojo.md#fightingdojobetternotgetgreedytext) |
| `FightingDojoHitmonleePokeBallText.GetMon` | 234–252 | Text [`_FightingDojoHitmonleePokeBallText`](FightingDojo.md#fightingdojohitmonleepokeballtext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.done` · Propose Pokémon · Hide `TOGGLE_FIGHTING_DOJO_GIFT_1` |
| `FightingDojoHitmonleePokeBallText.GetMon` | 234–252 | Set `EVENT_GOT_HITMONLEE`, `EVENT_DEFEATED_FIGHTING_DOJO` |
| [`FightingDojoHitmonchanPokeBallText`](FightingDojo.md#fightingdojohitmonchanpokeballtext) | 261–266 | Check `EVENT_GOT_HITMONLEE` or `EVENT_GOT_HITMONCHAN` → None: `.GetMon` · Text [`_FightingDojoBetterNotGetGreedyText`](FightingDojo.md#fightingdojobetternotgetgreedytext) |
| `FightingDojoHitmonchanPokeBallText.GetMon` | 268–286 | Text [`_FightingDojoHitmonchanPokeBallText`](FightingDojo.md#fightingdojohitmonchanpokeballtext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.done` · Propose Pokémon · Set `EVENT_GOT_HITMONCHAN`, `EVENT_DEFEATED_FIGHTING_DOJO` |
| `FightingDojoHitmonchanPokeBallText.GetMon` | 268–286 | Hide `TOGGLE_FIGHTING_DOJO_GIFT_2` |

## English dialogue

### FightingDojoKarateMasterText

`_FightingDojoKarateMasterText` · [text/FightingDojo.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L1) · `FightingDojoKarateMasterText.Text`

~~~text
Grunt!

I am the KARATE
MASTER! I am the
LEADER here!

You wish to
challenge us?
Expect no mercy!

Fwaaa!
~~~

### FightingDojoKarateMasterDefeatedText

`_FightingDojoKarateMasterDefeatedText` · [text/FightingDojo.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L15) · `FightingDojoKarateMasterText.DefeatedText`

~~~text
Hwa!
Arrgh! Beaten!
~~~

### FightingDojoKarateMasterIWillGiveYouAPokemonText

`_FightingDojoKarateMasterIWillGiveYouAPokemonText` · [text/FightingDojo.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L20) · `FightingDojoKarateMasterText.IWillGiveYouAPokemonText`

~~~text
Indeed, I have
lost!

But, I beseech
you, do not take
our emblem as
your trophy!

In return, I will
give you a prized
fighting POKéMON!

Choose whichever
one you like!
~~~

### FightingDojoKarateMasterStayAndTrainWithUsText

`_FightingDojoKarateMasterStayAndTrainWithUsText` · [text/FightingDojo.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L37) · `FightingDojoKarateMasterText.StayAndTrainWithUsText`

~~~text
Ho!

Stay and train at
Karate with us!
~~~

### FightingDojoBlackbelt1BattleText

`_FightingDojoBlackbelt1BattleText` · [text/FightingDojo.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L44) · `FightingDojoBlackbelt1BattleText`

~~~text
Hoargh! Take your
shoes off!
~~~

### FightingDojoBlackbelt1EndBattleText

`_FightingDojoBlackbelt1EndBattleText` · [text/FightingDojo.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L49) · `FightingDojoBlackbelt1EndBattleText`

~~~text
I give
up!
~~~

### FightingDojoBlackbelt1AfterBattleText

`_FightingDojoBlackbelt1AfterBattleText` · [text/FightingDojo.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L54) · `FightingDojoBlackbelt1AfterBattleText`

~~~text
You wait 'til you
see our Master!

I'm a small fry
compared to him!
~~~

### FightingDojoBlackbelt2BattleText

`_FightingDojoBlackbelt2BattleText` · [text/FightingDojo.asm:62](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L62) · `FightingDojoBlackbelt2BattleText`

~~~text
I hear you're
good! Show me!
~~~

### FightingDojoBlackbelt2EndBattleText

`_FightingDojoBlackbelt2EndBattleText` · [text/FightingDojo.asm:67](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L67) · `FightingDojoBlackbelt2EndBattleText`

~~~text
Judge!
1 point!
~~~

### FightingDojoBlackbelt2AfterBattleText

`_FightingDojoBlackbelt2AfterBattleText` · [text/FightingDojo.asm:72](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L72) · `FightingDojoBlackbelt2AfterBattleText`

~~~text
Our Master is a
pro fighter!
~~~

### FightingDojoBlackbelt3BattleText

`_FightingDojoBlackbelt3BattleText` · [text/FightingDojo.asm:77](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L77) · `FightingDojoBlackbelt3BattleText`

~~~text
Nothing tough
frightens me!

I break boulders
for training!
~~~

### FightingDojoBlackbelt3EndBattleText

`_FightingDojoBlackbelt3EndBattleText` · [text/FightingDojo.asm:85](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L85) · `FightingDojoBlackbelt3EndBattleText`

~~~text
Yow!
Stubbed fingers!
~~~

### FightingDojoBlackbelt3AfterBattleText

`_FightingDojoBlackbelt3AfterBattleText` · [text/FightingDojo.asm:90](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L90) · `FightingDojoBlackbelt3AfterBattleText`

~~~text
The only thing
that frightens us
is psychic power!
~~~

### FightingDojoBlackbelt4BattleText

`_FightingDojoBlackbelt4BattleText` · [text/FightingDojo.asm:96](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L96) · `FightingDojoBlackbelt4BattleText`

~~~text
Hoohah!

You're trespassing
in our FIGHTING
DOJO!
~~~

### FightingDojoBlackbelt4EndBattleText

`_FightingDojoBlackbelt4EndBattleText` · [text/FightingDojo.asm:104](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L104) · `FightingDojoBlackbelt4EndBattleText`

~~~text
Oof!
I give up!
~~~

### FightingDojoBlackbelt4AfterBattleText

`_FightingDojoBlackbelt4AfterBattleText` · [text/FightingDojo.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L109) · `FightingDojoBlackbelt4AfterBattleText`

~~~text
The prime fighters
across the land
train here.
~~~

### FightingDojoHitmonleePokeBallText

`_FightingDojoHitmonleePokeBallText` · [text/FightingDojo.asm:115](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L115) · `FightingDojoHitmonleePokeBallText.Text`

~~~text
You want the
hard kicking
HITMONLEE?
~~~

### FightingDojoHitmonchanPokeBallText

`_FightingDojoHitmonchanPokeBallText` · [text/FightingDojo.asm:121](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L121) · `FightingDojoHitmonchanPokeBallText.Text`

~~~text
You want the
piston punching
HITMONCHAN?
~~~

### FightingDojoBetterNotGetGreedyText

`_FightingDojoBetterNotGetGreedyText` · [text/FightingDojo.asm:127](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L127) · `FightingDojoBetterNotGetGreedyText`

~~~text
Better not get
greedy...
~~~

## Exits and connections

Sources · `data/maps/objects/FightingDojo.asm` and `data/maps/headers/FightingDojo.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 11 | Dynamic return (`LAST_MAP`) | 2 |
| 2 | 5, 11 | Dynamic return (`LAST_MAP`) | 2 |
