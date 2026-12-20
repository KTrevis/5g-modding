# CeruleanCity

[Azuria](../azuria.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 23, 19 | Décor | — | `TEXT_CERULEANCITY_SIGN` | [`CeruleanCitySignText`](CeruleanCity.md#ceruleancitysigntext) |
| 17, 29 | Décor | — | `TEXT_CERULEANCITY_TRAINER_TIPS` | [`CeruleanCityTrainerTipsText`](CeruleanCity.md#ceruleancitytrainertipstext) |
| 26, 25 | Décor | — | `TEXT_CERULEANCITY_MART_SIGN` | `MartSignText` |
| 20, 17 | Décor | — | `TEXT_CERULEANCITY_POKECENTER_SIGN` | `PokeCenterSignText` |
| 11, 25 | Décor | — | `TEXT_CERULEANCITY_BIKESHOP_SIGN` | [`CeruleanCityBikeShopSign`](CeruleanCity.md#ceruleancitybikeshopsign) |
| 27, 21 | Décor | — | `TEXT_CERULEANCITY_GYM_SIGN` | [`CeruleanCityGymSign`](CeruleanCity.md#ceruleancitygymsign) |
| 20, 2 | `CERULEANCITY_RIVAL` · masqué au départ (`TOGGLE_CERULEAN_RIVAL`) | Fixe, sud | `TEXT_CERULEANCITY_RIVAL` | [`CeruleanCityRivalText`](CeruleanCity.md#ceruleancityrivalprebattletext) |
| 30, 8 | `CERULEANCITY_ROCKET` · visible au départ (`TOGGLE_CERULEAN_ROCKET`) | Fixe, sans direction imposée | `TEXT_CERULEANCITY_ROCKET` | [`CeruleanCityRocketText`](CeruleanCity.md#ceruleancityrockettext) |
| 31, 20 | `CERULEANCITY_COOLTRAINER_M` | Fixe, sud | `TEXT_CERULEANCITY_COOLTRAINER_M` | [`CeruleanCityCooltrainerMText`](CeruleanCity.md#ceruleancitycooltrainermtext) |
| 15, 18 | `CERULEANCITY_SUPER_NERD1` | Marche, axe nord–sud | `TEXT_CERULEANCITY_SUPER_NERD1` | [`CeruleanCitySuperNerd1Text`](CeruleanCity.md#ceruleancitysupernerd1text) |
| 9, 21 | `CERULEANCITY_SUPER_NERD2` | Marche, axe est–ouest | `TEXT_CERULEANCITY_SUPER_NERD2` | [`CeruleanCitySuperNerd2Text`](CeruleanCity.md#ceruleancitysupernerd2text) |
| 28, 12 | `CERULEANCITY_GUARD1` · masqué au départ (`TOGGLE_CERULEAN_GUARD_1`) | Fixe, sud | `TEXT_CERULEANCITY_GUARD1` | [`CeruleanCityGuardText`](CeruleanCity.md#ceruleancityguardtext) |
| 29, 26 | `CERULEANCITY_COOLTRAINER_F1` | Fixe, ouest | `TEXT_CERULEANCITY_COOLTRAINER_F1` | [`CeruleanCityCooltrainerF1Text`](CeruleanCity.md#ceruleancitycooltrainerf1slowbrousesonicboomtext) |
| 28, 26 | `CERULEANCITY_SLOWBRO` | Fixe, sud | `TEXT_CERULEANCITY_SLOWBRO` | [`CeruleanCitySlowbroText`](CeruleanCity.md#ceruleancityslowbrotookasnoozetext) |
| 9, 27 | `CERULEANCITY_COOLTRAINER_F2` | Marche, axe est–ouest | `TEXT_CERULEANCITY_COOLTRAINER_F2` | [`CeruleanCityCooltrainerF2Text`](CeruleanCity.md#ceruleancitycooltrainerf2text) |
| 4, 12 | `CERULEANCITY_SUPER_NERD3` · visible au départ (`TOGGLE_CERULEAN_CAVE_GUY`) | Fixe, sud | `TEXT_CERULEANCITY_SUPER_NERD3` | [`CeruleanCitySuperNerd3Text`](CeruleanCity.md#ceruleancitysupernerd3text) |
| 27, 12 | `CERULEANCITY_GUARD2` · visible au départ (`TOGGLE_CERULEAN_GUARD_2`) | Fixe, sud | `TEXT_CERULEANCITY_GUARD2` | [`CeruleanCityGuardText`](CeruleanCity.md#ceruleancityguardtext) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.
Les trois variantes de chaque duel suivent le choix initial du rival, dans l’ordre Squirtle, Bulbasaur, Charmander.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `CERULEANCITY_RIVAL` | `OPP_RIVAL1` 7 | Pidgeotto 18, Abra 15, Rattata 15, Squirtle 17 |
| `CERULEANCITY_RIVAL` | `OPP_RIVAL1` 8 | Pidgeotto 18, Abra 15, Rattata 15, Bulbasaur 17 |
| `CERULEANCITY_RIVAL` | `OPP_RIVAL1` 9 | Pidgeotto 18, Abra 15, Rattata 15, Charmander 17 |
| `CERULEANCITY_ROCKET` | `OPP_ROCKET` 5 | Machop 17, Drowzee 17 |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 15, 8 | `HiddenItems` | `RARE_CANDY` |

## Conditions et déroulement

### `scripts/CeruleanCity.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CeruleanCityClearScripts` | 8–13 | Masquer `TOGGLE_CERULEAN_RIVAL` |
| `CeruleanCityRocketDefeatedScript` | 24–36 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `CeruleanCityClearScripts` · Activer `EVENT_BEAT_CERULEAN_ROCKET_THIEF` · Texte [`CeruleanCityRocketText`](CeruleanCity.md#ceruleancityrockettext) |
| `CeruleanCityDefaultScript` | 39–54 | Tester `EVENT_BEAT_CERULEAN_ROCKET_THIEF` → actif au départ : `.skipRocketThiefEncounter` · Tester la position → hors zone : `.skipRocketThiefEncounter` · Orientation `PLAYER_DIR_UP` · Orientation `SPRITE_FACING_DOWN` · Orientation `PLAYER_DIR_DOWN` · Orientation `SPRITE_FACING_UP` |
| `CeruleanCityDefaultScript.playerBelowRocketThief` | 56–62 | Texte [`CeruleanCityRocketText`](CeruleanCity.md#ceruleancityrockettext) |
| `CeruleanCityDefaultScript.skipRocketThiefEncounter` | 64–74 | Tester `EVENT_BEAT_CERULEAN_RIVAL` → actif au départ : retour · Tester la position → hors zone : retour · Si zéro → `.walking` |
| `CeruleanCityDefaultScript.walking` | 76–91 | Comparer `wXCoord` à `20` → égal : `.playerOnRightSideOfBridge` |
| `CeruleanCityDefaultScript.playerOnRightSideOfBridge` | 93–102 | Montrer `TOGGLE_CERULEAN_RIVAL` · Voir `CeruleanCityMovement1` · Déplacer le PNJ · Suite → `CeruleanCityRivalBattleScript` |
| `CeruleanCityCoords1` | 105–107 | Cases (30, 7), (30, 9) |
| `CeruleanCityCoords2` | 110–112 | Cases (20, 6), (21, 6) |
| `CeruleanCityMovement1` | 115–118 | PNJ ↓×3 |
| `CeruleanCityRivalBattleScript` | 128–150 | Texte [`CeruleanCityRivalText`](CeruleanCity.md#ceruleancityrivalprebattletext) · Texte [`_CeruleanCityRivalDefeatedText`](CeruleanCity.md#ceruleancityrivaldefeatedtext) · Texte [`_CeruleanCityRivalVictoryText`](CeruleanCity.md#ceruleancityrivalvictorytext) · Duel `OPP_RIVAL1` · Comparer `wRivalStarter` à `STARTER2` → différent : `.NotSquirtle` |
| `CeruleanCityRivalBattleScript.NotSquirtle` | 152–155 | Comparer à `STARTER3` → différent : `.Charmander` |
| `CeruleanCityRivalBattleScript.done` | 159–166 | Vers `CeruleanCityFaceRivalScript` · Suite → `CeruleanCityRivalDefeatedScript` |
| `CeruleanCityRivalDefeatedScript` | 169–190 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `CeruleanCityClearScripts` · Vers `CeruleanCityFaceRivalScript` · Activer `EVENT_BEAT_CERULEAN_RIVAL` · Texte [`CeruleanCityRivalText`](CeruleanCity.md#ceruleancityrivalprebattletext) · Comparer `wXCoord` à `20` → différent : `.playerOnRightSideOfBridge` · Voir `CeruleanCityMovement4` |
| `CeruleanCityRivalDefeatedScript` | 169–190 | Vers `.skip` |
| `CeruleanCityRivalDefeatedScript.playerOnRightSideOfBridge` | 192 | Voir `CeruleanCityMovement3` |
| `CeruleanCityRivalDefeatedScript.skip` | 194–199 | Déplacer le PNJ · Suite → `CeruleanCityRivalCleanupScript` |
| `CeruleanCityMovement3` | 202–209 | PNJ ← ↓×6 |
| `CeruleanCityMovement4` | 212–219 | PNJ → ↓×6 |
| `CeruleanCityRivalCleanupScript` | 222–233 | Masquer `TOGGLE_CERULEAN_RIVAL` · Suite → `CeruleanCityDefaultScript` |
| [`CeruleanCityRivalText`](CeruleanCity.md#ceruleancityrivalprebattletext) | 256–263 | Tester `EVENT_BEAT_CERULEAN_RIVAL` → inactif au départ : `.PreBattle` · Texte [`_CeruleanCityRivalIWentToBillsText`](CeruleanCity.md#ceruleancityrivaliwenttobillstext) |
| `CeruleanCityRivalText.PreBattle` | 265–266 | Texte [`_CeruleanCityRivalPreBattleText`](CeruleanCity.md#ceruleancityrivalprebattletext) |
| [`CeruleanCityRocketText`](CeruleanCity.md#ceruleancityrockettext) | 287–304 | Tester `EVENT_BEAT_CERULEAN_ROCKET_THIEF` → actif au départ : `.beatRocketThief` · Texte [`_CeruleanCityRocketText`](CeruleanCity.md#ceruleancityrockettext) · Texte [`_CeruleanCityRocketIGiveUpText`](CeruleanCity.md#ceruleancityrocketigiveuptext) · Engager le combat · Suite → `CeruleanCityRocketDefeatedScript` |
| `CeruleanCityRocketText.beatRocketThief` | 306–313 | Texte [`_CeruleanCityRocketIllReturnTheTMText`](CeruleanCity.md#ceruleancityrocketillreturnthetmtext) · Proposer `TM_DIG` × 1 → réussite : `.Success` · Texte [`_CeruleanCityRocketTM28NoRoomText`](CeruleanCity.md#ceruleancityrockettm28noroomtext) |
| `CeruleanCityRocketText.Success` | 315–319 | Texte [`_CeruleanCityRocketReceivedTM28Text`](CeruleanCity.md#ceruleancityrocketreceivedtm28text) + [`_CeruleanCityRocketIBetterGetMovingText`](CeruleanCity.md#ceruleancityrocketibettergetmovingtext) |
| [`CeruleanCityCooltrainerF1Text`](CeruleanCity.md#ceruleancitycooltrainerf1slowbrousesonicboomtext) | 363–369 | Comparer `hRandomAdd` à `180` → inférieur : `.notFirstText` · Texte [`_CeruleanCityCooltrainerF1SlowbroUseSonicboomText`](CeruleanCity.md#ceruleancitycooltrainerf1slowbrousesonicboomtext) |
| `CeruleanCityCooltrainerF1Text.notFirstText` | 371–375 | Comparer à `100` → inférieur : `.notSecondText` · Texte [`_CeruleanCityCooltrainerF1SlowbroPunchText`](CeruleanCity.md#ceruleancitycooltrainerf1slowbropunchtext) |
| `CeruleanCityCooltrainerF1Text.notSecondText` | 378–379 | Texte [`_CeruleanCityCooltrainerF1SlowbroWithdrawText`](CeruleanCity.md#ceruleancitycooltrainerf1slowbrowithdrawtext) |
| [`CeruleanCitySlowbroText`](CeruleanCity.md#ceruleancityslowbrotookasnoozetext) | 396–402 | Comparer `hRandomAdd` à `180` → inférieur : `.notFirstText` · Texte [`_CeruleanCitySlowbroTookASnoozeText`](CeruleanCity.md#ceruleancityslowbrotookasnoozetext) |
| `CeruleanCitySlowbroText.notFirstText` | 404–408 | Comparer à `120` → inférieur : `.notSecondText` · Texte [`_CeruleanCitySlowbroIsLoafingAroundText`](CeruleanCity.md#ceruleancityslowbroisloafingaroundtext) |
| `CeruleanCitySlowbroText.notSecondText` | 410–414 | Comparer à `60` → inférieur : `.notThirdText` · Texte [`_CeruleanCitySlowbroTurnedAwayText`](CeruleanCity.md#ceruleancityslowbroturnedawaytext) |
| `CeruleanCitySlowbroText.notThirdText` | 417–418 | Texte [`_CeruleanCitySlowbroIgnoredOrdersText`](CeruleanCity.md#ceruleancityslowbroignoredorderstext) |

### `scripts/CeruleanCity_2.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CeruleanHideRocket` | 5–16 | Montrer `TOGGLE_CERULEAN_GUARD_1` · Masquer `TOGGLE_CERULEAN_GUARD_2` · Masquer `TOGGLE_CERULEAN_ROCKET` |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/CeruleanCity.asm` et `data/maps/headers/CeruleanCity.asm`

Nord → [Route24](Route24.md) · Sud → [Route5](Route5.md) · Ouest → [Route4](Route4.md) · Est → [Route9](Route9.md)

| N° | X, Y | Destination | Entrée cible |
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
