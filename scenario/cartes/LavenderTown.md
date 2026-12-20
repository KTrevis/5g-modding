# LavenderTown

[Lavanville](../lavanville.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 11, 9 | Décor | — | `TEXT_LAVENDERTOWN_SIGN` | [`LavenderTownSignText`](LavenderTown.md#lavendertownsigntext) |
| 9, 3 | Décor | — | `TEXT_LAVENDERTOWN_SILPH_SCOPE_SIGN` | [`LavenderTownSilphScopeSignText`](LavenderTown.md#lavendertownsilphscopesigntext) |
| 16, 13 | Décor | — | `TEXT_LAVENDERTOWN_MART_SIGN` | `MartSignText` |
| 4, 5 | Décor | — | `TEXT_LAVENDERTOWN_POKECENTER_SIGN` | `PokeCenterSignText` |
| 5, 9 | Décor | — | `TEXT_LAVENDERTOWN_POKEMON_HOUSE_SIGN` | [`LavenderTownPokemonHouseSignText`](LavenderTown.md#lavendertownpokemonhousesigntext) |
| 17, 7 | Décor | — | `TEXT_LAVENDERTOWN_POKEMON_TOWER_SIGN` | [`LavenderTownPokemonTowerSignText`](LavenderTown.md#lavendertownpokemontowersigntext) |
| 15, 9 | `LAVENDERTOWN_LITTLE_GIRL` | Marche, toutes directions | `TEXT_LAVENDERTOWN_LITTLE_GIRL` | [`LavenderTownLittleGirlText`](LavenderTown.md#lavendertownlittlegirldoyoubelieveinghoststext) |
| 9, 10 | `LAVENDERTOWN_COOLTRAINER_M` | Fixe, sans direction imposée | `TEXT_LAVENDERTOWN_COOLTRAINER_M` | [`LavenderTownCooltrainerMText`](LavenderTown.md#lavendertowncooltrainermtext) |
| 8, 7 | `LAVENDERTOWN_SUPER_NERD` | Marche, axe est–ouest | `TEXT_LAVENDERTOWN_SUPER_NERD` | [`LavenderTownSuperNerdText`](LavenderTown.md#lavendertownsupernerdtext) |

## Conditions et déroulement

### `scripts/LavenderTown.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`LavenderTownLittleGirlText`](LavenderTown.md#lavendertownlittlegirldoyoubelieveinghoststext) | 17–25 | Texte [`_LavenderTownLittleGirlDoYouBelieveInGhostsText`](LavenderTown.md#lavendertownlittlegirldoyoubelieveinghoststext) · Choix oui/non · Lire `wCurrentMenuItem` · Texte [`_LavenderTownLittleGirlHaHaGuessNotText`](LavenderTown.md#lavendertownlittlegirlhahaguessnottext) · Texte [`_LavenderTownLittleGirlSoThereAreBelieversText`](LavenderTown.md#lavendertownlittlegirlsotherearebelieverstext) |

## Dialogues anglais

### LavenderTownLittleGirlDoYouBelieveInGhostsText

`_LavenderTownLittleGirlDoYouBelieveInGhostsText` · [text/LavenderTown.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderTown.asm#L1) · `LavenderTownLittleGirlText.DoYouBelieveInGhostsText`

~~~text
Do you believe in
GHOSTs?
~~~

### LavenderTownLittleGirlSoThereAreBelieversText

`_LavenderTownLittleGirlSoThereAreBelieversText` · [text/LavenderTown.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderTown.asm#L6) · `LavenderTownLittleGirlText.SoThereAreBelieversText`

~~~text
Really? So there
are believers...
~~~

### LavenderTownLittleGirlHaHaGuessNotText

`_LavenderTownLittleGirlHaHaGuessNotText` · [text/LavenderTown.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderTown.asm#L11) · `LavenderTownLittleGirlText.HaHaGuessNotText`

~~~text
Hahaha, I guess
not.

That white hand
on your shoulder,
it's not real.
~~~

### LavenderTownCooltrainerMText

`_LavenderTownCooltrainerMText` · [text/LavenderTown.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderTown.asm#L20) · `LavenderTownCooltrainerMText`

~~~text
This town is known
as the grave site
of POKéMON.

Memorial services
are held in
POKéMON TOWER.
~~~

### LavenderTownSuperNerdText

`_LavenderTownSuperNerdText` · [text/LavenderTown.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderTown.asm#L30) · `LavenderTownSuperNerdText`

~~~text
GHOSTs appeared
in POKéMON TOWER.

I think they're
the spirits of
POKéMON that the
ROCKETs killed.
~~~

### LavenderTownSignText

`_LavenderTownSignText` · [text/LavenderTown.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderTown.asm#L40) · `LavenderTownSignText`

~~~text
LAVENDER TOWN
The Noble Purple
Town
~~~

### LavenderTownSilphScopeSignText

`_LavenderTownSilphScopeSignText` · [text/LavenderTown.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderTown.asm#L46) · `LavenderTownSilphScopeSignText`

~~~text
New SILPH SCOPE!

Make the Invisible
Plain to See!

SILPH CO.
~~~

### LavenderTownPokemonHouseSignText

`_LavenderTownPokemonHouseSignText` · [text/LavenderTown.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderTown.asm#L55) · `LavenderTownPokemonHouseSignText`

~~~text
LAVENDER VOLUNTEER
POKéMON HOUSE
~~~

### LavenderTownPokemonTowerSignText

`_LavenderTownPokemonTowerSignText` · [text/LavenderTown.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderTown.asm#L60) · `LavenderTownPokemonTowerSignText`

~~~text
May the Souls of
POKéMON Rest Easy
POKéMON TOWER
~~~

## Accès et passages

Sources · `data/maps/objects/LavenderTown.asm` et `data/maps/headers/LavenderTown.asm`

Nord → [Route10](Route10.md) · Sud → [Route12](Route12.md) · Ouest → [Route8](Route8.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 5 | [LavenderPokecenter](LavenderPokecenter.md) | 1 |
| 2 | 14, 5 | [PokemonTower1F](PokemonTower1F.md) | 1 |
| 3 | 7, 9 | [MrFujisHouse](MrFujisHouse.md) | 1 |
| 4 | 15, 13 | [LavenderMart](LavenderMart.md) | 1 |
| 5 | 3, 13 | [LavenderCuboneHouse](LavenderCuboneHouse.md) | 1 |
| 6 | 7, 13 | [NameRatersHouse](NameRatersHouse.md) | 1 |
