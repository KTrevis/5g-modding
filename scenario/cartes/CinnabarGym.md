# CinnabarGym

[Cramois'Île](../cramois-ile.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 3 | `CINNABARGYM_BLAINE` | Fixe, sud | `TEXT_CINNABARGYM_BLAINE` | [`CinnabarGymBlaineText`](CinnabarGym.md#cinnabargymblaineprebattletext) |
| 17, 2 | `CINNABARGYM_SUPER_NERD1` | Fixe, sud | `TEXT_CINNABARGYM_SUPER_NERD1` | [`CinnabarGymSuperNerd1`](CinnabarGym.md#cinnabargymsupernerd1battletext) |
| 17, 8 | `CINNABARGYM_SUPER_NERD2` | Fixe, sud | `TEXT_CINNABARGYM_SUPER_NERD2` | [`CinnabarGymSuperNerd2`](CinnabarGym.md#cinnabargymsupernerd2battletext) |
| 11, 4 | `CINNABARGYM_SUPER_NERD3` | Fixe, sud | `TEXT_CINNABARGYM_SUPER_NERD3` | [`CinnabarGymSuperNerd3`](CinnabarGym.md#cinnabargymsupernerd3battletext) |
| 11, 8 | `CINNABARGYM_SUPER_NERD4` | Fixe, sud | `TEXT_CINNABARGYM_SUPER_NERD4` | [`CinnabarGymSuperNerd4`](CinnabarGym.md#cinnabargymsupernerd4battletext) |
| 11, 14 | `CINNABARGYM_SUPER_NERD5` | Fixe, sud | `TEXT_CINNABARGYM_SUPER_NERD5` | [`CinnabarGymSuperNerd5`](CinnabarGym.md#cinnabargymsupernerd5battletext) |
| 3, 14 | `CINNABARGYM_SUPER_NERD6` | Fixe, sud | `TEXT_CINNABARGYM_SUPER_NERD6` | [`CinnabarGymSuperNerd6`](CinnabarGym.md#cinnabargymsupernerd6battletext) |
| 3, 8 | `CINNABARGYM_SUPER_NERD7` | Fixe, sud | `TEXT_CINNABARGYM_SUPER_NERD7` | [`CinnabarGymSuperNerd7`](CinnabarGym.md#cinnabargymsupernerd7battletext) |
| 16, 13 | `CINNABARGYM_GYM_GUIDE` | Fixe, sud | `TEXT_CINNABARGYM_GYM_GUIDE` | [`CinnabarGymGymGuideText`](CinnabarGym.md#cinnabargymgymguidechampinmakingtext) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `CINNABARGYM_BLAINE` | `OPP_BLAINE` 1 | Growlithe 42, Ponyta 40, Rapidash 42, Arcanine 47 |
| `CINNABARGYM_SUPER_NERD1` | `OPP_SUPER_NERD` 9 | Vulpix 36, Vulpix 36, Ninetales 36 |
| `CINNABARGYM_SUPER_NERD2` | `OPP_BURGLAR` 4 | Growlithe 36, Vulpix 36, Ninetales 36 |
| `CINNABARGYM_SUPER_NERD3` | `OPP_SUPER_NERD` 10 | Ponyta 34, Charmander 34, Vulpix 34, Growlithe 34 |
| `CINNABARGYM_SUPER_NERD4` | `OPP_BURGLAR` 5 | Ponyta 41 |
| `CINNABARGYM_SUPER_NERD5` | `OPP_SUPER_NERD` 11 | Rapidash 41 |
| `CINNABARGYM_SUPER_NERD6` | `OPP_BURGLAR` 6 | Vulpix 37, Growlithe 37 |
| `CINNABARGYM_SUPER_NERD7` | `OPP_SUPER_NERD` 12 | Growlithe 37, Vulpix 37 |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 17, 13 | `GymStatues` | `SPRITE_FACING_UP` |
| 15, 7 | `PrintCinnabarQuiz` | `(FALSE << 4) \| 1` |
| 10, 1 | `PrintCinnabarQuiz` | `(TRUE  << 4) \| 2` |
| 9, 7 | `PrintCinnabarQuiz` | `(TRUE  << 4) \| 3` |
| 9, 13 | `PrintCinnabarQuiz` | `(TRUE  << 4) \| 4` |
| 1, 13 | `PrintCinnabarQuiz` | `(FALSE << 4) \| 5` |
| 1, 7 | `PrintCinnabarQuiz` | `(TRUE  << 4) \| 6` |

## Conditions et déroulement

### `scripts/CinnabarGym.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CinnabarGymSetMapAndTiles` | 9–19 | Effacer `EVENT_2A7` |
| `CinnabarGymDefaultScript` | 53–62 | Comparer à `CINNABARGYM_SUPER_NERD3` → différent : `.not_super_nerd3` · Orientation `PLAYER_DIR_DOWN` · Vers `.MoveSprite` |
| `CinnabarGymDefaultScript.not_super_nerd3` | 64–66 | Orientation `PLAYER_DIR_RIGHT` |
| `CinnabarGymDefaultScript.MoveSprite` | 68–72 | Déplacer le PNJ · Suite → `CinnabarGymGetOpponentTextScript` |
| `MovementNpcToLeftAndUp` | 75–77 | PNJ ← ↑ |
| `MovementNpcToLeft` | 80–81 | PNJ ← |
| `CinnabarGymOpenGateScript` | 98–114 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `CinnabarGymResetScripts` · Si non nul → `.no_sound` |
| `CinnabarGymOpenGateScript.no_sound` | 116–137 | Suite → `CinnabarGymDefaultScript` |
| `CinnabarGymBlainePostBattleScript` | 140–144 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `CinnabarGymResetScripts` |
| `CinnabarGymReceiveTM38` | 147–158 | Texte [`_CinnabarGymBlaineVolcanoBadgeInfoText`](CinnabarGym.md#cinnabargymblainevolcanobadgeinfotext) · Activer `EVENT_BEAT_BLAINE` · Proposer `TM_FIRE_BLAST` × 1 → échec : `.BagFull` · Texte [`_CinnabarGymBlaineReceivedTM38Text`](CinnabarGym.md#cinnabargymblainereceivedtm38text) + [`_CinnabarGymBlaineTM38ExplanationText`](CinnabarGym.md#cinnabargymblainetm38explanationtext) · Activer `EVENT_GOT_TM38` · Vers `.gymVictory` |
| `CinnabarGymReceiveTM38.BagFull` | 160–162 | Texte [`_CinnabarGymBlaineTM38NoRoomText`](CinnabarGym.md#cinnabargymblainetm38noroomtext) |
| `CinnabarGymReceiveTM38.gymVictory` | 164–175 | Activer `BIT_VOLCANOBADGE` · Activer `EVENT_BEAT_CINNABAR_GYM_TRAINER_0` à `EVENT_BEAT_CINNABAR_GYM_TRAINER_6` |
| `CinnabarGymStartBattleScript` | 193–204 | Engager le combat · Comparer `wSpriteIndex` à `CINNABARGYM_BLAINE` → égal : `.blaine` · Suite → `CinnabarGymOpenGateScript` · Vers `.not_blaine` |
| `CinnabarGymStartBattleScript.blaine` | 206 | Suite → `CinnabarGymBlainePostBattleScript` |
| [`CinnabarGymBlaineText`](CinnabarGym.md#cinnabargymblaineprebattletext) | 213–220 | Tester `EVENT_BEAT_BLAINE` → inactif au départ : `.beforeBeat` · Tester `EVENT_GOT_TM38` → actif au départ : `.afterBeat` |
| `CinnabarGymBlaineText.afterBeat` | 222–224 | Texte [`_CinnabarGymBlainePostBattleAdviceText`](CinnabarGym.md#cinnabargymblainepostbattleadvicetext) |
| `CinnabarGymBlaineText.beforeBeat` | 226–233 | Texte [`_CinnabarGymBlainePreBattleText`](CinnabarGym.md#cinnabargymblaineprebattletext) · Texte [`_CinnabarGymBlaineReceivedVolcanoBadgeText`](CinnabarGym.md#cinnabargymblainereceivedvolcanobadgetext) · Vers `CinnabarGymStartBattleScript` |
| [`CinnabarGymSuperNerd1`](CinnabarGym.md#cinnabargymsupernerd1battletext) | 264–273 | Tester `EVENT_BEAT_CINNABAR_GYM_TRAINER_0` → actif au départ : `.defeated` · Texte [`_CinnabarGymSuperNerd1BattleText`](CinnabarGym.md#cinnabargymsupernerd1battletext) · Texte [`_CinnabarGymSuperNerd1EndBattleText`](CinnabarGym.md#cinnabargymsupernerd1endbattletext) · Vers `CinnabarGymStartBattleScript` |
| `CinnabarGymSuperNerd1.defeated` | 275–277 | Texte [`_CinnabarGymSuperNerd1AfterBattleText`](CinnabarGym.md#cinnabargymsupernerd1afterbattletext) |
| [`CinnabarGymSuperNerd2`](CinnabarGym.md#cinnabargymsupernerd2battletext) | 292–301 | Tester `EVENT_BEAT_CINNABAR_GYM_TRAINER_1` → actif au départ : `.defeated` · Texte [`_CinnabarGymSuperNerd2BattleText`](CinnabarGym.md#cinnabargymsupernerd2battletext) · Texte [`_CinnabarGymSuperNerd2EndBattleText`](CinnabarGym.md#cinnabargymsupernerd2endbattletext) · Vers `CinnabarGymStartBattleScript` |
| `CinnabarGymSuperNerd2.defeated` | 303–305 | Texte [`_CinnabarGymSuperNerd2AfterBattleText`](CinnabarGym.md#cinnabargymsupernerd2afterbattletext) |
| [`CinnabarGymSuperNerd3`](CinnabarGym.md#cinnabargymsupernerd3battletext) | 320–329 | Tester `EVENT_BEAT_CINNABAR_GYM_TRAINER_2` → actif au départ : `.defeated` · Texte [`_CinnabarGymSuperNerd3BattleText`](CinnabarGym.md#cinnabargymsupernerd3battletext) · Texte [`_CinnabarGymSuperNerd3EndBattleText`](CinnabarGym.md#cinnabargymsupernerd3endbattletext) · Vers `CinnabarGymStartBattleScript` |
| `CinnabarGymSuperNerd3.defeated` | 331–333 | Texte [`_CinnabarGymSuperNerd3AfterBattleText`](CinnabarGym.md#cinnabargymsupernerd3afterbattletext) |
| [`CinnabarGymSuperNerd4`](CinnabarGym.md#cinnabargymsupernerd4battletext) | 348–357 | Tester `EVENT_BEAT_CINNABAR_GYM_TRAINER_3` → actif au départ : `.defeated` · Texte [`_CinnabarGymSuperNerd4BattleText`](CinnabarGym.md#cinnabargymsupernerd4battletext) · Texte [`_CinnabarGymSuperNerd4EndBattleText`](CinnabarGym.md#cinnabargymsupernerd4endbattletext) · Vers `CinnabarGymStartBattleScript` |
| `CinnabarGymSuperNerd4.defeated` | 359–361 | Texte [`_CinnabarGymSuperNerd4AfterBattleText`](CinnabarGym.md#cinnabargymsupernerd4afterbattletext) |
| [`CinnabarGymSuperNerd5`](CinnabarGym.md#cinnabargymsupernerd5battletext) | 376–385 | Tester `EVENT_BEAT_CINNABAR_GYM_TRAINER_4` → actif au départ : `.defeated` · Texte [`_CinnabarGymSuperNerd5BattleText`](CinnabarGym.md#cinnabargymsupernerd5battletext) · Texte [`_CinnabarGymSuperNerd5EndBattleText`](CinnabarGym.md#cinnabargymsupernerd5endbattletext) · Vers `CinnabarGymStartBattleScript` |
| `CinnabarGymSuperNerd5.defeated` | 387–389 | Texte [`_CinnabarGymSuperNerd5AfterBattleText`](CinnabarGym.md#cinnabargymsupernerd5afterbattletext) |
| [`CinnabarGymSuperNerd6`](CinnabarGym.md#cinnabargymsupernerd6battletext) | 404–413 | Tester `EVENT_BEAT_CINNABAR_GYM_TRAINER_5` → actif au départ : `.defeated` · Texte [`_CinnabarGymSuperNerd6BattleText`](CinnabarGym.md#cinnabargymsupernerd6battletext) · Texte [`_CinnabarGymSuperNerd6EndBattleText`](CinnabarGym.md#cinnabargymsupernerd6endbattletext) · Vers `CinnabarGymStartBattleScript` |
| `CinnabarGymSuperNerd6.defeated` | 415–417 | Texte [`_CinnabarGymSuperNerd6AfterBattleText`](CinnabarGym.md#cinnabargymsupernerd6afterbattletext) |
| [`CinnabarGymSuperNerd7`](CinnabarGym.md#cinnabargymsupernerd7battletext) | 432–441 | Tester `EVENT_BEAT_CINNABAR_GYM_TRAINER_6` → actif au départ : `.defeated` · Texte [`_CinnabarGymSuperNerd7BattleText`](CinnabarGym.md#cinnabargymsupernerd7battletext) · Texte [`_CinnabarGymSuperNerd7EndBattleText`](CinnabarGym.md#cinnabargymsupernerd7endbattletext) · Vers `CinnabarGymStartBattleScript` |
| `CinnabarGymSuperNerd7.defeated` | 443–445 | Texte [`_CinnabarGymSuperNerd7AfterBattleText`](CinnabarGym.md#cinnabargymsupernerd7afterbattletext) |
| [`CinnabarGymGymGuideText`](CinnabarGym.md#cinnabargymgymguidechampinmakingtext) | 460–464 | Tester `EVENT_BEAT_BLAINE` → actif au départ : `.afterBeat` · Texte [`_CinnabarGymGymGuideChampInMakingText`](CinnabarGym.md#cinnabargymgymguidechampinmakingtext) |
| `CinnabarGymGymGuideText.afterBeat` | 466 | Texte [`_CinnabarGymGymGuideBeatBlaineText`](CinnabarGym.md#cinnabargymgymguidebeatblainetext) |

## Dialogues anglais

### CinnabarGymBlainePreBattleText

`_CinnabarGymBlainePreBattleText` · [text/CinnabarGym.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L1) · `CinnabarGymBlaineText.PreBattleText`

~~~text
Hah!

I am BLAINE! I
am the LEADER of
CINNABAR GYM!

My fiery POKéMON
will incinerate
all challengers!

Hah! You better
have BURN HEAL!
~~~

### CinnabarGymBlaineReceivedVolcanoBadgeText

`_CinnabarGymBlaineReceivedVolcanoBadgeText` · [text/CinnabarGym.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L16) · `CinnabarGymBlaineText.ReceivedVolcanoBadgeText`

~~~text
I have
burnt out!

You have earned
the VOLCANOBADGE!
~~~

### CinnabarGymBlainePostBattleAdviceText

`_CinnabarGymBlainePostBattleAdviceText` · [text/CinnabarGym.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L24) · `CinnabarGymBlaineText.PostBattleAdviceText`

~~~text
FIRE BLAST is the
ultimate fire
technique!

Don't waste it on
water POKéMON!
~~~

### CinnabarGymBlaineVolcanoBadgeInfoText

`_CinnabarGymBlaineVolcanoBadgeInfoText` · [text/CinnabarGym.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L33) · `CinnabarGymBlaineVolcanoBadgeInfoText`

~~~text
Hah!

The VOLCANOBADGE
heightens the
SPECIAL abilities
of your POKéMON!

Here, you can
have this too!
~~~

### CinnabarGymBlaineReceivedTM38Text

`_CinnabarGymBlaineReceivedTM38Text` · [text/CinnabarGym.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L45) · `CinnabarGymBlaineReceivedTM38Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### CinnabarGymBlaineTM38ExplanationText

`_CinnabarGymBlaineTM38ExplanationText` · [text/CinnabarGym.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L52) · `CinnabarGymBlaineReceivedTM38Text`

~~~text
TM38 contains
FIRE BLAST!

Teach it to fire-
type POKéMON!

CHARMELEON or
PONYTA would be
good bets!
~~~

### CinnabarGymBlaineTM38NoRoomText

`_CinnabarGymBlaineTM38NoRoomText` · [text/CinnabarGym.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L66) · `CinnabarGymBlaineTM38NoRoomText`

~~~text
Make room for my
gift!
~~~

### CinnabarGymSuperNerd1BattleText

`_CinnabarGymSuperNerd1BattleText` · [text/CinnabarGym.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L71) · `CinnabarGymSuperNerd1.BattleText`

~~~text
Do you know how
hot POKéMON fire
breath can get?
~~~

### CinnabarGymSuperNerd1EndBattleText

`_CinnabarGymSuperNerd1EndBattleText` · [text/CinnabarGym.asm:77](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L77) · `CinnabarGymSuperNerd1.EndBattleText`

~~~text
Yow!
Hot, hot, hot!
~~~

### CinnabarGymSuperNerd1AfterBattleText

`_CinnabarGymSuperNerd1AfterBattleText` · [text/CinnabarGym.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L82) · `CinnabarGymSuperNerd1.AfterBattleText`

~~~text
Fire, or to be
more precise,
combustion...

Blah, blah, blah,
blah...
~~~

### CinnabarGymSuperNerd2BattleText

`_CinnabarGymSuperNerd2BattleText` · [text/CinnabarGym.asm:91](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L91) · `CinnabarGymSuperNerd2.BattleText`

~~~text
I was a thief, but
I became straight
as a trainer!
~~~

### CinnabarGymSuperNerd2EndBattleText

`_CinnabarGymSuperNerd2EndBattleText` · [text/CinnabarGym.asm:97](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L97) · `CinnabarGymSuperNerd2.EndBattleText`

~~~text
I
surrender!
~~~

### CinnabarGymSuperNerd2AfterBattleText

`_CinnabarGymSuperNerd2AfterBattleText` · [text/CinnabarGym.asm:102](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L102) · `CinnabarGymSuperNerd2.AfterBattleText`

~~~text
I can't help
stealing other
people's POKéMON!
~~~

### CinnabarGymSuperNerd3BattleText

`_CinnabarGymSuperNerd3BattleText` · [text/CinnabarGym.asm:108](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L108) · `CinnabarGymSuperNerd3.BattleText`

~~~text
You can't win!
I have studied
POKéMON totally!
~~~

### CinnabarGymSuperNerd3EndBattleText

`_CinnabarGymSuperNerd3EndBattleText` · [text/CinnabarGym.asm:114](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L114) · `CinnabarGymSuperNerd3.EndBattleText`

~~~text
Waah!
My studies!
~~~

### CinnabarGymSuperNerd3AfterBattleText

`_CinnabarGymSuperNerd3AfterBattleText` · [text/CinnabarGym.asm:119](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L119) · `CinnabarGymSuperNerd3.AfterBattleText`

~~~text
My theories are
too complicated
for you!
~~~

### CinnabarGymSuperNerd4BattleText

`_CinnabarGymSuperNerd4BattleText` · [text/CinnabarGym.asm:125](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L125) · `CinnabarGymSuperNerd4.BattleText`

~~~text
I just like using
fire POKéMON!
~~~

### CinnabarGymSuperNerd4EndBattleText

`_CinnabarGymSuperNerd4EndBattleText` · [text/CinnabarGym.asm:130](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L130) · `CinnabarGymSuperNerd4.EndBattleText`

~~~text
Too hot
to handle!
~~~

### CinnabarGymSuperNerd4AfterBattleText

`_CinnabarGymSuperNerd4AfterBattleText` · [text/CinnabarGym.asm:135](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L135) · `CinnabarGymSuperNerd4.AfterBattleText`

~~~text
I wish there was
a thief POKéMON!
I'd use that!
~~~

### CinnabarGymSuperNerd5BattleText

`_CinnabarGymSuperNerd5BattleText` · [text/CinnabarGym.asm:141](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L141) · `CinnabarGymSuperNerd5.BattleText`

~~~text
I know why BLAINE
became a trainer!
~~~

### CinnabarGymSuperNerd5EndBattleText

`_CinnabarGymSuperNerd5EndBattleText` · [text/CinnabarGym.asm:146](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L146) · `CinnabarGymSuperNerd5.EndBattleText`

~~~text
Ow!
~~~

### CinnabarGymSuperNerd5AfterBattleText

`_CinnabarGymSuperNerd5AfterBattleText` · [text/CinnabarGym.asm:150](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L150) · `CinnabarGymSuperNerd5.AfterBattleText`

~~~text
BLAINE was lost
in the mountains
when a fiery bird
POKéMON appeared.

Its light enabled
BLAINE to find
his way down!
~~~

### CinnabarGymSuperNerd6BattleText

`_CinnabarGymSuperNerd6BattleText` · [text/CinnabarGym.asm:161](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L161) · `CinnabarGymSuperNerd6.BattleText`

~~~text
I've been to many
GYMs, but this is
my favorite!
~~~

### CinnabarGymSuperNerd6EndBattleText

`_CinnabarGymSuperNerd6EndBattleText` · [text/CinnabarGym.asm:167](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L167) · `CinnabarGymSuperNerd6.EndBattleText`

~~~text
Yowza!
Too hot!
~~~

### CinnabarGymSuperNerd6AfterBattleText

`_CinnabarGymSuperNerd6AfterBattleText` · [text/CinnabarGym.asm:172](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L172) · `CinnabarGymSuperNerd6.AfterBattleText`

~~~text
Us fire POKéMON
fans like PONYTA
and NINETALES!
~~~

### CinnabarGymSuperNerd7BattleText

`_CinnabarGymSuperNerd7BattleText` · [text/CinnabarGym.asm:178](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L178) · `CinnabarGymSuperNerd7.BattleText`

~~~text
Fire is weak
against H2O!
~~~

### CinnabarGymSuperNerd7EndBattleText

`_CinnabarGymSuperNerd7EndBattleText` · [text/CinnabarGym.asm:183](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L183) · `CinnabarGymSuperNerd7.EndBattleText`

~~~text
Oh!
Snuffed out!
~~~

### CinnabarGymSuperNerd7AfterBattleText

`_CinnabarGymSuperNerd7AfterBattleText` · [text/CinnabarGym.asm:188](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L188) · `CinnabarGymSuperNerd7.AfterBattleText`

~~~text
Water beats fire!
But, fire melts
ice POKéMON!
~~~

### CinnabarGymGymGuideChampInMakingText

`_CinnabarGymGymGuideChampInMakingText` · [text/CinnabarGym.asm:194](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L194) · `CinnabarGymGymGuideText.ChampInMakingText`

~~~text
Yo! Champ in
making!

The hot-headed
BLAINE is a fire
POKéMON pro!

Douse his spirits
with water!

You better take
some BURN HEALs!
~~~

### CinnabarGymGymGuideBeatBlaineText

`_CinnabarGymGymGuideBeatBlaineText` · [text/CinnabarGym.asm:209](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarGym.asm#L209) · `CinnabarGymGymGuideText.BeatBlaineText`

~~~text
<PLAYER>! You beat
that fire brand!
~~~

## Accès et passages

Sources · `data/maps/objects/CinnabarGym.asm` et `data/maps/headers/CinnabarGym.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 16, 17 | Retour dynamique (`LAST_MAP`) | 2 |
| 2 | 17, 17 | Retour dynamique (`LAST_MAP`) | 2 |
