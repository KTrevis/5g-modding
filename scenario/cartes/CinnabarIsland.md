# CinnabarIsland

[Cramois'Île](../cramois-ile.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 9, 5 | Décor | — | `TEXT_CINNABARISLAND_SIGN` | [`CinnabarIslandSignText`](CinnabarIsland.md#cinnabarislandsigntext) |
| 16, 11 | Décor | — | `TEXT_CINNABARISLAND_MART_SIGN` | `MartSignText` |
| 12, 11 | Décor | — | `TEXT_CINNABARISLAND_POKECENTER_SIGN` | `PokeCenterSignText` |
| 9, 11 | Décor | — | `TEXT_CINNABARISLAND_POKEMONLAB_SIGN` | [`CinnabarIslandPokemonLabSignText`](CinnabarIsland.md#cinnabarislandpokemonlabsigntext) |
| 13, 3 | Décor | — | `TEXT_CINNABARISLAND_GYM_SIGN` | [`CinnabarIslandGymSignText`](CinnabarIsland.md#cinnabarislandgymsigntext) |
| 12, 5 | `CINNABARISLAND_GIRL` | Marche, axe est–ouest | `TEXT_CINNABARISLAND_GIRL` | [`CinnabarIslandGirlText`](CinnabarIsland.md#cinnabarislandgirltext) |
| 14, 6 | `CINNABARISLAND_GAMBLER` | Fixe, sans direction imposée | `TEXT_CINNABARISLAND_GAMBLER` | [`CinnabarIslandGamblerText`](CinnabarIsland.md#cinnabarislandgamblertext) |

## Conditions et déroulement

### `scripts/CinnabarIsland.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CinnabarIsland_Script` | 2–9 | Effacer `EVENT_MANSION_SWITCH_ON` · Effacer `EVENT_LAB_STILL_REVIVING_FOSSIL` |
| `CinnabarIslandDefaultScript` | 17–43 | Vérifier le sac `SECRET_KEY` → présent : retour · Comparer `wYCoord` à `4` → différent : retour · Comparer `wXCoord` à `18` → différent : retour · Orientation `PLAYER_DIR_UP` · Texte [`_CinnabarIslandDoorIsLockedText`](CinnabarIsland.md#cinnabarislanddoorislockedtext) · Direction `PAD_DOWN` |
| `CinnabarIslandDefaultScript` | 17–43 | Marche imposée · Suite → `CinnabarIslandPlayerMovingScript` |
| `CinnabarIslandPlayerMovingScript` | 46–52 | Suite → `CinnabarIslandDefaultScript` |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/CinnabarIsland.asm` et `data/maps/headers/CinnabarIsland.asm`

Nord → [Route21](Route21.md) · Est → [Route20](Route20.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 6, 3 | [PokemonMansion1F](PokemonMansion1F.md) | 2 |
| 2 | 18, 3 | [CinnabarGym](CinnabarGym.md) | 1 |
| 3 | 6, 9 | [CinnabarLab](CinnabarLab.md) | 1 |
| 4 | 11, 11 | [CinnabarPokecenter](CinnabarPokecenter.md) | 1 |
| 5 | 15, 11 | [CinnabarMart](CinnabarMart.md) | 1 |
