# LavenderTown

[Lavender Town](../lavender.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 11, 9 | Scenery | — | `TEXT_LAVENDERTOWN_SIGN` | [`LavenderTownSignText`](LavenderTown.md#lavendertownsigntext) |
| 9, 3 | Scenery | — | `TEXT_LAVENDERTOWN_SILPH_SCOPE_SIGN` | [`LavenderTownSilphScopeSignText`](LavenderTown.md#lavendertownsilphscopesigntext) |
| 16, 13 | Scenery | — | `TEXT_LAVENDERTOWN_MART_SIGN` | `MartSignText` |
| 4, 5 | Scenery | — | `TEXT_LAVENDERTOWN_POKECENTER_SIGN` | `PokeCenterSignText` |
| 5, 9 | Scenery | — | `TEXT_LAVENDERTOWN_POKEMON_HOUSE_SIGN` | [`LavenderTownPokemonHouseSignText`](LavenderTown.md#lavendertownpokemonhousesigntext) |
| 17, 7 | Scenery | — | `TEXT_LAVENDERTOWN_POKEMON_TOWER_SIGN` | [`LavenderTownPokemonTowerSignText`](LavenderTown.md#lavendertownpokemontowersigntext) |
| 15, 9 | `LAVENDERTOWN_LITTLE_GIRL` | Walk, all directions | `TEXT_LAVENDERTOWN_LITTLE_GIRL` | [`LavenderTownLittleGirlText`](LavenderTown.md#lavendertownlittlegirldoyoubelieveinghoststext) |
| 9, 10 | `LAVENDERTOWN_COOLTRAINER_M` | Stationary, any direction | `TEXT_LAVENDERTOWN_COOLTRAINER_M` | [`LavenderTownCooltrainerMText`](LavenderTown.md#lavendertowncooltrainermtext) |
| 8, 7 | `LAVENDERTOWN_SUPER_NERD` | Walks east–west | `TEXT_LAVENDERTOWN_SUPER_NERD` | [`LavenderTownSuperNerdText`](LavenderTown.md#lavendertownsupernerdtext) |

## Conditions and sequence

### `scripts/LavenderTown.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`LavenderTownLittleGirlText`](LavenderTown.md#lavendertownlittlegirldoyoubelieveinghoststext) | 17–25 | Text [`_LavenderTownLittleGirlDoYouBelieveInGhostsText`](LavenderTown.md#lavendertownlittlegirldoyoubelieveinghoststext) · Choice yes/no · Read `wCurrentMenuItem` · Text [`_LavenderTownLittleGirlHaHaGuessNotText`](LavenderTown.md#lavendertownlittlegirlhahaguessnottext) · Text [`_LavenderTownLittleGirlSoThereAreBelieversText`](LavenderTown.md#lavendertownlittlegirlsotherearebelieverstext) |

## English dialogue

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

## Exits and connections

Sources · `data/maps/objects/LavenderTown.asm` and `data/maps/headers/LavenderTown.asm`

North → [Route10](Route10.md) · South → [Route12](Route12.md) · West → [Route8](Route8.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 5 | [LavenderPokecenter](LavenderPokecenter.md) | 1 |
| 2 | 14, 5 | [PokemonTower1F](PokemonTower1F.md) | 1 |
| 3 | 7, 9 | [MrFujisHouse](MrFujisHouse.md) | 1 |
| 4 | 15, 13 | [LavenderMart](LavenderMart.md) | 1 |
| 5 | 3, 13 | [LavenderCuboneHouse](LavenderCuboneHouse.md) | 1 |
| 6 | 7, 13 | [NameRatersHouse](NameRatersHouse.md) | 1 |
