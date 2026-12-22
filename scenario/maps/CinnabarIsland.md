# CinnabarIsland

[Cinnabar Island](../cinnabar-island.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 9, 5 | Scenery | — | `TEXT_CINNABARISLAND_SIGN` | [`CinnabarIslandSignText`](CinnabarIsland.md#cinnabarislandsigntext) |
| 16, 11 | Scenery | — | `TEXT_CINNABARISLAND_MART_SIGN` | `MartSignText` |
| 12, 11 | Scenery | — | `TEXT_CINNABARISLAND_POKECENTER_SIGN` | `PokeCenterSignText` |
| 9, 11 | Scenery | — | `TEXT_CINNABARISLAND_POKEMONLAB_SIGN` | [`CinnabarIslandPokemonLabSignText`](CinnabarIsland.md#cinnabarislandpokemonlabsigntext) |
| 13, 3 | Scenery | — | `TEXT_CINNABARISLAND_GYM_SIGN` | [`CinnabarIslandGymSignText`](CinnabarIsland.md#cinnabarislandgymsigntext) |
| 12, 5 | `CINNABARISLAND_GIRL` | Walks east–west | `TEXT_CINNABARISLAND_GIRL` | [`CinnabarIslandGirlText`](CinnabarIsland.md#cinnabarislandgirltext) |
| 14, 6 | `CINNABARISLAND_GAMBLER` | Stationary, any direction | `TEXT_CINNABARISLAND_GAMBLER` | [`CinnabarIslandGamblerText`](CinnabarIsland.md#cinnabarislandgamblertext) |

## Conditions and sequence

### `scripts/CinnabarIsland.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CinnabarIsland_Script` | 2–9 | Clear `EVENT_MANSION_SWITCH_ON` · Clear `EVENT_LAB_STILL_REVIVING_FOSSIL` |
| `CinnabarIslandDefaultScript` | 17–43 | Check the Bag `SECRET_KEY` → present: back · Compare `wYCoord` to `4` → different: back · Compare `wXCoord` to `18` → different: back · Facing `PLAYER_DIR_UP` · Text [`_CinnabarIslandDoorIsLockedText`](CinnabarIsland.md#cinnabarislanddoorislockedtext) · Directorate `PAD_DOWN` |
| `CinnabarIslandDefaultScript` | 17–43 | Impaired procedure · Next → `CinnabarIslandPlayerMovingScript` |
| `CinnabarIslandPlayerMovingScript` | 46–52 | Next → `CinnabarIslandDefaultScript` |

## English dialogue

### CinnabarIslandDoorIsLockedText

`_CinnabarIslandDoorIsLockedText` · [text/CinnabarIsland.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarIsland.asm#L1) · `CinnabarIslandDoorIsLockedText`

~~~text
The door is
locked...
~~~

### CinnabarIslandGirlText

`_CinnabarIslandGirlText` · [text/CinnabarIsland.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarIsland.asm#L6) · `CinnabarIslandGirlText`

~~~text
CINNABAR GYM's
BLAINE is an odd
man who has lived
here for decades.
~~~

### CinnabarIslandGamblerText

`_CinnabarIslandGamblerText` · [text/CinnabarIsland.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarIsland.asm#L13) · `CinnabarIslandGamblerText`

~~~text
Scientists conduct
experiments in
the burned out
building.
~~~

### CinnabarIslandSignText

`_CinnabarIslandSignText` · [text/CinnabarIsland.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarIsland.asm#L20) · `CinnabarIslandSignText`

~~~text
CINNABAR ISLAND
The Fiery Town of
Burning Desire
~~~

### CinnabarIslandPokemonLabSignText

`_CinnabarIslandPokemonLabSignText` · [text/CinnabarIsland.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarIsland.asm#L26) · `CinnabarIslandPokemonLabSignText`

~~~text
POKéMON LAB
~~~

### CinnabarIslandGymSignText

`_CinnabarIslandGymSignText` · [text/CinnabarIsland.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarIsland.asm#L30) · `CinnabarIslandGymSignText`

~~~text
CINNABAR ISLAND
POKéMON GYM
LEADER: BLAINE

The Hot-Headed
Quiz Master!
~~~

## Exits and connections

Sources · `data/maps/objects/CinnabarIsland.asm` and `data/maps/headers/CinnabarIsland.asm`

North → [Route21](Route21.md) · East → [Route20](Route20.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 6, 3 | [PokemonMansion1F](PokemonMansion1F.md) | 2 |
| 2 | 18, 3 | [CinnabarGym](CinnabarGym.md) | 1 |
| 3 | 6, 9 | [CinnabarLab](CinnabarLab.md) | 1 |
| 4 | 11, 11 | [CinnabarPokecenter](CinnabarPokecenter.md) | 1 |
| 5 | 15, 11 | [CinnabarMart](CinnabarMart.md) | 1 |
