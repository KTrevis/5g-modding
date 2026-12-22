# CeruleanCity

[Cerulean City](../cerulean.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 23, 19 | Scenery | — | `TEXT_CERULEANCITY_SIGN` | [`CeruleanCitySignText`](CeruleanCity.md#ceruleancitysigntext) |
| 17, 29 | Scenery | — | `TEXT_CERULEANCITY_TRAINER_TIPS` | [`CeruleanCityTrainerTipsText`](CeruleanCity.md#ceruleancitytrainertipstext) |
| 26, 25 | Scenery | — | `TEXT_CERULEANCITY_MART_SIGN` | `MartSignText` |
| 20, 17 | Scenery | — | `TEXT_CERULEANCITY_POKECENTER_SIGN` | `PokeCenterSignText` |
| 11, 25 | Scenery | — | `TEXT_CERULEANCITY_BIKESHOP_SIGN` | [`CeruleanCityBikeShopSign`](CeruleanCity.md#ceruleancitybikeshopsign) |
| 27, 21 | Scenery | — | `TEXT_CERULEANCITY_GYM_SIGN` | [`CeruleanCityGymSign`](CeruleanCity.md#ceruleancitygymsign) |
| 20, 2 | `CERULEANCITY_RIVAL` · initially hidden (`TOGGLE_CERULEAN_RIVAL`) | Stationary, facing south | `TEXT_CERULEANCITY_RIVAL` | [`CeruleanCityRivalText`](CeruleanCity.md#ceruleancityrivalprebattletext) |
| 30, 8 | `CERULEANCITY_ROCKET` · initially visible (`TOGGLE_CERULEAN_ROCKET`) | Stationary, any direction | `TEXT_CERULEANCITY_ROCKET` | [`CeruleanCityRocketText`](CeruleanCity.md#ceruleancityrockettext) |
| 31, 20 | `CERULEANCITY_COOLTRAINER_M` | Stationary, facing south | `TEXT_CERULEANCITY_COOLTRAINER_M` | [`CeruleanCityCooltrainerMText`](CeruleanCity.md#ceruleancitycooltrainermtext) |
| 15, 18 | `CERULEANCITY_SUPER_NERD1` | Walks north–south | `TEXT_CERULEANCITY_SUPER_NERD1` | [`CeruleanCitySuperNerd1Text`](CeruleanCity.md#ceruleancitysupernerd1text) |
| 9, 21 | `CERULEANCITY_SUPER_NERD2` | Walks east–west | `TEXT_CERULEANCITY_SUPER_NERD2` | [`CeruleanCitySuperNerd2Text`](CeruleanCity.md#ceruleancitysupernerd2text) |
| 28, 12 | `CERULEANCITY_GUARD1` · initially hidden (`TOGGLE_CERULEAN_GUARD_1`) | Stationary, facing south | `TEXT_CERULEANCITY_GUARD1` | [`CeruleanCityGuardText`](CeruleanCity.md#ceruleancityguardtext) |
| 29, 26 | `CERULEANCITY_COOLTRAINER_F1` | Stationary, facing west | `TEXT_CERULEANCITY_COOLTRAINER_F1` | [`CeruleanCityCooltrainerF1Text`](CeruleanCity.md#ceruleancitycooltrainerf1slowbrousesonicboomtext) |
| 28, 26 | `CERULEANCITY_SLOWBRO` | Stationary, facing south | `TEXT_CERULEANCITY_SLOWBRO` | [`CeruleanCitySlowbroText`](CeruleanCity.md#ceruleancityslowbrotookasnoozetext) |
| 9, 27 | `CERULEANCITY_COOLTRAINER_F2` | Walks east–west | `TEXT_CERULEANCITY_COOLTRAINER_F2` | [`CeruleanCityCooltrainerF2Text`](CeruleanCity.md#ceruleancitycooltrainerf2text) |
| 4, 12 | `CERULEANCITY_SUPER_NERD3` · initially visible (`TOGGLE_CERULEAN_CAVE_GUY`) | Stationary, facing south | `TEXT_CERULEANCITY_SUPER_NERD3` | [`CeruleanCitySuperNerd3Text`](CeruleanCity.md#ceruleancitysupernerd3text) |
| 27, 12 | `CERULEANCITY_GUARD2` · initially visible (`TOGGLE_CERULEAN_GUARD_2`) | Stationary, facing south | `TEXT_CERULEANCITY_GUARD2` | [`CeruleanCityGuardText`](CeruleanCity.md#ceruleancityguardtext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.
The three variants of each duel follow the initial choice of the rival, in the order Squirtle, Bulbasaur, Charmander.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `CERULEANCITY_RIVAL` | `OPP_RIVAL1` 7 | Pidgeotto 18, Abra 15, Rattata 15, Squirtle 17 |
| `CERULEANCITY_RIVAL` | `OPP_RIVAL1` 8 | Pidgeotto 18, Abra 15, Rattata 15, Bulbasaur 17 |
| `CERULEANCITY_RIVAL` | `OPP_RIVAL1` 9 | Pidgeotto 18, Abra 15, Rattata 15, Charmander 17 |
| `CERULEANCITY_ROCKET` | `OPP_ROCKET` 5 | Machop 17, Drowzee 17 |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 15, 8 | `HiddenItems` | `RARE_CANDY` |

## Conditions and sequence

### `scripts/CeruleanCity.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CeruleanCityClearScripts` | 8–13 | Hide `TOGGLE_CERULEAN_RIVAL` |
| `CeruleanCityRocketDefeatedScript` | 24–36 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `CeruleanCityClearScripts` · Set `EVENT_BEAT_CERULEAN_ROCKET_THIEF` · Text [`CeruleanCityRocketText`](CeruleanCity.md#ceruleancityrockettext) |
| `CeruleanCityDefaultScript` | 39–54 | Check `EVENT_BEAT_CERULEAN_ROCKET_THIEF` → initially set: `.skipRocketThiefEncounter` · Test Position → Off-area: `.skipRocketThiefEncounter` · Facing `PLAYER_DIR_UP` · Facing `SPRITE_FACING_DOWN` · Facing `PLAYER_DIR_DOWN` · Facing `SPRITE_FACING_UP` |
| `CeruleanCityDefaultScript.playerBelowRocketThief` | 56–62 | Text [`CeruleanCityRocketText`](CeruleanCity.md#ceruleancityrockettext) |
| `CeruleanCityDefaultScript.skipRocketThiefEncounter` | 64–74 | Check `EVENT_BEAT_CERULEAN_RIVAL` → active at the start: return · Test Position → off zone: back · If zero → `.walking` |
| `CeruleanCityDefaultScript.walking` | 76–91 | Compare `wXCoord` to `20` → equal: `.playerOnRightSideOfBridge` |
| `CeruleanCityDefaultScript.playerOnRightSideOfBridge` | 93–102 | Show `TOGGLE_CERULEAN_RIVAL` · See `CeruleanCityMovement1` · Move NPC · Next → `CeruleanCityRivalBattleScript` |
| `CeruleanCityCoords1` | 105–107 | Cases (30, 7), (30, 9) |
| `CeruleanCityCoords2` | 110–112 | Boxes (20, 6), (21, 6) |
| `CeruleanCityMovement1` | 115–118 | PNJ ↓×3 |
| `CeruleanCityRivalBattleScript` | 128–150 | Text [`CeruleanCityRivalText`](CeruleanCity.md#ceruleancityrivalprebattletext) · Text [`_CeruleanCityRivalDefeatedText`](CeruleanCity.md#ceruleancityrivaldefeatedtext) · Text [`_CeruleanCityRivalVictoryText`](CeruleanCity.md#ceruleancityrivalvictorytext) · Duel `OPP_RIVAL1` · Compare `wRivalStarter` to `STARTER2` → different: `.NotSquirtle` |
| `CeruleanCityRivalBattleScript.NotSquirtle` | 152–155 | Compare to `STARTER3` → different: `.Charmander` |
| `CeruleanCityRivalBattleScript.done` | 159–166 | To `CeruleanCityFaceRivalScript` · Next → `CeruleanCityRivalDefeatedScript` |
| `CeruleanCityRivalDefeatedScript` | 169–190 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `CeruleanCityClearScripts` · To `CeruleanCityFaceRivalScript` · Set `EVENT_BEAT_CERULEAN_RIVAL` · Text [`CeruleanCityRivalText`](CeruleanCity.md#ceruleancityrivalprebattletext) · Compare `wXCoord` to `20` → different: `.playerOnRightSideOfBridge` · See `CeruleanCityMovement4` |
| `CeruleanCityRivalDefeatedScript` | 169–190 | To `.skip` |
| `CeruleanCityRivalDefeatedScript.playerOnRightSideOfBridge` | 192 | See `CeruleanCityMovement3` |
| `CeruleanCityRivalDefeatedScript.skip` | 194–199 | Move NPC · Next → `CeruleanCityRivalCleanupScript` |
| `CeruleanCityMovement3` | 202–209 | PNJ ← ↓×6 |
| `CeruleanCityMovement4` | 212–219 | PNJ → ↓×6 |
| `CeruleanCityRivalCleanupScript` | 222–233 | Hide `TOGGLE_CERULEAN_RIVAL` · Next → `CeruleanCityDefaultScript` |
| [`CeruleanCityRivalText`](CeruleanCity.md#ceruleancityrivalprebattletext) | 256–263 | Check `EVENT_BEAT_CERULEAN_RIVAL` → initially clear: `.PreBattle` · Text [`_CeruleanCityRivalIWentToBillsText`](CeruleanCity.md#ceruleancityrivaliwenttobillstext) |
| `CeruleanCityRivalText.PreBattle` | 265–266 | Text [`_CeruleanCityRivalPreBattleText`](CeruleanCity.md#ceruleancityrivalprebattletext) |
| [`CeruleanCityRocketText`](CeruleanCity.md#ceruleancityrockettext) | 287–304 | Check `EVENT_BEAT_CERULEAN_ROCKET_THIEF` → initially set: `.beatRocketThief` · Text [`_CeruleanCityRocketText`](CeruleanCity.md#ceruleancityrockettext) · Text [`_CeruleanCityRocketIGiveUpText`](CeruleanCity.md#ceruleancityrocketigiveuptext) · Engage in the fight · Next → `CeruleanCityRocketDefeatedScript` |
| `CeruleanCityRocketText.beatRocketThief` | 306–313 | Text [`_CeruleanCityRocketIllReturnTheTMText`](CeruleanCity.md#ceruleancityrocketillreturnthetmtext) · Offer `TM_DIG` × 1 → success: `.Success` · Text [`_CeruleanCityRocketTM28NoRoomText`](CeruleanCity.md#ceruleancityrockettm28noroomtext) |
| `CeruleanCityRocketText.Success` | 315–319 | Text [`_CeruleanCityRocketReceivedTM28Text`](CeruleanCity.md#ceruleancityrocketreceivedtm28text) + [`_CeruleanCityRocketIBetterGetMovingText`](CeruleanCity.md#ceruleancityrocketibettergetmovingtext) |
| [`CeruleanCityCooltrainerF1Text`](CeruleanCity.md#ceruleancitycooltrainerf1slowbrousesonicboomtext) | 363–369 | Compare `hRandomAdd` to `180` → Lower: `.notFirstText` · Text [`_CeruleanCityCooltrainerF1SlowbroUseSonicboomText`](CeruleanCity.md#ceruleancitycooltrainerf1slowbrousesonicboomtext) |
| `CeruleanCityCooltrainerF1Text.notFirstText` | 371–375 | Compare to `100` → Lower: `.notSecondText` · Text [`_CeruleanCityCooltrainerF1SlowbroPunchText`](CeruleanCity.md#ceruleancitycooltrainerf1slowbropunchtext) |
| `CeruleanCityCooltrainerF1Text.notSecondText` | 378–379 | Text [`_CeruleanCityCooltrainerF1SlowbroWithdrawText`](CeruleanCity.md#ceruleancitycooltrainerf1slowbrowithdrawtext) |
| [`CeruleanCitySlowbroText`](CeruleanCity.md#ceruleancityslowbrotookasnoozetext) | 396–402 | Compare `hRandomAdd` to `180` → Lower: `.notFirstText` · Text [`_CeruleanCitySlowbroTookASnoozeText`](CeruleanCity.md#ceruleancityslowbrotookasnoozetext) |
| `CeruleanCitySlowbroText.notFirstText` | 404–408 | Compare to `120` → Lower: `.notSecondText` · Text [`_CeruleanCitySlowbroIsLoafingAroundText`](CeruleanCity.md#ceruleancityslowbroisloafingaroundtext) |
| `CeruleanCitySlowbroText.notSecondText` | 410–414 | Compare to `60` → Lower: `.notThirdText` · Text [`_CeruleanCitySlowbroTurnedAwayText`](CeruleanCity.md#ceruleancityslowbroturnedawaytext) |
| `CeruleanCitySlowbroText.notThirdText` | 417–418 | Text [`_CeruleanCitySlowbroIgnoredOrdersText`](CeruleanCity.md#ceruleancityslowbroignoredorderstext) |

### `scripts/CeruleanCity_2.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CeruleanHideRocket` | 5–16 | Show `TOGGLE_CERULEAN_GUARD_1` · Hide `TOGGLE_CERULEAN_GUARD_2` · Hide `TOGGLE_CERULEAN_ROCKET` |

## English dialogue

### CeruleanCityRivalPreBattleText

`_CeruleanCityRivalPreBattleText` · [text/CeruleanCity.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L1) · `CeruleanCityRivalText.PreBattleText`

~~~text
<RIVAL>: Yo!
<PLAYER>!

You're still
struggling along
back here?

I'm doing great!
I caught a bunch
of strong and
smart POKéMON!

Here, let me see
what you caught,
<PLAYER>!
~~~

### CeruleanCityRivalDefeatedText

`_CeruleanCityRivalDefeatedText` · [text/CeruleanCity.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L19) · `CeruleanCityRivalDefeatedText`

~~~text
Hey!
Take it easy!
You won already!
~~~

### CeruleanCityRivalVictoryText

`_CeruleanCityRivalVictoryText` · [text/CeruleanCity.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L25) · `CeruleanCityRivalVictoryText`

~~~text
Heh!
You're no match
for my genius!
~~~

### CeruleanCityRivalIWentToBillsText

`_CeruleanCityRivalIWentToBillsText` · [text/CeruleanCity.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L31) · `CeruleanCityRivalIWentToBillsText`

~~~text
<RIVAL>: Hey,
guess what?

I went to BILL's
and got him to
show me his rare
POKéMON!

That added a lot
of pages to my
POKéDEX!

After all, BILL's
world famous as a
POKéMANIAC!

He invented the
POKéMON Storage
System on PC!

Since you're using
his system, go
thank him!

Well, I better
get rolling!
Smell ya later!
~~~

### CeruleanCityRocketText

`_CeruleanCityRocketText` · [text/CeruleanCity.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L61) · `CeruleanCityRocketText.Text`

~~~text
Hey! Stay out!
It's not your
yard! Huh? Me?

I'm an innocent
bystander! Don't
you believe me?
~~~

### CeruleanCityRocketReceivedTM28Text

`_CeruleanCityRocketReceivedTM28Text` · [text/CeruleanCity.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L71) · `CeruleanCityRocketText.ReceivedTM28Text`

~~~text
<PLAYER> recovered
TM28!
~~~

### CeruleanCityRocketIBetterGetMovingText

`_CeruleanCityRocketIBetterGetMovingText` · [text/CeruleanCity.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L76) · `CeruleanCityRocketText.ReceivedTM28Text`

~~~text
I better get
moving! Bye!
~~~

### CeruleanCityRocketTM28NoRoomText

`_CeruleanCityRocketTM28NoRoomText` · [text/CeruleanCity.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L83) · `CeruleanCityRocketText.TM28NoRoomText`

~~~text
Make room for
this!

I can't run until
I give it to you!
~~~

### CeruleanCityRocketIGiveUpText

`_CeruleanCityRocketIGiveUpText` · [text/CeruleanCity.asm:91](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L91) · `CeruleanCityRocketText.IGiveUpText`

~~~text
Stop!
I give up! I'll
leave quietly!
~~~

### CeruleanCityRocketIllReturnTheTMText

`_CeruleanCityRocketIllReturnTheTMText` · [text/CeruleanCity.asm:97](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L97) · `CeruleanCityRocketText.IllReturnTheTMText`

~~~text
OK! I'll return
the TM I stole!
~~~

### CeruleanCityCooltrainerMText

`_CeruleanCityCooltrainerMText` · [text/CeruleanCity.asm:102](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L102) · `CeruleanCityCooltrainerMText`

~~~text
You're a trainer
too? Collecting,
fighting, it's a
tough life.
~~~

### CeruleanCitySuperNerd1Text

`_CeruleanCitySuperNerd1Text` · [text/CeruleanCity.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L109) · `CeruleanCitySuperNerd1Text`

~~~text
That bush in
front of the shop
is in the way.

There might be a
way around.
~~~

### CeruleanCitySuperNerd2Text

`_CeruleanCitySuperNerd2Text` · [text/CeruleanCity.asm:118](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L118) · `CeruleanCitySuperNerd2Text`

~~~text
You're making an
encyclopedia on
POKéMON? That
sounds amusing.
~~~

### CeruleanCityGuardText

`_CeruleanCityGuardText` · [text/CeruleanCity.asm:125](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L125) · `CeruleanCityGuardText`

~~~text
The people here
were robbed.

It's obvious that
TEAM ROCKET is
behind this most
heinous crime!

Even our POLICE
force has trouble
with the ROCKETs!
~~~

### CeruleanCityCooltrainerF1SlowbroUseSonicboomText

`_CeruleanCityCooltrainerF1SlowbroUseSonicboomText` · [text/CeruleanCity.asm:139](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L139) · `CeruleanCityCooltrainerF1Text.SlowbroUseSonicboomText`

~~~text
OK! SLOWBRO!
Use SONICBOOM!
Come on, SLOWBRO
pay attention!
~~~

### CeruleanCityCooltrainerF1SlowbroPunchText

`_CeruleanCityCooltrainerF1SlowbroPunchText` · [text/CeruleanCity.asm:146](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L146) · `CeruleanCityCooltrainerF1Text.SlowbroPunchText`

~~~text
SLOWBRO punch!
No! You blew it
again!
~~~

### CeruleanCityCooltrainerF1SlowbroWithdrawText

`_CeruleanCityCooltrainerF1SlowbroWithdrawText` · [text/CeruleanCity.asm:152](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L152) · `CeruleanCityCooltrainerF1Text.SlowbroWithdrawText`

~~~text
SLOWBRO, WITHDRAW!
No! That's wrong!

It's so hard to
control POKéMON!

Your POKéMON's
obedience depends
on your abilities
as a trainer!
~~~

### CeruleanCitySlowbroTookASnoozeText

`_CeruleanCitySlowbroTookASnoozeText` · [text/CeruleanCity.asm:165](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L165) · `CeruleanCitySlowbroText.TookASnoozeText`

~~~text
SLOWBRO took a
snooze...
~~~

### CeruleanCitySlowbroIsLoafingAroundText

`_CeruleanCitySlowbroIsLoafingAroundText` · [text/CeruleanCity.asm:170](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L170) · `CeruleanCitySlowbroText.IsLoafingAroundText`

~~~text
SLOWBRO is
loafing around...
~~~

### CeruleanCitySlowbroTurnedAwayText

`_CeruleanCitySlowbroTurnedAwayText` · [text/CeruleanCity.asm:175](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L175) · `CeruleanCitySlowbroText.TurnedAwayText`

~~~text
SLOWBRO turned
away...
~~~

### CeruleanCitySlowbroIgnoredOrdersText

`_CeruleanCitySlowbroIgnoredOrdersText` · [text/CeruleanCity.asm:180](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L180) · `CeruleanCitySlowbroText.IgnoredOrdersText`

~~~text
SLOWBRO
ignored orders...
~~~

### CeruleanCityCooltrainerF2Text

`_CeruleanCityCooltrainerF2Text` · [text/CeruleanCity.asm:185](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L185) · `CeruleanCityCooltrainerF2Text`

~~~text
I want a bright
red BICYCLE!

I'll keep it at
home, so it won't
get dirty!
~~~

### CeruleanCitySuperNerd3Text

`_CeruleanCitySuperNerd3Text` · [text/CeruleanCity.asm:194](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L194) · `CeruleanCitySuperNerd3Text`

~~~text
This is CERULEAN
CAVE! Horribly
strong POKéMON
live in there!

The POKéMON LEAGUE
champion is the
only person who
is allowed in!
~~~

### CeruleanCitySignText

`_CeruleanCitySignText` · [text/CeruleanCity.asm:206](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L206) · `CeruleanCitySignText`

~~~text
CERULEAN CITY
A Mysterious,
Blue Aura
Surrounds It
~~~

### CeruleanCityTrainerTipsText

`_CeruleanCityTrainerTipsText` · [text/CeruleanCity.asm:213](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L213) · `CeruleanCityTrainerTipsText`

~~~text
TRAINER TIPS

Pressing B Button
during evolution
cancels the whole
process.
~~~

### CeruleanCityBikeShopSign

`_CeruleanCityBikeShopSign` · [text/CeruleanCity.asm:222](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L222) · `CeruleanCityBikeShopSign`

~~~text
Grass and caves
handled easily!
BIKE SHOP
~~~

### CeruleanCityGymSign

`_CeruleanCityGymSign` · [text/CeruleanCity.asm:228](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCity.asm#L228) · `CeruleanCityGymSign`

~~~text
CERULEAN CITY
POKéMON GYM
LEADER: MISTY

The Tomboyish
Mermaid!
~~~

## Exits and connections

Sources · `data/maps/objects/CeruleanCity.asm` and `data/maps/headers/CeruleanCity.asm`

North → [Route24](Route24.md) · South → [Route5](Route5.md) · West → [Route4](Route4.md) · East → [Route9](Route9.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 27, 11 | [CeruleanTrashedHouse](CeruleanTrashedHouse.md) | 1 |
| 2 | 13, 15 | [CeruleanTradeHouse](CeruleanTradeHouse.md) | 1 |
| 3 | 19, 17 | [CeruleanPokecenter](CeruleanPokecenter.md) | 1 |
| 4 | 30, 19 | [CeruleanGym](CeruleanGym.md) | 1 |
| 5 | 13, 25 | [BikeShop](BikeShop.md) | 1 |
| 6 | 25, 25 | [CeruleanMart](CeruleanMart.md) | 1 |
| 7 | 4, 11 | [CeruleanCave1F](CeruleanCave1F.md) | 1 |
| 8 | 27, 9 | [CeruleanTrashedHouse](CeruleanTrashedHouse.md) | 3 |
| 9 | 9, 11 | [CeruleanBadgeHouse](CeruleanBadgeHouse.md) | 2 |
| 10 | 9, 9 | [CeruleanBadgeHouse](CeruleanBadgeHouse.md) | 1 |
