# Route24

[Cap d'Azuria](../cap-azuria.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 11, 15 | `ROUTE24_COOLTRAINER_M1` · visible au départ (`TOGGLE_NUGGET_BRIDGE_GUY`) | Fixe, ouest | `TEXT_ROUTE24_COOLTRAINER_M1` | [`Route24CooltrainerM1Text`](Route24.md#route24cooltrainerm1youbeatourcontesttext) |
| 5, 20 | `ROUTE24_COOLTRAINER_M2` | Fixe, nord | `TEXT_ROUTE24_COOLTRAINER_M2` | `Route24CooltrainerM2Text` |
| 11, 19 | `ROUTE24_COOLTRAINER_M3` | Fixe, ouest | `TEXT_ROUTE24_COOLTRAINER_M3` | `Route24CooltrainerM3Text` |
| 10, 22 | `ROUTE24_COOLTRAINER_F1` | Fixe, est | `TEXT_ROUTE24_COOLTRAINER_F1` | `Route24CooltrainerF1Text` |
| 11, 25 | `ROUTE24_YOUNGSTER1` | Fixe, ouest | `TEXT_ROUTE24_YOUNGSTER1` | `Route24Youngster1Text` |
| 10, 28 | `ROUTE24_COOLTRAINER_F2` | Fixe, est | `TEXT_ROUTE24_COOLTRAINER_F2` | `Route24CooltrainerF2Text` |
| 11, 31 | `ROUTE24_YOUNGSTER2` | Fixe, ouest | `TEXT_ROUTE24_YOUNGSTER2` | `Route24Youngster2Text` |
| 10, 5 | `ROUTE24_TM_THUNDER_WAVE` · visible au départ (`TOGGLE_ROUTE_24_ITEM`) · objet `TM_THUNDER_WAVE` | Fixe, sans direction imposée | `TEXT_ROUTE24_TM_THUNDER_WAVE` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `ROUTE24_COOLTRAINER_M1` | `OPP_ROCKET` 6 | Ekans 15, Zubat 15 |
| `ROUTE24_COOLTRAINER_M2` | `OPP_JR_TRAINER_M` 2 | Rattata 14, Ekans 14 |
| `ROUTE24_COOLTRAINER_M3` | `OPP_JR_TRAINER_M` 3 | Mankey 18 |
| `ROUTE24_COOLTRAINER_F1` | `OPP_LASS` 7 | Pidgey 16, Nidoran F 16 |
| `ROUTE24_YOUNGSTER1` | `OPP_YOUNGSTER` 4 | Rattata 14, Ekans 14, Zubat 14 |
| `ROUTE24_COOLTRAINER_F2` | `OPP_LASS` 8 | Pidgey 14, Nidoran F 14 |
| `ROUTE24_YOUNGSTER2` | `OPP_BUG_CATCHER` 9 | Caterpie 14, Weedle 14 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `ROUTE24_COOLTRAINER_M2` | 4 | `EVENT_BEAT_ROUTE_24_TRAINER_0` | [`Route24CooltrainerM2BattleText`](Route24.md#route24cooltrainerm2battletext) | [`Route24CooltrainerM2EndBattleText`](Route24.md#route24cooltrainerm2endbattletext) | [`Route24CooltrainerM2AfterBattleText`](Route24.md#route24cooltrainerm2afterbattletext) |
| `ROUTE24_COOLTRAINER_M3` | 1 | `EVENT_BEAT_ROUTE_24_TRAINER_1` | [`Route24CooltrainerM3BattleText`](Route24.md#route24cooltrainerm3battletext) | [`Route24CooltrainerM3EndBattleText`](Route24.md#route24cooltrainerm3endbattletext) | [`Route24CooltrainerM3AfterBattleText`](Route24.md#route24cooltrainerm3afterbattletext) |
| `ROUTE24_COOLTRAINER_F1` | 1 | `EVENT_BEAT_ROUTE_24_TRAINER_2` | [`Route24CooltrainerF1BattleText`](Route24.md#route24cooltrainerf1battletext) | [`Route24CooltrainerF1EndBattleText`](Route24.md#route24cooltrainerf1endbattletext) | [`Route24CooltrainerF1AfterBattleText`](Route24.md#route24cooltrainerf1afterbattletext) |
| `ROUTE24_YOUNGSTER1` | 1 | `EVENT_BEAT_ROUTE_24_TRAINER_3` | [`Route24Youngster1BattleText`](Route24.md#route24youngster1battletext) | [`Route24Youngster1EndBattleText`](Route24.md#route24youngster1endbattletext) | [`Route24Youngster1AfterBattleText`](Route24.md#route24youngster1afterbattletext) |
| `ROUTE24_COOLTRAINER_F2` | 1 | `EVENT_BEAT_ROUTE_24_TRAINER_4` | [`Route24CooltrainerF2BattleText`](Route24.md#route24cooltrainerf2battletext) | [`Route24CooltrainerF2EndBattleText`](Route24.md#route24cooltrainerf2endbattletext) | [`Route24CooltrainerF2AfterBattleText`](Route24.md#route24cooltrainerf2afterbattletext) |
| `ROUTE24_YOUNGSTER2` | 1 | `EVENT_BEAT_ROUTE_24_TRAINER_5` | [`Route24Youngster2BattleText`](Route24.md#route24youngster2battletext) | [`Route24Youngster2EndBattleText`](Route24.md#route24youngster2endbattletext) | [`Route24Youngster2AfterBattleText`](Route24.md#route24youngster2afterbattletext) |

## Conditions et déroulement

### `scripts/Route24.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route24DefaultScript` | 26–46 | Tester `EVENT_GOT_NUGGET` → actif au départ : `CheckFightingMapTrainers` · Voir `.PlayerCoordsArray` · Tester la position → hors zone : `CheckFightingMapTrainers` · Texte [`Route24CooltrainerM1Text`](Route24.md#route24cooltrainerm1youbeatourcontesttext) · Tester puis effacer `EVENT_NUGGET_REWARD_AVAILABLE` → inactif au départ : retour · Direction `PAD_DOWN` |
| `Route24DefaultScript` | 26–46 | Marche imposée · Suite → `Route24PlayerMovingScript` |
| `Route24DefaultScript.PlayerCoordsArray` | 49–50 | Cases (10, 15) |
| `Route24PlayerMovingScript` | 53–60 | Suite → `Route24DefaultScript` |
| `Route24AfterRocketBattleScript` | 63–78 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `Route24SetDefaultScript` · Activer `EVENT_BEAT_ROUTE24_ROCKET` · Texte [`Route24CooltrainerM1Text`](Route24.md#route24cooltrainerm1youbeatourcontesttext) · Suite → `Route24DefaultScript` |
| `Route24TrainerHeader0` | 94 | `EVENT_BEAT_ROUTE_24_TRAINER_0` · portée 4 · ouverture, fin, après combat → [`_Route24CooltrainerM2BattleText`](Route24.md#route24cooltrainerm2battletext) / [`_Route24CooltrainerM2EndBattleText`](Route24.md#route24cooltrainerm2endbattletext) / [`_Route24CooltrainerM2AfterBattleText`](Route24.md#route24cooltrainerm2afterbattletext) |
| `Route24TrainerHeader1` | 96 | `EVENT_BEAT_ROUTE_24_TRAINER_1` · portée 1 · ouverture, fin, après combat → [`_Route24CooltrainerM3BattleText`](Route24.md#route24cooltrainerm3battletext) / [`_Route24CooltrainerM3EndBattleText`](Route24.md#route24cooltrainerm3endbattletext) / [`_Route24CooltrainerM3AfterBattleText`](Route24.md#route24cooltrainerm3afterbattletext) |
| `Route24TrainerHeader2` | 98 | `EVENT_BEAT_ROUTE_24_TRAINER_2` · portée 1 · ouverture, fin, après combat → [`_Route24CooltrainerF1BattleText`](Route24.md#route24cooltrainerf1battletext) / [`_Route24CooltrainerF1EndBattleText`](Route24.md#route24cooltrainerf1endbattletext) / [`_Route24CooltrainerF1AfterBattleText`](Route24.md#route24cooltrainerf1afterbattletext) |
| `Route24TrainerHeader3` | 100 | `EVENT_BEAT_ROUTE_24_TRAINER_3` · portée 1 · ouverture, fin, après combat → [`_Route24Youngster1BattleText`](Route24.md#route24youngster1battletext) / [`_Route24Youngster1EndBattleText`](Route24.md#route24youngster1endbattletext) / [`_Route24Youngster1AfterBattleText`](Route24.md#route24youngster1afterbattletext) |
| `Route24TrainerHeader4` | 102 | `EVENT_BEAT_ROUTE_24_TRAINER_4` · portée 1 · ouverture, fin, après combat → [`_Route24CooltrainerF2BattleText`](Route24.md#route24cooltrainerf2battletext) / [`_Route24CooltrainerF2EndBattleText`](Route24.md#route24cooltrainerf2endbattletext) / [`_Route24CooltrainerF2AfterBattleText`](Route24.md#route24cooltrainerf2afterbattletext) |
| `Route24TrainerHeader5` | 104–105 | `EVENT_BEAT_ROUTE_24_TRAINER_5` · portée 1 · ouverture, fin, après combat → [`_Route24Youngster2BattleText`](Route24.md#route24youngster2battletext) / [`_Route24Youngster2EndBattleText`](Route24.md#route24youngster2endbattletext) / [`_Route24Youngster2AfterBattleText`](Route24.md#route24youngster2afterbattletext) |
| [`Route24CooltrainerM1Text`](Route24.md#route24cooltrainerm1youbeatourcontesttext) | 108–137 | Effacer `EVENT_NUGGET_REWARD_AVAILABLE` · Tester `EVENT_GOT_NUGGET` → actif au départ : `.got_item` · Texte [`_Route24CooltrainerM1YouBeatOurContestText`](Route24.md#route24cooltrainerm1youbeatourcontesttext) + [`_Route24CooltrainerM1YouJustEarnedAPrizeText`](Route24.md#route24cooltrainerm1youjustearnedaprizetext) · Proposer `NUGGET` × 1 → échec : `.bag_full` · Activer `EVENT_GOT_NUGGET` · Texte [`_Route24CooltrainerM1ReceivedNuggetText`](Route24.md#route24cooltrainerm1receivednuggettext) |
| [`Route24CooltrainerM1Text`](Route24.md#route24cooltrainerm1youbeatourcontesttext) | 108–137 | Texte [`_Route24CooltrainerM1JoinTeamRocketText`](Route24.md#route24cooltrainerm1jointeamrockettext) · Texte [`_Route24CooltrainerM1DefeatedText`](Route24.md#route24cooltrainerm1defeatedtext) · Engager le combat · Suite → `Route24AfterRocketBattleScript` |
| `Route24CooltrainerM1Text.got_item` | 139–141 | Texte [`_Route24CooltrainerM1YouCouldBecomeATopLeaderText`](Route24.md#route24cooltrainerm1youcouldbecomeatopleadertext) |
| `Route24CooltrainerM1Text.bag_full` | 143–146 | Texte [`_Route24CooltrainerM1NoRoomText`](Route24.md#route24cooltrainerm1noroomtext) · Activer `EVENT_NUGGET_REWARD_AVAILABLE` |

## Dialogues anglais

### Route24CooltrainerM1YouBeatOurContestText

`_Route24CooltrainerM1YouBeatOurContestText` · [text/Route24.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24.asm#L1) · `Route24CooltrainerM1Text.YouBeatOurContestText`

~~~text
Congratulations!
You beat our 5
contest trainers!
~~~

### Route24CooltrainerM1YouJustEarnedAPrizeText

`_Route24CooltrainerM1YouJustEarnedAPrizeText` · [text/Route24.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24.asm#L7) · `Route24CooltrainerM1Text.YouBeatOurContestText`

~~~text
You just earned a
fabulous prize!
~~~

### Route24CooltrainerM1ReceivedNuggetText

`_Route24CooltrainerM1ReceivedNuggetText` · [text/Route24.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24.asm#L14) · `Route24CooltrainerM1Text.ReceivedNuggetText`

~~~text
<PLAYER> received
a <wStringBuffer>!
~~~

### Route24CooltrainerM1NoRoomText

`_Route24CooltrainerM1NoRoomText` · [text/Route24.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24.asm#L21) · `Route24CooltrainerM1Text.NoRoomText`

~~~text
You don't have
any room!
~~~

### Route24CooltrainerM1JoinTeamRocketText

`_Route24CooltrainerM1JoinTeamRocketText` · [text/Route24.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24.asm#L26) · `Route24CooltrainerM1Text.JoinTeamRocketText`

~~~text
By the way, would
you like to join
TEAM ROCKET?

We're a group
dedicated to evil
using POKéMON!

Want to join?

Are you sure?

Come on, join us!

I'm telling you
to join!

OK, you need
convincing!

I'll make you an
offer you can't
refuse!
~~~

### Route24CooltrainerM1DefeatedText

`_Route24CooltrainerM1DefeatedText` · [text/Route24.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24.asm#L52) · `Route24CooltrainerM1Text.DefeatedText`

~~~text
Arrgh!
You are good!
~~~

### Route24CooltrainerM1YouCouldBecomeATopLeaderText

`_Route24CooltrainerM1YouCouldBecomeATopLeaderText` · [text/Route24.asm:57](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24.asm#L57) · `Route24CooltrainerM1Text.YouCouldBecomeATopLeaderText`

~~~text
With your ability,
you could become
a top leader in
TEAM ROCKET!
~~~

### Route24CooltrainerM2BattleText

`_Route24CooltrainerM2BattleText` · [text/Route24.asm:64](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24.asm#L64) · `Route24CooltrainerM2BattleText`

~~~text
I saw your feat
from the grass!
~~~

### Route24CooltrainerM2EndBattleText

`_Route24CooltrainerM2EndBattleText` · [text/Route24_2.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L1) · `Route24CooltrainerM2EndBattleText`

~~~text
I
thought not!
~~~

### Route24CooltrainerM2AfterBattleText

`_Route24CooltrainerM2AfterBattleText` · [text/Route24_2.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L6) · `Route24CooltrainerM2AfterBattleText`

~~~text
I hid because the
people on the
bridge scared me!
~~~

### Route24CooltrainerM3BattleText

`_Route24CooltrainerM3BattleText` · [text/Route24_2.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L12) · `Route24CooltrainerM3BattleText`

~~~text
OK! I'm No. 5!
I'll stomp you!
~~~

### Route24CooltrainerM3EndBattleText

`_Route24CooltrainerM3EndBattleText` · [text/Route24_2.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L17) · `Route24CooltrainerM3EndBattleText`

~~~text
Whoa!
Too much!
~~~

### Route24CooltrainerM3AfterBattleText

`_Route24CooltrainerM3AfterBattleText` · [text/Route24_2.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L22) · `Route24CooltrainerM3AfterBattleText`

~~~text
I did my best, I
have no regrets!
~~~

### Route24CooltrainerF1BattleText

`_Route24CooltrainerF1BattleText` · [text/Route24_2.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L27) · `Route24CooltrainerF1BattleText`

~~~text
I'm No. 4!
Getting tired?
~~~

### Route24CooltrainerF1EndBattleText

`_Route24CooltrainerF1EndBattleText` · [text/Route24_2.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L32) · `Route24CooltrainerF1EndBattleText`

~~~text
I lost
too!
~~~

### Route24CooltrainerF1AfterBattleText

`_Route24CooltrainerF1AfterBattleText` · [text/Route24_2.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L37) · `Route24CooltrainerF1AfterBattleText`

~~~text
I did my best, so
I've no regrets!
~~~

### Route24Youngster1BattleText

`_Route24Youngster1BattleText` · [text/Route24_2.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L42) · `Route24Youngster1BattleText`

~~~text
Here's No. 3!
I won't be easy!
~~~

### Route24Youngster1EndBattleText

`_Route24Youngster1EndBattleText` · [text/Route24_2.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L47) · `Route24Youngster1EndBattleText`

~~~text
Ow!
Stomped flat!
~~~

### Route24Youngster1AfterBattleText

`_Route24Youngster1AfterBattleText` · [text/Route24_2.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L52) · `Route24Youngster1AfterBattleText`

~~~text
I did my best, I
have no regrets!
~~~

### Route24CooltrainerF2BattleText

`_Route24CooltrainerF2BattleText` · [text/Route24_2.asm:57](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L57) · `Route24CooltrainerF2BattleText`

~~~text
I'm second!
Now it's serious!
~~~

### Route24CooltrainerF2EndBattleText

`_Route24CooltrainerF2EndBattleText` · [text/Route24_2.asm:62](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L62) · `Route24CooltrainerF2EndBattleText`

~~~text
How could I
lose?
~~~

### Route24CooltrainerF2AfterBattleText

`_Route24CooltrainerF2AfterBattleText` · [text/Route24_2.asm:67](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L67) · `Route24CooltrainerF2AfterBattleText`

~~~text
I did my best, I
have no regrets!
~~~

### Route24Youngster2BattleText

`_Route24Youngster2BattleText` · [text/Route24_2.asm:72](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L72) · `Route24Youngster2BattleText`

~~~text
This is NUGGET
BRIDGE! Beat us 5
trainers and win
a fabulous prize!

Think you got
what it takes?
~~~

### Route24Youngster2EndBattleText

`_Route24Youngster2EndBattleText` · [text/Route24_2.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L82) · `Route24Youngster2EndBattleText`

~~~text
Whoo!
Good stuff!
~~~

### Route24Youngster2AfterBattleText

`_Route24Youngster2AfterBattleText` · [text/Route24_2.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route24_2.asm#L87) · `Route24Youngster2AfterBattleText`

~~~text
I did my best, I
have no regrets!
~~~

## Accès et passages

Sources · `data/maps/objects/Route24.asm` et `data/maps/headers/Route24.asm`

Sud → [CeruleanCity](CeruleanCity.md) · Est → [Route25](Route25.md)
