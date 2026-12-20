# Route10

[Route 11, Cave Taupiqueur et traversée de la Grotte](../grotte.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 7, 19 | Décor | — | `TEXT_ROUTE10_ROCKTUNNEL_NORTH_SIGN` | [`Route10RockTunnelSignText`](Route10.md#route10rocktunnelsigntext) |
| 12, 19 | Décor | — | `TEXT_ROUTE10_POKECENTER_SIGN` | `PokeCenterSignText` |
| 9, 55 | Décor | — | `TEXT_ROUTE10_ROCKTUNNEL_SOUTH_SIGN` | [`Route10RockTunnelSignText`](Route10.md#route10rocktunnelsigntext) |
| 5, 41 | Décor | — | `TEXT_ROUTE10_POWERPLANT_SIGN` | [`Route10PowerPlantSignText`](Route10.md#route10powerplantsigntext) |
| 10, 44 | `ROUTE10_SUPER_NERD1` | Fixe, ouest | `TEXT_ROUTE10_SUPER_NERD1` | `Route10SuperNerd1Text` |
| 3, 57 | `ROUTE10_HIKER1` | Fixe, nord | `TEXT_ROUTE10_HIKER1` | `Route10Hiker1Text` |
| 14, 64 | `ROUTE10_SUPER_NERD2` | Fixe, ouest | `TEXT_ROUTE10_SUPER_NERD2` | `Route10SuperNerd2Text` |
| 7, 25 | `ROUTE10_COOLTRAINER_F1` | Fixe, ouest | `TEXT_ROUTE10_COOLTRAINER_F1` | `Route10CooltrainerF1Text` |
| 3, 61 | `ROUTE10_HIKER2` | Fixe, sud | `TEXT_ROUTE10_HIKER2` | `Route10Hiker2Text` |
| 7, 54 | `ROUTE10_COOLTRAINER_F2` | Fixe, sud | `TEXT_ROUTE10_COOLTRAINER_F2` | `Route10CooltrainerF2Text` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `ROUTE10_SUPER_NERD1` | `OPP_POKEMANIAC` 1 | Rhyhorn 30, Lickitung 30 |
| `ROUTE10_HIKER1` | `OPP_HIKER` 7 | Geodude 21, Onix 21 |
| `ROUTE10_SUPER_NERD2` | `OPP_POKEMANIAC` 2 | Cubone 20, Slowpoke 20 |
| `ROUTE10_COOLTRAINER_F1` | `OPP_JR_TRAINER_F` 7 | Pikachu 20, Clefairy 20 |
| `ROUTE10_HIKER2` | `OPP_HIKER` 8 | Onix 19, Graveler 19 |
| `ROUTE10_COOLTRAINER_F2` | `OPP_JR_TRAINER_F` 8 | Pidgey 21, Pidgeotto 21 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `ROUTE10_SUPER_NERD1` | 4 | `EVENT_BEAT_ROUTE_10_TRAINER_0` | [`Route10SuperNerd1BattleText`](Route10.md#route10supernerd1battletext) | [`Route10SuperNerd1EndBattleText`](Route10.md#route10supernerd1endbattletext) | [`Route10SuperNerd1AfterBattleText`](Route10.md#route10supernerd1afterbattletext) |
| `ROUTE10_HIKER1` | 3 | `EVENT_BEAT_ROUTE_10_TRAINER_1` | [`Route10Hiker1BattleText`](Route10.md#route10hiker1battletext) | [`Route10Hiker1EndBattleText`](Route10.md#route10hiker1endbattletext) | [`Route10Hiker1AfterBattleText`](Route10.md#route10hiker1afterbattletext) |
| `ROUTE10_SUPER_NERD2` | 4 | `EVENT_BEAT_ROUTE_10_TRAINER_2` | [`Route10SuperNerd2BattleText`](Route10.md#route10supernerd2battletext) | [`Route10SuperNerd2EndBattleText`](Route10.md#route10supernerd2endbattletext) | [`Route10SuperNerd2AfterBattleText`](Route10.md#route10supernerd2afterbattletext) |
| `ROUTE10_COOLTRAINER_F1` | 3 | `EVENT_BEAT_ROUTE_10_TRAINER_3` | [`Route10CooltrainerF1BattleText`](Route10.md#route10cooltrainerf1battletext) | [`Route10CooltrainerF1EndBattleText`](Route10.md#route10cooltrainerf1endbattletext) | [`Route10CooltrainerF1AfterBattleText`](Route10.md#route10cooltrainerf1afterbattletext) |
| `ROUTE10_HIKER2` | 2 | `EVENT_BEAT_ROUTE_10_TRAINER_4` | [`Route10Hiker2BattleText`](Route10.md#route10hiker2battletext) | [`Route10Hiker2EndBattleText`](Route10.md#route10hiker2endbattletext) | [`Route10Hiker2AfterBattleText`](Route10.md#route10hiker2afterbattletext) |
| `ROUTE10_COOLTRAINER_F2` | 2 | `EVENT_BEAT_ROUTE_10_TRAINER_5` | [`Route10CooltrainerF2BattleText`](Route10.md#route10cooltrainerf2battletext) | [`Route10CooltrainerF2EndBattleText`](Route10.md#route10cooltrainerf2endbattletext) | [`Route10CooltrainerF2AfterBattleText`](Route10.md#route10cooltrainerf2afterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 9, 17 | `HiddenItems` | `SUPER_POTION` |
| 16, 53 | `HiddenItems` | `MAX_ETHER` |

## Conditions et déroulement

### `scripts/Route10.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route10TrainerHeader0` | 32 | `EVENT_BEAT_ROUTE_10_TRAINER_0` · portée 4 · ouverture, fin, après combat → [`_Route10SuperNerd1BattleText`](Route10.md#route10supernerd1battletext) / [`_Route10SuperNerd1EndBattleText`](Route10.md#route10supernerd1endbattletext) / [`_Route10SuperNerd1AfterBattleText`](Route10.md#route10supernerd1afterbattletext) |
| `Route10TrainerHeader1` | 34 | `EVENT_BEAT_ROUTE_10_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_Route10Hiker1BattleText`](Route10.md#route10hiker1battletext) / [`_Route10Hiker1EndBattleText`](Route10.md#route10hiker1endbattletext) / [`_Route10Hiker1AfterBattleText`](Route10.md#route10hiker1afterbattletext) |
| `Route10TrainerHeader2` | 36 | `EVENT_BEAT_ROUTE_10_TRAINER_2` · portée 4 · ouverture, fin, après combat → [`_Route10SuperNerd2BattleText`](Route10.md#route10supernerd2battletext) / [`_Route10SuperNerd2EndBattleText`](Route10.md#route10supernerd2endbattletext) / [`_Route10SuperNerd2AfterBattleText`](Route10.md#route10supernerd2afterbattletext) |
| `Route10TrainerHeader3` | 38 | `EVENT_BEAT_ROUTE_10_TRAINER_3` · portée 3 · ouverture, fin, après combat → [`_Route10CooltrainerF1BattleText`](Route10.md#route10cooltrainerf1battletext) / [`_Route10CooltrainerF1EndBattleText`](Route10.md#route10cooltrainerf1endbattletext) / [`_Route10CooltrainerF1AfterBattleText`](Route10.md#route10cooltrainerf1afterbattletext) |
| `Route10TrainerHeader4` | 40 | `EVENT_BEAT_ROUTE_10_TRAINER_4` · portée 2 · ouverture, fin, après combat → [`_Route10Hiker2BattleText`](Route10.md#route10hiker2battletext) / [`_Route10Hiker2EndBattleText`](Route10.md#route10hiker2endbattletext) / [`_Route10Hiker2AfterBattleText`](Route10.md#route10hiker2afterbattletext) |
| `Route10TrainerHeader5` | 42–43 | `EVENT_BEAT_ROUTE_10_TRAINER_5` · portée 2 · ouverture, fin, après combat → [`_Route10CooltrainerF2BattleText`](Route10.md#route10cooltrainerf2battletext) / [`_Route10CooltrainerF2EndBattleText`](Route10.md#route10cooltrainerf2endbattletext) / [`_Route10CooltrainerF2AfterBattleText`](Route10.md#route10cooltrainerf2afterbattletext) |

## Dialogues anglais

### Route10SuperNerd1BattleText

`_Route10SuperNerd1BattleText` · [text/Route10.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L1) · `Route10SuperNerd1BattleText`

~~~text
Wow, are you a
POKéMANIAC too?
Want to see my
collection?
~~~

### Route10SuperNerd1EndBattleText

`_Route10SuperNerd1EndBattleText` · [text/Route10.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L8) · `Route10SuperNerd1EndBattleText`

~~~text
Humph.
I'm not angry!
~~~

### Route10SuperNerd1AfterBattleText

`_Route10SuperNerd1AfterBattleText` · [text/Route10.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L13) · `Route10SuperNerd1AfterBattleText`

~~~text
I have more rare
POKéMON at home!
~~~

### Route10Hiker1BattleText

`_Route10Hiker1BattleText` · [text/Route10.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L18) · `Route10Hiker1BattleText`

~~~text
Ha-hahah-ah-ha!
~~~

### Route10Hiker1EndBattleText

`_Route10Hiker1EndBattleText` · [text/Route10.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L22) · `Route10Hiker1EndBattleText`

~~~text
Ha-haha!
Not laughing!
Ha-hay fever!
Haha-ha-choo!
~~~

### Route10Hiker1AfterBattleText

`_Route10Hiker1AfterBattleText` · [text/Route10.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L29) · `Route10Hiker1AfterBattleText`

~~~text
Haha-ha-choo!
Ha-choo!
Snort! Snivel!
~~~

### Route10SuperNerd2BattleText

`_Route10SuperNerd2BattleText` · [text/Route10.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L35) · `Route10SuperNerd2BattleText`

~~~text
Hi kid, want to
see my POKéMON?
~~~

### Route10SuperNerd2EndBattleText

`_Route10SuperNerd2EndBattleText` · [text/Route10.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L40) · `Route10SuperNerd2EndBattleText`

~~~text
Oh no!
My POKéMON!
~~~

### Route10SuperNerd2AfterBattleText

`_Route10SuperNerd2AfterBattleText` · [text/Route10.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L45) · `Route10SuperNerd2AfterBattleText`

~~~text
I don't like you
for beating me!
~~~

### Route10CooltrainerF1BattleText

`_Route10CooltrainerF1BattleText` · [text/Route10.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L50) · `Route10CooltrainerF1BattleText`

~~~text
I've been to a
POKéMON GYM a few
times. But, I
lost each time.
~~~

### Route10CooltrainerF1EndBattleText

`_Route10CooltrainerF1EndBattleText` · [text/Route10.asm:57](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L57) · `Route10CooltrainerF1EndBattleText`

~~~text
Ohh!
Blew it again!
~~~

### Route10CooltrainerF1AfterBattleText

`_Route10CooltrainerF1AfterBattleText` · [text/Route10.asm:62](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L62) · `Route10CooltrainerF1AfterBattleText`

~~~text
I noticed some
POKéMANIACs
prowling around.
~~~

### Route10Hiker2BattleText

`_Route10Hiker2BattleText` · [text/Route10.asm:68](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L68) · `Route10Hiker2BattleText`

~~~text
Ah! This mountain
air is delicious!
~~~

### Route10Hiker2EndBattleText

`_Route10Hiker2EndBattleText` · [text/Route10.asm:73](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L73) · `Route10Hiker2EndBattleText`

~~~text
That
cleared my head!
~~~

### Route10Hiker2AfterBattleText

`_Route10Hiker2AfterBattleText` · [text/Route10.asm:78](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L78) · `Route10Hiker2AfterBattleText`

~~~text
I feel bloated on
mountain air!
~~~

### Route10CooltrainerF2BattleText

`_Route10CooltrainerF2BattleText` · [text/Route10.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L83) · `Route10CooltrainerF2BattleText`

~~~text
I'm feeling a bit
faint from this
tough hike.
~~~

### Route10CooltrainerF2EndBattleText

`_Route10CooltrainerF2EndBattleText` · [text/Route10.asm:89](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L89) · `Route10CooltrainerF2EndBattleText`

~~~text
I'm
not up to it!
~~~

### Route10CooltrainerF2AfterBattleText

`_Route10CooltrainerF2AfterBattleText` · [text/Route10.asm:94](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L94) · `Route10CooltrainerF2AfterBattleText`

~~~text
The POKéMON here
are so chunky!
There should be a
pink one with a
floral pattern!
~~~

### Route10RockTunnelSignText

`_Route10RockTunnelSignText` · [text/Route10.asm:102](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L102) · `Route10RockTunnelSignText`

~~~text
ROCK TUNNEL
~~~

### Route10PowerPlantSignText

`_Route10PowerPlantSignText` · [text/Route10.asm:106](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route10.asm#L106) · `Route10PowerPlantSignText`

~~~text
POWER PLANT
~~~

## Accès et passages

Sources · `data/maps/objects/Route10.asm` et `data/maps/headers/Route10.asm`

Sud → [LavenderTown](LavenderTown.md) · Ouest → [Route9](Route9.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 11, 19 | [RockTunnelPokecenter](RockTunnelPokecenter.md) | 1 |
| 2 | 8, 17 | [RockTunnel1F](RockTunnel1F.md) | 1 |
| 3 | 8, 53 | [RockTunnel1F](RockTunnel1F.md) | 3 |
| 4 | 6, 39 | [PowerPlant](PowerPlant.md) | 1 |
