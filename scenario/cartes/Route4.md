# Route4

[Routes 3 et 4](../mont-selenite.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 12, 5 | Décor | — | `TEXT_ROUTE4_POKECENTER_SIGN` | `PokeCenterSignText` |
| 17, 7 | Décor | — | `TEXT_ROUTE4_MT_MOON_SIGN` | [`Route4MtMoonSignText`](Route4.md#route4mtmoonsigntext) |
| 27, 7 | Décor | — | `TEXT_ROUTE4_SIGN` | [`Route4SignText`](Route4.md#route4signtext) |
| 9, 8 | `ROUTE4_COOLTRAINER_F1` | Marche, toutes directions | `TEXT_ROUTE4_COOLTRAINER_F1` | [`Route4CooltrainerF1Text`](Route4.md#route4cooltrainerf1text) |
| 63, 3 | `ROUTE4_COOLTRAINER_F2` | Fixe, est | `TEXT_ROUTE4_COOLTRAINER_F2` | `Route4CooltrainerF2Text` |
| 57, 3 | `ROUTE4_TM_WHIRLWIND` · visible au départ (`TOGGLE_ROUTE_4_ITEM`) · objet `TM_WHIRLWIND` | Fixe, sans direction imposée | `TEXT_ROUTE4_TM_WHIRLWIND` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `ROUTE4_COOLTRAINER_F2` | `OPP_LASS` 4 | Paras 31, Paras 31, Parasect 31 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `ROUTE4_COOLTRAINER_F2` | 3 | `EVENT_BEAT_ROUTE_4_TRAINER_0` | [`Route4CooltrainerF2BattleText`](Route4.md#route4cooltrainerf2battletext) | [`Route4CooltrainerF2EndBattleText`](Route4.md#route4cooltrainerf2endbattletext) | [`Route4CooltrainerF2AfterBattleText`](Route4.md#route4cooltrainerf2afterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 40, 3 | `HiddenItems` | `GREAT_BALL` |

## Conditions et déroulement

### `scripts/Route4.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route4TrainerHeader0` | 28–29 | `EVENT_BEAT_ROUTE_4_TRAINER_0` · portée 3 · ouverture, fin, après combat → [`_Route4CooltrainerF2BattleText`](Route4.md#route4cooltrainerf2battletext) / [`_Route4CooltrainerF2EndBattleText`](Route4.md#route4cooltrainerf2endbattletext) / [`_Route4CooltrainerF2AfterBattleText`](Route4.md#route4cooltrainerf2afterbattletext) |

## Dialogues anglais

### Route4CooltrainerF1Text

`_Route4CooltrainerF1Text` · [text/Route4.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route4.asm#L1) · `Route4CooltrainerF1Text`

~~~text
Ouch! I tripped
over a rocky
POKéMON, GEODUDE!
~~~

### Route4CooltrainerF2BattleText

`_Route4CooltrainerF2BattleText` · [text/Route4.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route4.asm#L7) · `Route4CooltrainerF2BattleText`

~~~text
I came to get my
mushroom POKéMON!
~~~

### Route4CooltrainerF2EndBattleText

`_Route4CooltrainerF2EndBattleText` · [text/Route4.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route4.asm#L12) · `Route4CooltrainerF2EndBattleText`

~~~text
Oh! My cute
mushroom POKéMON!
~~~

### Route4CooltrainerF2AfterBattleText

`_Route4CooltrainerF2AfterBattleText` · [text/Route4.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route4.asm#L17) · `Route4CooltrainerF2AfterBattleText`

~~~text
There might not
be any more
mushrooms here.

I think I got
them all.
~~~

### Route4MtMoonSignText

`_Route4MtMoonSignText` · [text/Route4.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route4.asm#L26) · `Route4MtMoonSignText`

~~~text
MT.MOON
Tunnel Entrance
~~~

### Route4SignText

`_Route4SignText` · [text/Route4.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route4.asm#L31) · `Route4SignText`

~~~text
ROUTE 4
MT.MOON -
CERULEAN CITY
~~~

## Accès et passages

Sources · `data/maps/objects/Route4.asm` et `data/maps/headers/Route4.asm`

Sud → [Route3](Route3.md) · Est → [CeruleanCity](CeruleanCity.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 11, 5 | [MtMoonPokecenter](MtMoonPokecenter.md) | 1 |
| 2 | 18, 5 | [MtMoon1F](MtMoon1F.md) | 1 |
| 3 | 24, 5 | [MtMoonB1F](MtMoonB1F.md) | 8 |
