# Route12

[Vers Parmanie](../routes-12-18.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 13, 13 | Décor | — | `TEXT_ROUTE12_SIGN` | [`Route12SignText`](Route12.md#route12signtext) |
| 11, 63 | Décor | — | `TEXT_ROUTE12_SPORT_FISHING_SIGN` | [`Route12SportFishingSignText`](Route12.md#route12sportfishingsigntext) |
| 10, 62 | `ROUTE12_SNORLAX` · visible au départ (`TOGGLE_ROUTE_12_SNORLAX`) | Fixe, sud | `TEXT_ROUTE12_SNORLAX` | [`Route12SnorlaxText`](Route12.md#route12snorlaxtext) |
| 14, 31 | `ROUTE12_FISHER1` | Fixe, ouest | `TEXT_ROUTE12_FISHER1` | `Route12Fisher1Text` |
| 5, 39 | `ROUTE12_FISHER2` | Fixe, nord | `TEXT_ROUTE12_FISHER2` | `Route12Fisher2Text` |
| 11, 92 | `ROUTE12_COOLTRAINER_M` | Fixe, ouest | `TEXT_ROUTE12_COOLTRAINER_M` | `Route12CooltrainerMText` |
| 14, 76 | `ROUTE12_SUPER_NERD` | Fixe, nord | `TEXT_ROUTE12_SUPER_NERD` | `Route12SuperNerdText` |
| 12, 40 | `ROUTE12_FISHER3` | Fixe, ouest | `TEXT_ROUTE12_FISHER3` | `Route12Fisher3Text` |
| 9, 52 | `ROUTE12_FISHER4` | Fixe, est | `TEXT_ROUTE12_FISHER4` | `Route12Fisher4Text` |
| 6, 87 | `ROUTE12_FISHER5` | Fixe, sud | `TEXT_ROUTE12_FISHER5` | `Route12Fisher5Text` |
| 14, 35 | `ROUTE12_TM_PAY_DAY` · visible au départ (`TOGGLE_ROUTE_12_ITEM_1`) · objet `TM_PAY_DAY` | Fixe, sans direction imposée | `TEXT_ROUTE12_TM_PAY_DAY` | `PickUpItemText` |
| 5, 89 | `ROUTE12_IRON` · visible au départ (`TOGGLE_ROUTE_12_ITEM_2`) · objet `IRON` | Fixe, sans direction imposée | `TEXT_ROUTE12_IRON` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `ROUTE12_FISHER1` | `OPP_FISHER` 3 | Goldeen 22, Poliwag 22, Goldeen 22 |
| `ROUTE12_FISHER2` | `OPP_FISHER` 4 | Tentacool 24, Goldeen 24 |
| `ROUTE12_COOLTRAINER_M` | `OPP_JR_TRAINER_M` 9 | Nidoran M 29, Nidorino 29 |
| `ROUTE12_SUPER_NERD` | `OPP_ROCKER` 2 | Voltorb 29, Electrode 29 |
| `ROUTE12_FISHER3` | `OPP_FISHER` 5 | Goldeen 27 |
| `ROUTE12_FISHER4` | `OPP_FISHER` 6 | Poliwag 21, Shellder 21, Goldeen 21, Horsea 21 |
| `ROUTE12_FISHER5` | `OPP_FISHER` 11 | Magikarp 24, Magikarp 24 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `ROUTE12_FISHER1` | 4 | `EVENT_BEAT_ROUTE_12_TRAINER_0` | [`Route12Fisher1BattleText`](Route12.md#route12fisher1battletext) | [`Route12Fisher1EndBattleText`](Route12.md#route12fisher1endbattletext) | [`Route12Fisher1AfterBattleText`](Route12.md#route12fisher1afterbattletext) |
| `ROUTE12_FISHER2` | 4 | `EVENT_BEAT_ROUTE_12_TRAINER_1` | [`Route12Fisher2BattleText`](Route12.md#route12fisher2battletext) | [`Route12Fisher2EndBattleText`](Route12.md#route12fisher2endbattletext) | [`Route12Fisher2AfterBattleText`](Route12.md#route12fisher2afterbattletext) |
| `ROUTE12_COOLTRAINER_M` | 4 | `EVENT_BEAT_ROUTE_12_TRAINER_2` | [`Route12CooltrainerMBattleText`](Route12.md#route12cooltrainermbattletext) | [`Route12CooltrainerMEndBattleText`](Route12.md#route12cooltrainermendbattletext) | [`Route12CooltrainerMAfterBattleText`](Route12.md#route12cooltrainermafterbattletext) |
| `ROUTE12_SUPER_NERD` | 4 | `EVENT_BEAT_ROUTE_12_TRAINER_3` | [`Route12SuperNerdBattleText`](Route12.md#route12supernerdbattletext) | [`Route12SuperNerdEndBattleText`](Route12.md#route12supernerdendbattletext) | [`Route12SuperNerdAfterBattleText`](Route12.md#route12supernerdafterbattletext) |
| `ROUTE12_FISHER3` | 4 | `EVENT_BEAT_ROUTE_12_TRAINER_4` | [`Route12Fisher3BattleText`](Route12.md#route12fisher3battletext) | [`Route12Fisher3EndBattleText`](Route12.md#route12fisher3endbattletext) | [`Route12Fisher3AfterBattleText`](Route12.md#route12fisher3afterbattletext) |
| `ROUTE12_FISHER4` | 4 | `EVENT_BEAT_ROUTE_12_TRAINER_5` | [`Route12Fisher4BattleText`](Route12.md#route12fisher4battletext) | [`Route12Fisher4EndBattleText`](Route12.md#route12fisher4endbattletext) | [`Route12Fisher4AfterBattleText`](Route12.md#route12fisher4afterbattletext) |
| `ROUTE12_FISHER5` | 1 | `EVENT_BEAT_ROUTE_12_TRAINER_6` | [`Route12Fisher5BattleText`](Route12.md#route12fisher5battletext) | [`Route12Fisher5EndBattleText`](Route12.md#route12fisher5endbattletext) | [`Route12Fisher5AfterBattleText`](Route12.md#route12fisher5afterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 2, 63 | `HiddenItems` | `HYPER_POTION` |

## Conditions et déroulement

### `scripts/Route12.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route12DefaultScript` | 25–43 | Tester `EVENT_BEAT_ROUTE12_SNORLAX` → actif au départ : `CheckFightingMapTrainers` · Tester `EVENT_FIGHT_ROUTE12_SNORLAX` · Effacer `EVENT_FIGHT_ROUTE12_SNORLAX` · Texte [`_Route12SnorlaxWokeUpText`](Route12.md#route12snorlaxwokeuptext) · Masquer `TOGGLE_ROUTE_12_SNORLAX` · Suite → `Route12SnorlaxPostBattleScript` |
| `Route12SnorlaxPostBattleScript` | 46–55 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `Route12ResetScripts` · Comparer `wBattleResult` à `$2` → égal : `.caught_snorlax` · Texte [`_Route12SnorlaxCalmedDownText`](Route12.md#route12snorlaxcalmeddowntext) |
| `Route12SnorlaxPostBattleScript.caught_snorlax` | 57–62 | Activer `EVENT_BEAT_ROUTE12_SNORLAX` · Suite → `Route12DefaultScript` |
| `Route12TrainerHeader0` | 84 | `EVENT_BEAT_ROUTE_12_TRAINER_0` · portée 4 · ouverture, fin, après combat → [`_Route12Fisher1BattleText`](Route12.md#route12fisher1battletext) / [`_Route12Fisher1EndBattleText`](Route12.md#route12fisher1endbattletext) / [`_Route12Fisher1AfterBattleText`](Route12.md#route12fisher1afterbattletext) |
| `Route12TrainerHeader1` | 86 | `EVENT_BEAT_ROUTE_12_TRAINER_1` · portée 4 · ouverture, fin, après combat → [`_Route12Fisher2BattleText`](Route12.md#route12fisher2battletext) / [`_Route12Fisher2EndBattleText`](Route12.md#route12fisher2endbattletext) / [`_Route12Fisher2AfterBattleText`](Route12.md#route12fisher2afterbattletext) |
| `Route12TrainerHeader2` | 88 | `EVENT_BEAT_ROUTE_12_TRAINER_2` · portée 4 · ouverture, fin, après combat → [`_Route12CooltrainerMBattleText`](Route12.md#route12cooltrainermbattletext) / [`_Route12CooltrainerMEndBattleText`](Route12.md#route12cooltrainermendbattletext) / [`_Route12CooltrainerMAfterBattleText`](Route12.md#route12cooltrainermafterbattletext) |
| `Route12TrainerHeader3` | 90 | `EVENT_BEAT_ROUTE_12_TRAINER_3` · portée 4 · ouverture, fin, après combat → [`_Route12SuperNerdBattleText`](Route12.md#route12supernerdbattletext) / [`_Route12SuperNerdEndBattleText`](Route12.md#route12supernerdendbattletext) / [`_Route12SuperNerdAfterBattleText`](Route12.md#route12supernerdafterbattletext) |
| `Route12TrainerHeader4` | 92 | `EVENT_BEAT_ROUTE_12_TRAINER_4` · portée 4 · ouverture, fin, après combat → [`_Route12Fisher3BattleText`](Route12.md#route12fisher3battletext) / [`_Route12Fisher3EndBattleText`](Route12.md#route12fisher3endbattletext) / [`_Route12Fisher3AfterBattleText`](Route12.md#route12fisher3afterbattletext) |
| `Route12TrainerHeader5` | 94 | `EVENT_BEAT_ROUTE_12_TRAINER_5` · portée 4 · ouverture, fin, après combat → [`_Route12Fisher4BattleText`](Route12.md#route12fisher4battletext) / [`_Route12Fisher4EndBattleText`](Route12.md#route12fisher4endbattletext) / [`_Route12Fisher4AfterBattleText`](Route12.md#route12fisher4afterbattletext) |
| `Route12TrainerHeader6` | 96–97 | `EVENT_BEAT_ROUTE_12_TRAINER_6` · portée 1 · ouverture, fin, après combat → [`_Route12Fisher5BattleText`](Route12.md#route12fisher5battletext) / [`_Route12Fisher5EndBattleText`](Route12.md#route12fisher5endbattletext) / [`_Route12Fisher5AfterBattleText`](Route12.md#route12fisher5afterbattletext) |

## Dialogues anglais

### Route12SnorlaxText

`_Route12SnorlaxText` · [text/Route12.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L1) · `Route12SnorlaxText`

~~~text
A sleeping POKéMON
blocks the way!
~~~

### Route12SnorlaxWokeUpText

`_Route12SnorlaxWokeUpText` · [text/Route12.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L6) · `Route12SnorlaxWokeUpText`

~~~text
SNORLAX woke up!

It attacked in a
grumpy rage!
~~~

### Route12SnorlaxCalmedDownText

`_Route12SnorlaxCalmedDownText` · [text/Route12.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L13) · `Route12SnorlaxCalmedDownText`

~~~text
SNORLAX calmed
down! With a big
yawn, it returned
to the mountains!
~~~

### Route12Fisher1BattleText

`_Route12Fisher1BattleText` · [text/Route12.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L20) · `Route12Fisher1BattleText`

~~~text
Yeah! I got a
bite, here!
~~~

### Route12Fisher1EndBattleText

`_Route12Fisher1EndBattleText` · [text/Route12.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L25) · `Route12Fisher1EndBattleText`

~~~text
Tch!
Just a small fry!
~~~

### Route12Fisher1AfterBattleText

`_Route12Fisher1AfterBattleText` · [text/Route12.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L30) · `Route12Fisher1AfterBattleText`

~~~text
Hang on! My line's
snagged!
~~~

### Route12Fisher2BattleText

`_Route12Fisher2BattleText` · [text/Route12.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L35) · `Route12Fisher2BattleText`

~~~text
Be patient!
Fishing is a
waiting game!
~~~

### Route12Fisher2EndBattleText

`_Route12Fisher2EndBattleText` · [text/Route12.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L41) · `Route12Fisher2EndBattleText`

~~~text
That
one got away!
~~~

### Route12Fisher2AfterBattleText

`_Route12Fisher2AfterBattleText` · [text/Route12.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L46) · `Route12Fisher2AfterBattleText`

~~~text
With a better ROD,
I could catch
better POKéMON!
~~~

### Route12CooltrainerMBattleText

`_Route12CooltrainerMBattleText` · [text/Route12.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L52) · `Route12CooltrainerMBattleText`

~~~text
Have you found a
MOON STONE?
~~~

### Route12CooltrainerMEndBattleText

`_Route12CooltrainerMEndBattleText` · [text/Route12.asm:57](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L57) · `Route12CooltrainerMEndBattleText`

~~~text
Oww!
~~~

### Route12CooltrainerMAfterBattleText

`_Route12CooltrainerMAfterBattleText` · [text/Route12.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L61) · `Route12CooltrainerMAfterBattleText`

~~~text
I could have made
my POKéMON evolve
with MOON STONE!
~~~

### Route12SuperNerdBattleText

`_Route12SuperNerdBattleText` · [text/Route12.asm:67](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L67) · `Route12SuperNerdBattleText`

~~~text
Electricity is my
specialty!
~~~

### Route12SuperNerdEndBattleText

`_Route12SuperNerdEndBattleText` · [text/Route12.asm:72](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L72) · `Route12SuperNerdEndBattleText`

~~~text
Unplugged!
~~~

### Route12SuperNerdAfterBattleText

`_Route12SuperNerdAfterBattleText` · [text/Route12.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L76) · `Route12SuperNerdAfterBattleText`

~~~text
Water conducts
electricity, so
you should zap
sea POKéMON!
~~~

### Route12Fisher3BattleText

`_Route12Fisher3BattleText` · [text/Route12.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L83) · `Route12Fisher3BattleText`

~~~text
The FISHING FOOL
vs. POKéMON KID!
~~~

### Route12Fisher3EndBattleText

`_Route12Fisher3EndBattleText` · [text/Route12.asm:88](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L88) · `Route12Fisher3EndBattleText`

~~~text
Too
much!
~~~

### Route12Fisher3AfterBattleText

`_Route12Fisher3AfterBattleText` · [text/Route12.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L93) · `Route12Fisher3AfterBattleText`

~~~text
You beat me at
POKéMON, but I'm
good at fishing!
~~~

### Route12Fisher4BattleText

`_Route12Fisher4BattleText` · [text/Route12.asm:99](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L99) · `Route12Fisher4BattleText`

~~~text
I'd rather be
working!
~~~

### Route12Fisher4EndBattleText

`_Route12Fisher4EndBattleText` · [text/Route12.asm:104](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L104) · `Route12Fisher4EndBattleText`

~~~text
It's
not easy...
~~~

### Route12Fisher4AfterBattleText

`_Route12Fisher4AfterBattleText` · [text/Route12.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L109) · `Route12Fisher4AfterBattleText`

~~~text
It's all right.
Losing doesn't
bug me any more.
~~~

### Route12Fisher5BattleText

`_Route12Fisher5BattleText` · [text/Route12.asm:115](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L115) · `Route12Fisher5BattleText`

~~~text
You never know
what you could
catch!
~~~

### Route12Fisher5EndBattleText

`_Route12Fisher5EndBattleText` · [text/Route12.asm:121](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L121) · `Route12Fisher5EndBattleText`

~~~text
Lost
it!
~~~

### Route12Fisher5AfterBattleText

`_Route12Fisher5AfterBattleText` · [text/Route12.asm:126](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L126) · `Route12Fisher5AfterBattleText`

~~~text
I catch MAGIKARP
all the time, but
they're so weak!
~~~

### Route12SignText

`_Route12SignText` · [text/Route12.asm:132](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L132) · `Route12SignText`

~~~text
ROUTE 12
North to LAVENDER
~~~

### Route12SportFishingSignText

`_Route12SportFishingSignText` · [text/Route12.asm:137](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12.asm#L137) · `Route12SportFishingSignText`

~~~text
SPORT FISHING AREA
~~~

## Accès et passages

Sources · `data/maps/objects/Route12.asm` et `data/maps/headers/Route12.asm`

Nord → [LavenderTown](LavenderTown.md) · Sud → [Route13](Route13.md) · Ouest → [Route11](Route11.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 10, 15 | [Route12Gate1F](Route12Gate1F.md) | 1 |
| 2 | 11, 15 | [Route12Gate1F](Route12Gate1F.md) | 2 |
| 3 | 10, 21 | [Route12Gate1F](Route12Gate1F.md) | 3 |
| 4 | 11, 77 | [Route12SuperRodHouse](Route12SuperRodHouse.md) | 1 |
