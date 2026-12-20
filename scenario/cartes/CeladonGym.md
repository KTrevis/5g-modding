# CeladonGym

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 3 | `CELADONGYM_ERIKA` | Fixe, sud | `TEXT_CELADONGYM_ERIKA` | [`CeladonGymErikaText`](CeladonGym.md#celadongymerikaprebattletext) |
| 2, 11 | `CELADONGYM_COOLTRAINER_F1` | Fixe, est | `TEXT_CELADONGYM_COOLTRAINER_F1` | `CeladonGymCooltrainerF1Text` |
| 7, 10 | `CELADONGYM_BEAUTY1` | Fixe, ouest | `TEXT_CELADONGYM_BEAUTY1` | `CeladonGymBeauty1Text` |
| 9, 5 | `CELADONGYM_COOLTRAINER_F2` | Fixe, sud | `TEXT_CELADONGYM_COOLTRAINER_F2` | `CeladonGymCooltrainerF2Text` |
| 1, 5 | `CELADONGYM_BEAUTY2` | Fixe, sud | `TEXT_CELADONGYM_BEAUTY2` | `CeladonGymBeauty2Text` |
| 6, 3 | `CELADONGYM_COOLTRAINER_F3` | Fixe, sud | `TEXT_CELADONGYM_COOLTRAINER_F3` | `CeladonGymCooltrainerF3Text` |
| 3, 3 | `CELADONGYM_BEAUTY3` | Fixe, sud | `TEXT_CELADONGYM_BEAUTY3` | `CeladonGymBeauty3Text` |
| 5, 3 | `CELADONGYM_COOLTRAINER_F4` | Fixe, sud | `TEXT_CELADONGYM_COOLTRAINER_F4` | `CeladonGymCooltrainerF4Text` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `CELADONGYM_ERIKA` | `OPP_ERIKA` 1 | Victreebel 29, Tangela 24, Vileplume 29 |
| `CELADONGYM_COOLTRAINER_F1` | `OPP_LASS` 17 | Bellsprout 23, Weepinbell 23 |
| `CELADONGYM_BEAUTY1` | `OPP_BEAUTY` 1 | Oddish 21, Bellsprout 21, Oddish 21, Bellsprout 21 |
| `CELADONGYM_COOLTRAINER_F2` | `OPP_JR_TRAINER_F` 11 | Bulbasaur 24, Ivysaur 24 |
| `CELADONGYM_BEAUTY2` | `OPP_BEAUTY` 2 | Bellsprout 24, Bellsprout 24 |
| `CELADONGYM_COOLTRAINER_F3` | `OPP_LASS` 18 | Oddish 23, Gloom 23 |
| `CELADONGYM_BEAUTY3` | `OPP_BEAUTY` 3 | Exeggcute 26 |
| `CELADONGYM_COOLTRAINER_F4` | `OPP_COOLTRAINER_F` 1 | Weepinbell 24, Gloom 24, Ivysaur 24 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `CELADONGYM_COOLTRAINER_F1` | 2 | `EVENT_BEAT_CELADON_GYM_TRAINER_0` | [`CeladonGymBattleText2`](CeladonGym.md#celadongymbattletext2) | [`CeladonGymEndBattleText2`](CeladonGym.md#celadongymendbattletext2) | [`CeladonGymAfterBattleText2`](CeladonGym.md#celadongymafterbattletext2) |
| `CELADONGYM_BEAUTY1` | 2 | `EVENT_BEAT_CELADON_GYM_TRAINER_1` | [`CeladonGymBattleText3`](CeladonGym.md#celadongymbattletext3) | [`CeladonGymEndBattleText3`](CeladonGym.md#celadongymendbattletext3) | [`CeladonGymAfterBattleText3`](CeladonGym.md#celadongymafterbattletext3) |
| `CELADONGYM_COOLTRAINER_F2` | 4 | `EVENT_BEAT_CELADON_GYM_TRAINER_2` | [`CeladonGymBattleText4`](CeladonGym.md#celadongymbattletext4) | [`CeladonGymEndBattleText4`](CeladonGym.md#celadongymendbattletext4) | [`CeladonGymAfterBattleText4`](CeladonGym.md#celadongymafterbattletext4) |
| `CELADONGYM_BEAUTY2` | 4 | `EVENT_BEAT_CELADON_GYM_TRAINER_3` | [`CeladonGymBattleText5`](CeladonGym.md#celadongymbattletext5) | [`CeladonGymEndBattleText5`](CeladonGym.md#celadongymendbattletext5) | [`CeladonGymAfterBattleText5`](CeladonGym.md#celadongymafterbattletext5) |
| `CELADONGYM_COOLTRAINER_F3` | 2 | `EVENT_BEAT_CELADON_GYM_TRAINER_4` | [`CeladonGymBattleText6`](CeladonGym.md#celadongymbattletext6) | [`CeladonGymEndBattleText6`](CeladonGym.md#celadongymendbattletext6) | [`CeladonGymAfterBattleText6`](CeladonGym.md#celadongymafterbattletext6) |
| `CELADONGYM_BEAUTY3` | 2 | `EVENT_BEAT_CELADON_GYM_TRAINER_5` | [`CeladonGymBattleText7`](CeladonGym.md#celadongymbattletext7) | [`CeladonGymEndBattleText7`](CeladonGym.md#celadongymendbattletext7) | [`CeladonGymAfterBattleText7`](CeladonGym.md#celadongymafterbattletext7) |
| `CELADONGYM_COOLTRAINER_F4` | 3 | `EVENT_BEAT_CELADON_GYM_TRAINER_6` | [`CeladonGymBattleText8`](CeladonGym.md#celadongymbattletext8) | [`CeladonGymEndBattleText8`](CeladonGym.md#celadongymendbattletext8) | [`CeladonGymAfterBattleText8`](CeladonGym.md#celadongymafterbattletext8) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 3, 15 | `GymStatues` | `SPRITE_FACING_UP` |
| 6, 15 | `GymStatues` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/CeladonGym.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CeladonGymErikaPostBattleScript` | 40–44 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `CeladonGymResetScripts` |
| `CeladonGymReceiveTM21` | 47–58 | Texte [`_CeladonGymRainbowBadgeInfoText`](CeladonGym.md#celadongymrainbowbadgeinfotext) · Activer `EVENT_BEAT_ERIKA` · Proposer `TM_MEGA_DRAIN` × 1 → échec : `.BagFull` · Texte [`_CeladonGymReceivedTM21Text`](CeladonGym.md#celadongymreceivedtm21text) + [`_TM21ExplanationText`](CeladonGym.md#tm21explanationtext) · Activer `EVENT_GOT_TM21` · Vers `.gymVictory` |
| `CeladonGymReceiveTM21.BagFull` | 60–62 | Texte [`_CeladonGymTM21NoRoomText`](CeladonGym.md#celadongymtm21noroomtext) |
| `CeladonGymReceiveTM21.gymVictory` | 64–72 | Activer `BIT_RAINBOWBADGE` · Activer `EVENT_BEAT_CELADON_GYM_TRAINER_0` à `EVENT_BEAT_CELADON_GYM_TRAINER_6` |
| `CeladonGymTrainerHeader0` | 91 | `EVENT_BEAT_CELADON_GYM_TRAINER_0` · portée 2 · ouverture, fin, après combat → [`_CeladonGymBattleText2`](CeladonGym.md#celadongymbattletext2) / [`_CeladonGymEndBattleText2`](CeladonGym.md#celadongymendbattletext2) / [`_CeladonGymAfterBattleText2`](CeladonGym.md#celadongymafterbattletext2) |
| `CeladonGymTrainerHeader1` | 93 | `EVENT_BEAT_CELADON_GYM_TRAINER_1` · portée 2 · ouverture, fin, après combat → [`_CeladonGymBattleText3`](CeladonGym.md#celadongymbattletext3) / [`_CeladonGymEndBattleText3`](CeladonGym.md#celadongymendbattletext3) / [`_CeladonGymAfterBattleText3`](CeladonGym.md#celadongymafterbattletext3) |
| `CeladonGymTrainerHeader2` | 95 | `EVENT_BEAT_CELADON_GYM_TRAINER_2` · portée 4 · ouverture, fin, après combat → [`_CeladonGymBattleText4`](CeladonGym.md#celadongymbattletext4) / [`_CeladonGymEndBattleText4`](CeladonGym.md#celadongymendbattletext4) / [`_CeladonGymAfterBattleText4`](CeladonGym.md#celadongymafterbattletext4) |
| `CeladonGymTrainerHeader3` | 97 | `EVENT_BEAT_CELADON_GYM_TRAINER_3` · portée 4 · ouverture, fin, après combat → [`_CeladonGymBattleText5`](CeladonGym.md#celadongymbattletext5) / [`_CeladonGymEndBattleText5`](CeladonGym.md#celadongymendbattletext5) / [`_CeladonGymAfterBattleText5`](CeladonGym.md#celadongymafterbattletext5) |
| `CeladonGymTrainerHeader4` | 99 | `EVENT_BEAT_CELADON_GYM_TRAINER_4` · portée 2 · ouverture, fin, après combat → [`_CeladonGymBattleText6`](CeladonGym.md#celadongymbattletext6) / [`_CeladonGymEndBattleText6`](CeladonGym.md#celadongymendbattletext6) / [`_CeladonGymAfterBattleText6`](CeladonGym.md#celadongymafterbattletext6) |
| `CeladonGymTrainerHeader5` | 101 | `EVENT_BEAT_CELADON_GYM_TRAINER_5` · portée 2 · ouverture, fin, après combat → [`_CeladonGymBattleText7`](CeladonGym.md#celadongymbattletext7) / [`_CeladonGymEndBattleText7`](CeladonGym.md#celadongymendbattletext7) / [`_CeladonGymAfterBattleText7`](CeladonGym.md#celadongymafterbattletext7) |
| `CeladonGymTrainerHeader6` | 103–104 | `EVENT_BEAT_CELADON_GYM_TRAINER_6` · portée 3 · ouverture, fin, après combat → [`_CeladonGymBattleText8`](CeladonGym.md#celadongymbattletext8) / [`_CeladonGymEndBattleText8`](CeladonGym.md#celadongymendbattletext8) / [`_CeladonGymAfterBattleText8`](CeladonGym.md#celadongymafterbattletext8) |
| [`CeladonGymErikaText`](CeladonGym.md#celadongymerikaprebattletext) | 107–114 | Tester `EVENT_BEAT_ERIKA` → inactif au départ : `.beforeBeat` · Tester `EVENT_GOT_TM21` → actif au départ : `.afterBeat` |
| `CeladonGymErikaText.afterBeat` | 116–118 | Texte [`_CeladonGymErikaPostBattleAdviceText`](CeladonGym.md#celadongymerikapostbattleadvicetext) |
| `CeladonGymErikaText.beforeBeat` | 120–136 | Texte [`_CeladonGymErikaPreBattleText`](CeladonGym.md#celadongymerikaprebattletext) · Texte [`_CeladonGymErikaReceivedRainbowBadgeText`](CeladonGym.md#celadongymerikareceivedrainbowbadgetext) · Engager le combat · Suite → `CeladonGymErikaPostBattleScript` |

## Dialogues anglais

### CeladonGymErikaPreBattleText

`_CeladonGymErikaPreBattleText` · [text/CeladonGym.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L1) · `CeladonGymErikaText.PreBattleText`

~~~text
Hello. Lovely
weather isn't it?
It's so pleasant.

...Oh dear...
I must have dozed
off. Welcome.

My name is ERIKA.
I am the LEADER
of CELADON GYM.

I teach the art of
flower arranging.
My POKéMON are of
the grass-type.

Oh, I'm sorry, I
had no idea that
you wished to
challenge me.

Very well, but I
shall not lose.
~~~

### CeladonGymErikaReceivedRainbowBadgeText

`_CeladonGymErikaReceivedRainbowBadgeText` · [text/CeladonGym.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L28) · `CeladonGymErikaText.ReceivedRainbowBadgeText`

~~~text
Oh!
I concede defeat.

You are remarkably
strong.

I must confer you
the RAINBOWBADGE.
~~~

### CeladonGymErikaPostBattleAdviceText

`_CeladonGymErikaPostBattleAdviceText` · [text/CeladonGym.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L39) · `CeladonGymErikaText.PostBattleAdviceText`

~~~text
You are cataloging
POKéMON? I must
say I'm impressed.

I would never
collect POKéMON
if they were
unattractive.
~~~

### CeladonGymRainbowBadgeInfoText

`_CeladonGymRainbowBadgeInfoText` · [text/CeladonGym.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L50) · `CeladonGymRainbowBadgeInfoText`

~~~text
The RAINBOWBADGE
will make POKéMON
up to L50 obey.

It also allows
POKéMON to use
STRENGTH in and
out of battle.

Please also take
this with you.
~~~

### CeladonGymReceivedTM21Text

`_CeladonGymReceivedTM21Text` · [text/CeladonGym.asm:64](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L64) · `CeladonGymReceivedTM21Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### TM21ExplanationText

`_TM21ExplanationText` · [text/CeladonGym.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L71) · `CeladonGymReceivedTM21Text`

~~~text
TM21 contains
MEGA DRAIN.

Half the damage
it inflicts is
drained to heal
your POKéMON!
~~~

### CeladonGymTM21NoRoomText

`_CeladonGymTM21NoRoomText` · [text/CeladonGym.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L83) · `CeladonGymTM21NoRoomText`

~~~text
You should make
room for this.
~~~

### CeladonGymBattleText2

`_CeladonGymBattleText2` · [text/CeladonGym.asm:88](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L88) · `CeladonGymBattleText2`

~~~text
Hey!

You are not
allowed in here!
~~~

### CeladonGymEndBattleText2

`_CeladonGymEndBattleText2` · [text/CeladonGym.asm:95](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L95) · `CeladonGymEndBattleText2`

~~~text
You're
too rough!
~~~

### CeladonGymAfterBattleText2

`_CeladonGymAfterBattleText2` · [text/CeladonGym.asm:100](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L100) · `CeladonGymAfterBattleText2`

~~~text
Bleaah!
I hope ERIKA
wipes you out!
~~~

### CeladonGymBattleText3

`_CeladonGymBattleText3` · [text/CeladonGym.asm:106](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L106) · `CeladonGymBattleText3`

~~~text
I was getting
bored.
~~~

### CeladonGymEndBattleText3

`_CeladonGymEndBattleText3` · [text/CeladonGym.asm:111](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L111) · `CeladonGymEndBattleText3`

~~~text
My
makeup!
~~~

### CeladonGymAfterBattleText3

`_CeladonGymAfterBattleText3` · [text/CeladonGym.asm:116](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L116) · `CeladonGymAfterBattleText3`

~~~text
Grass-type POKéMON
are tough against
the water-type!

They also have an
edge on rock and
ground POKéMON!
~~~

### CeladonGymBattleText4

`_CeladonGymBattleText4` · [text/CeladonGym.asm:126](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L126) · `CeladonGymBattleText4`

~~~text
Aren't you the
peeping Tom?
~~~

### CeladonGymEndBattleText4

`_CeladonGymEndBattleText4` · [text/CeladonGym.asm:131](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L131) · `CeladonGymEndBattleText4`

~~~text
I'm
in shock!
~~~

### CeladonGymAfterBattleText4

`_CeladonGymAfterBattleText4` · [text/CeladonGym.asm:136](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L136) · `CeladonGymAfterBattleText4`

~~~text
Oh, you weren't
peeping? We get a
lot of gawkers!
~~~

### CeladonGymBattleText5

`_CeladonGymBattleText5` · [text/CeladonGym.asm:142](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L142) · `CeladonGymBattleText5`

~~~text
Look at my grass
POKéMON!

They're so easy
to raise!
~~~

### CeladonGymEndBattleText5

`_CeladonGymEndBattleText5` · [text/CeladonGym.asm:150](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L150) · `CeladonGymEndBattleText5`

~~~text
No!
~~~

### CeladonGymAfterBattleText5

`_CeladonGymAfterBattleText5` · [text/CeladonGym.asm:154](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L154) · `CeladonGymAfterBattleText5`

~~~text
We only use grass-
type POKéMON at
our GYM!

We also use them
for making flower
arrangements!
~~~

### CeladonGymBattleText6

`_CeladonGymBattleText6` · [text/CeladonGym.asm:164](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L164) · `CeladonGymBattleText6`

~~~text
Don't bring any
bugs or fire
POKéMON in here!
~~~

### CeladonGymEndBattleText6

`_CeladonGymEndBattleText6` · [text/CeladonGym.asm:170](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L170) · `CeladonGymEndBattleText6`

~~~text
Oh!
You!
~~~

### CeladonGymAfterBattleText6

`_CeladonGymAfterBattleText6` · [text/CeladonGym.asm:175](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L175) · `CeladonGymAfterBattleText6`

~~~text
Our LEADER, ERIKA,
might be quiet,
but she's also
very skilled!
~~~

### CeladonGymBattleText7

`_CeladonGymBattleText7` · [text/CeladonGym.asm:182](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L182) · `CeladonGymBattleText7`

~~~text
Pleased to meet
you. My hobby is
POKéMON training.
~~~

### CeladonGymEndBattleText7

`_CeladonGymEndBattleText7` · [text/CeladonGym.asm:188](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L188) · `CeladonGymEndBattleText7`

~~~text
Oh!
Splendid!
~~~

### CeladonGymAfterBattleText7

`_CeladonGymAfterBattleText7` · [text/CeladonGym.asm:193](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L193) · `CeladonGymAfterBattleText7`

~~~text
I have a blind
date coming up.
I have to learn
to be polite.
~~~

### CeladonGymBattleText8

`_CeladonGymBattleText8` · [text/CeladonGym.asm:200](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L200) · `CeladonGymBattleText8`

~~~text
Welcome to
CELADON GYM!

You better not
underestimate
girl power!
~~~

### CeladonGymEndBattleText8

`_CeladonGymEndBattleText8` · [text/CeladonGym.asm:209](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L209) · `CeladonGymEndBattleText8`

~~~text
Oh!
Beaten!
~~~

### CeladonGymAfterBattleText8

`_CeladonGymAfterBattleText8` · [text/CeladonGym.asm:214](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L214) · `CeladonGymAfterBattleText8`

~~~text
I didn't bring my
best POKéMON!

Wait 'til next
time!
~~~

## Accès et passages

Sources · `data/maps/objects/CeladonGym.asm` et `data/maps/headers/CeladonGym.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 17 | Retour dynamique (`LAST_MAP`) | 7 |
| 2 | 5, 17 | Retour dynamique (`LAST_MAP`) | 7 |
