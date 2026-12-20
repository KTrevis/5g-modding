# RocketHideoutB1F

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 26, 8 | `ROCKETHIDEOUTB1F_ROCKET1` | Fixe, ouest | `TEXT_ROCKETHIDEOUTB1F_ROCKET1` | `RocketHideoutB1FRocket1Text` |
| 12, 6 | `ROCKETHIDEOUTB1F_ROCKET2` | Fixe, est | `TEXT_ROCKETHIDEOUTB1F_ROCKET2` | `RocketHideoutB1FRocket2Text` |
| 18, 17 | `ROCKETHIDEOUTB1F_ROCKET3` | Fixe, sud | `TEXT_ROCKETHIDEOUTB1F_ROCKET3` | `RocketHideoutB1FRocket3Text` |
| 15, 25 | `ROCKETHIDEOUTB1F_ROCKET4` | Fixe, est | `TEXT_ROCKETHIDEOUTB1F_ROCKET4` | `RocketHideoutB1FRocket4Text` |
| 28, 18 | `ROCKETHIDEOUTB1F_ROCKET5` | Fixe, ouest | `TEXT_ROCKETHIDEOUTB1F_ROCKET5` | `RocketHideoutB1FRocket5Text` |
| 11, 14 | `ROCKETHIDEOUTB1F_ESCAPE_ROPE` · visible au départ (`TOGGLE_ROCKET_HIDEOUT_B1F_ITEM_1`) · objet `ESCAPE_ROPE` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB1F_ESCAPE_ROPE` | `PickUpItemText` |
| 9, 17 | `ROCKETHIDEOUTB1F_HYPER_POTION` · visible au départ (`TOGGLE_ROCKET_HIDEOUT_B1F_ITEM_2`) · objet `HYPER_POTION` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB1F_HYPER_POTION` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `ROCKETHIDEOUTB1F_ROCKET1` | `OPP_ROCKET` 8 | Drowzee 21, Machop 21 |
| `ROCKETHIDEOUTB1F_ROCKET2` | `OPP_ROCKET` 9 | Raticate 21, Raticate 21 |
| `ROCKETHIDEOUTB1F_ROCKET3` | `OPP_ROCKET` 10 | Grimer 20, Koffing 20, Koffing 20 |
| `ROCKETHIDEOUTB1F_ROCKET4` | `OPP_ROCKET` 11 | Rattata 19, Raticate 19, Raticate 19, Rattata 19 |
| `ROCKETHIDEOUTB1F_ROCKET5` | `OPP_ROCKET` 12 | Grimer 22, Koffing 22 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `ROCKETHIDEOUTB1F_ROCKET1` | 3 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_0` | [`RocketHideoutB1FRocket1BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket1battletext) | [`RocketHideoutB1FRocket1EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket1endbattletext) | [`RocketHideoutB1FRocket1AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket1afterbattletext) |
| `ROCKETHIDEOUTB1F_ROCKET2` | 2 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_1` | [`RocketHideoutB1FRocket2BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket2battletext) | [`RocketHideoutB1FRocket2EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket2endbattletext) | [`RocketHideoutB1FRocket2AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket2afterbattletext) |
| `ROCKETHIDEOUTB1F_ROCKET3` | 2 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_2` | [`RocketHideoutB1FRocket3BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket3battletext) | [`RocketHideoutB1FRocket3EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket3endbattletext) | [`RocketHideoutB1FRocket3AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket3afterbattletext) |
| `ROCKETHIDEOUTB1F_ROCKET4` | 3 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_3` | [`RocketHideoutB1FRocket4BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket4battletext) | [`RocketHideoutB1FRocket4EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket4endbattletext) | [`RocketHideoutB1FRocket4AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket4afterbattletext) |
| `ROCKETHIDEOUTB1F_ROCKET5` | 3 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_4` | [`RocketHideoutB1FRocket5BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5battletext) | [`RocketHideoutB1FRocket5EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5endbattletext) | [`RocketHideoutB1FRocket5AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5afterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 21, 15 | `HiddenItems` | `PP_UP` |

## Conditions et déroulement

### `scripts/RocketHideoutB1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `RocketHideoutB1F_Script` | 2–9 | Vers `RocketHideoutB1FDoorCallbackScript` |
| `RocketHideoutB1FDoorCallbackScript` | 12–21 | Tester `EVENT_ENTERED_ROCKET_HIDEOUT` → actif au départ : `.door_open` · Tester `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_4` → actif au départ : `.play_sound_door_open` · Vers `.set_door_block` |
| `RocketHideoutB1FDoorCallbackScript.play_sound_door_open` | 23–26 | Tester `EVENT_ENTERED_ROCKET_HIDEOUT` |
| `RocketHideoutB1FDoorCallbackScript.set_door_block` | 30–32 | Modifier le décor |
| `RocketHideout1TrainerHeader0` | 53 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_0` · portée 3 · ouverture, fin, après combat → [`_RocketHideoutB1FRocket1BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket1battletext) / [`_RocketHideoutB1FRocket1EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket1endbattletext) / [`_RocketHideoutB1FRocket1AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket1afterbattletext) |
| `RocketHideout1TrainerHeader1` | 55 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_1` · portée 2 · ouverture, fin, après combat → [`_RocketHideoutB1FRocket2BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket2battletext) / [`_RocketHideoutB1FRocket2EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket2endbattletext) / [`_RocketHideoutB1FRocket2AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket2afterbattletext) |
| `RocketHideout1TrainerHeader2` | 57 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_2` · portée 2 · ouverture, fin, après combat → [`_RocketHideoutB1FRocket3BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket3battletext) / [`_RocketHideoutB1FRocket3EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket3endbattletext) / [`_RocketHideoutB1FRocket3AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket3afterbattletext) |
| `RocketHideout1TrainerHeader3` | 59 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_3` · portée 3 · ouverture, fin, après combat → [`_RocketHideoutB1FRocket4BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket4battletext) / [`_RocketHideoutB1FRocket4EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket4endbattletext) / [`_RocketHideoutB1FRocket4AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket4afterbattletext) |
| `RocketHideout1TrainerHeader4` | 61–62 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_4` · portée 3 · ouverture, fin, après combat → [`_RocketHideoutB1FRocket5BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5battletext) / [`_RocketHideoutB1FRocket5EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5endbattletext) / [`_RocketHideoutB1FRocket5AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5afterbattletext) |
| [`RocketHideoutB1FRocket5EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5endbattletext) | 95–99 | Activer `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_4` |

## Dialogues anglais

### RocketHideoutB1FRocket5EndBattleText

`_RocketHideoutB1FRocket5EndBattleText` · [text/RocketHideoutB1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L1) · `RocketHideoutB1FRocket5EndBattleText`

~~~text
Why...?
~~~

### RocketHideoutB1FRocket1BattleText

`_RocketHideoutB1FRocket1BattleText` · [text/RocketHideoutB1F.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L5) · `RocketHideoutB1FRocket1BattleText`

~~~text
Who are you? How
did you get here?
~~~

### RocketHideoutB1FRocket1EndBattleText

`_RocketHideoutB1FRocket1EndBattleText` · [text/RocketHideoutB1F.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L10) · `RocketHideoutB1FRocket1EndBattleText`

~~~text
Oww!
Beaten!
~~~

### RocketHideoutB1FRocket1AfterBattleText

`_RocketHideoutB1FRocket1AfterBattleText` · [text/RocketHideoutB1F.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L15) · `RocketHideoutB1FRocket1AfterBattleText`

~~~text
Are you dissing
TEAM ROCKET?
~~~

### RocketHideoutB1FRocket2BattleText

`_RocketHideoutB1FRocket2BattleText` · [text/RocketHideoutB1F.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L20) · `RocketHideoutB1FRocket2BattleText`

~~~text
You broke into
our operation?
~~~

### RocketHideoutB1FRocket2EndBattleText

`_RocketHideoutB1FRocket2EndBattleText` · [text/RocketHideoutB1F.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L25) · `RocketHideoutB1FRocket2EndBattleText`

~~~text
Burnt!
~~~

### RocketHideoutB1FRocket2AfterBattleText

`_RocketHideoutB1FRocket2AfterBattleText` · [text/RocketHideoutB1F.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L29) · `RocketHideoutB1FRocket2AfterBattleText`

~~~text
You're not going
to get away with
this, brat!
~~~

### RocketHideoutB1FRocket3BattleText

`_RocketHideoutB1FRocket3BattleText` · [text/RocketHideoutB1F.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L35) · `RocketHideoutB1FRocket3BattleText`

~~~text
Intruder alert!
~~~

### RocketHideoutB1FRocket3EndBattleText

`_RocketHideoutB1FRocket3EndBattleText` · [text/RocketHideoutB1F.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L39) · `RocketHideoutB1FRocket3EndBattleText`

~~~text
I
can't do it!
~~~

### RocketHideoutB1FRocket3AfterBattleText

`_RocketHideoutB1FRocket3AfterBattleText` · [text/RocketHideoutB1F.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L44) · `RocketHideoutB1FRocket3AfterBattleText`

~~~text
SILPH SCOPE?
I don't know
where it is!
~~~

### RocketHideoutB1FRocket4BattleText

`_RocketHideoutB1FRocket4BattleText` · [text/RocketHideoutB1F.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L50) · `RocketHideoutB1FRocket4BattleText`

~~~text
Why did you come
here?
~~~

### RocketHideoutB1FRocket4EndBattleText

`_RocketHideoutB1FRocket4EndBattleText` · [text/RocketHideoutB1F.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L55) · `RocketHideoutB1FRocket4EndBattleText`

~~~text
This
won't do!
~~~

### RocketHideoutB1FRocket4AfterBattleText

`_RocketHideoutB1FRocket4AfterBattleText` · [text/RocketHideoutB1F.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L60) · `RocketHideoutB1FRocket4AfterBattleText`

~~~text
OK, I'll talk!
Take the elevator
to see my BOSS!
~~~

### RocketHideoutB1FRocket5BattleText

`_RocketHideoutB1FRocket5BattleText` · [text/RocketHideoutB1F.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L66) · `RocketHideoutB1FRocket5BattleText`

~~~text
Are you lost, you
little rat?
~~~

### RocketHideoutB1FRocket5AfterBattleText

`_RocketHideoutB1FRocket5AfterBattleText` · [text/RocketHideoutB1F.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L71) · `RocketHideoutB1FRocket5AfterBattleText`

~~~text
Uh-oh, that fight
opened the door!
~~~

## Accès et passages

Sources · `data/maps/objects/RocketHideoutB1F.asm` et `data/maps/headers/RocketHideoutB1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 23, 2 | [RocketHideoutB2F](RocketHideoutB2F.md) | 1 |
| 2 | 21, 2 | [GameCorner](GameCorner.md) | 3 |
| 3 | 24, 19 | [RocketHideoutElevator](RocketHideoutElevator.md) | 1 |
| 4 | 21, 24 | [RocketHideoutB2F](RocketHideoutB2F.md) | 4 |
| 5 | 25, 19 | [RocketHideoutElevator](RocketHideoutElevator.md) | 2 |
