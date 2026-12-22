# FuchsiaCity

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 15, 23 | Inaccessible decor | — | `TEXT_FUCHSIACITY_SIGN1` | [`FuchsiaCitySignText`](FuchsiaCity.md#fuchsiacitysigntext) |
| 25, 15 | Scenery | — | `TEXT_FUCHSIACITY_SIGN2` | [`FuchsiaCitySignText`](FuchsiaCity.md#fuchsiacitysigntext) |
| 17, 5 | Scenery | — | `TEXT_FUCHSIACITY_SAFARI_GAME_SIGN` | [`FuchsiaCitySafariGameSignText`](FuchsiaCity.md#fuchsiacitysafarigamesigntext) |
| 6, 13 | Scenery | — | `TEXT_FUCHSIACITY_MART_SIGN` | `MartSignText` |
| 20, 27 | Scenery | — | `TEXT_FUCHSIACITY_POKECENTER_SIGN` | `PokeCenterSignText` |
| 27, 29 | Scenery | — | `TEXT_FUCHSIACITY_WARDENS_HOME_SIGN` | [`FuchsiaCityWardensHomeSignText`](FuchsiaCity.md#fuchsiacitywardenshomesigntext) |
| 21, 15 | Scenery | — | `TEXT_FUCHSIACITY_SAFARI_ZONE_SIGN` | [`FuchsiaCitySafariZoneSignText`](FuchsiaCity.md#fuchsiacitysafarizonesigntext) |
| 5, 29 | Scenery | — | `TEXT_FUCHSIACITY_GYM_SIGN` | [`FuchsiaCityGymSignText`](FuchsiaCity.md#fuchsiacitygymsigntext) |
| 33, 7 | Scenery | — | `TEXT_FUCHSIACITY_CHANSEY_SIGN` | [`FuchsiaCityChanseySignText`](FuchsiaCity.md#fuchsiacitychanseysigntext) |
| 27, 7 | Scenery | — | `TEXT_FUCHSIACITY_VOLTORB_SIGN` | [`FuchsiaCityVoltorbSignText`](FuchsiaCity.md#fuchsiacityvoltorbsigntext) |
| 13, 7 | Scenery | — | `TEXT_FUCHSIACITY_KANGASKHAN_SIGN` | [`FuchsiaCityKangaskhanSignText`](FuchsiaCity.md#fuchsiacitykangaskhansigntext) |
| 31, 13 | Scenery | — | `TEXT_FUCHSIACITY_SLOWPOKE_SIGN` | [`FuchsiaCitySlowpokeSignText`](FuchsiaCity.md#fuchsiacityslowpokesigntext) |
| 13, 15 | Scenery | — | `TEXT_FUCHSIACITY_LAPRAS_SIGN` | [`FuchsiaCityLaprasSignText`](FuchsiaCity.md#fuchsiacitylaprassigntext) |
| 7, 7 | Scenery | — | `TEXT_FUCHSIACITY_FOSSIL_SIGN` | [`FuchsiaCityFossilSignText`](FuchsiaCity.md#fuchsiacityfossilsignomanytetext) |
| 10, 12 | `FUCHSIACITY_YOUNGSTER1` | Walks east–west | `TEXT_FUCHSIACITY_YOUNGSTER1` | [`FuchsiaCityYoungster1Text`](FuchsiaCity.md#fuchsiacityyoungster1text) |
| 28, 17 | `FUCHSIACITY_GAMBLER` | Walks east–west | `TEXT_FUCHSIACITY_GAMBLER` | [`FuchsiaCityGamblerText`](FuchsiaCity.md#fuchsiacitygamblertext) |
| 30, 14 | `FUCHSIACITY_ERIK` | Stationary, facing south | `TEXT_FUCHSIACITY_ERIK` | [`FuchsiaCityErikText`](FuchsiaCity.md#fuchsiacityeriktext) |
| 24, 8 | `FUCHSIACITY_YOUNGSTER2` | Stationary, facing north | `TEXT_FUCHSIACITY_YOUNGSTER2` | [`FuchsiaCityYoungster2Text`](FuchsiaCity.md#fuchsiacityyoungster2text) |
| 31, 5 | `FUCHSIACITY_CHANSEY` | Walk, all directions | `TEXT_FUCHSIACITY_CHANSEY` | [`FuchsiaCityPokemonText`](FuchsiaCity.md#fuchsiacitypokemontext) |
| 25, 6 | `FUCHSIACITY_VOLTORB` | Stationary, any direction | `TEXT_FUCHSIACITY_VOLTORB` | [`FuchsiaCityPokemonText`](FuchsiaCity.md#fuchsiacitypokemontext) |
| 12, 6 | `FUCHSIACITY_KANGASKHAN` | Walks east–west | `TEXT_FUCHSIACITY_KANGASKHAN` | [`FuchsiaCityPokemonText`](FuchsiaCity.md#fuchsiacitypokemontext) |
| 30, 12 | `FUCHSIACITY_SLOWPOKE` | Walks east–west | `TEXT_FUCHSIACITY_SLOWPOKE` | [`FuchsiaCityPokemonText`](FuchsiaCity.md#fuchsiacitypokemontext) |
| 8, 17 | `FUCHSIACITY_LAPRAS` | Walk, all directions | `TEXT_FUCHSIACITY_LAPRAS` | [`FuchsiaCityPokemonText`](FuchsiaCity.md#fuchsiacitypokemontext) |
| 6, 5 | `FUCHSIACITY_FOSSIL` | Stationary, any direction | `TEXT_FUCHSIACITY_FOSSIL` | [`FuchsiaCityPokemonText`](FuchsiaCity.md#fuchsiacitypokemontext) |

## Conditions and sequence

### `scripts/FuchsiaCity.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`FuchsiaCityChanseySignText`](FuchsiaCity.md#fuchsiacitychanseysigntext) | 72–77 | Text [`_FuchsiaCityChanseySignText`](FuchsiaCity.md#fuchsiacitychanseysigntext) |
| [`FuchsiaCityVoltorbSignText`](FuchsiaCity.md#fuchsiacityvoltorbsigntext) | 84–89 | Text [`_FuchsiaCityVoltorbSignText`](FuchsiaCity.md#fuchsiacityvoltorbsigntext) |
| [`FuchsiaCityKangaskhanSignText`](FuchsiaCity.md#fuchsiacitykangaskhansigntext) | 96–101 | Text [`_FuchsiaCityKangaskhanSignText`](FuchsiaCity.md#fuchsiacitykangaskhansigntext) |
| [`FuchsiaCitySlowpokeSignText`](FuchsiaCity.md#fuchsiacityslowpokesigntext) | 108–113 | Text [`_FuchsiaCitySlowpokeSignText`](FuchsiaCity.md#fuchsiacityslowpokesigntext) |
| [`FuchsiaCityLaprasSignText`](FuchsiaCity.md#fuchsiacitylaprassigntext) | 120–125 | Text [`_FuchsiaCityLaprasSignText`](FuchsiaCity.md#fuchsiacitylaprassigntext) |
| [`FuchsiaCityFossilSignText`](FuchsiaCity.md#fuchsiacityfossilsignomanytetext) | 132–139 | Check `EVENT_GOT_DOME_FOSSIL` → initially set: `.got_dome_fossil` · Check `EVENT_GOT_HELIX_FOSSIL` → initially set: `.got_helix_fossil` · Text [`_FuchsiaCityFossilSignUndeterminedText`](FuchsiaCity.md#fuchsiacityfossilsignundeterminedtext) |
| `FuchsiaCityFossilSignText.got_dome_fossil` | 141–144 | Text [`_FuchsiaCityFossilSignOmanyteText`](FuchsiaCity.md#fuchsiacityfossilsignomanytetext) · To `.display` |
| `FuchsiaCityFossilSignText.got_helix_fossil` | 146–148 | Text [`_FuchsiaCityFossilSignKabutoText`](FuchsiaCity.md#fuchsiacityfossilsignkabutotext) |

## English dialogue

### FuchsiaCityYoungster1Text

`_FuchsiaCityYoungster1Text` · [text/FuchsiaCity.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L1) · `FuchsiaCityYoungster1Text`

~~~text
Did you try the
SAFARI GAME? Some
POKéMON can only
be caught there.
~~~

### FuchsiaCityGamblerText

`_FuchsiaCityGamblerText` · [text/FuchsiaCity.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L8) · `FuchsiaCityGamblerText`

~~~text
SAFARI ZONE has a
zoo in front of
the entrance.

Out back is the
SAFARI GAME for
catching POKéMON.
~~~

### FuchsiaCityErikText

`_FuchsiaCityErikText` · [text/FuchsiaCity.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L18) · `FuchsiaCityErikText`

~~~text
ERIK: Where's
SARA? I said I'd
meet her here.
~~~

### FuchsiaCityYoungster2Text

`_FuchsiaCityYoungster2Text` · [text/FuchsiaCity.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L24) · `FuchsiaCityYoungster2Text`

~~~text
That item ball in
there is really a
POKéMON.
~~~

### FuchsiaCityPokemonText

`_FuchsiaCityPokemonText` · [text/FuchsiaCity.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L30) · `FuchsiaCityPokemonText`

~~~text
!
~~~

### FuchsiaCitySignText

`_FuchsiaCitySignText` · [text/FuchsiaCity.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L34) · `FuchsiaCitySignText`

~~~text
FUCHSIA CITY
Behold! It's
Passion Pink!
~~~

### FuchsiaCitySafariGameSignText

`_FuchsiaCitySafariGameSignText` · [text/FuchsiaCity.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L40) · `FuchsiaCitySafariGameSignText`

~~~text
SAFARI GAME
POKéMON-U-CATCH!
~~~

### FuchsiaCityWardensHomeSignText

`_FuchsiaCityWardensHomeSignText` · [text/FuchsiaCity.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L45) · `FuchsiaCityWardensHomeSignText`

~~~text
SAFARI ZONE
WARDEN's HOME
~~~

### FuchsiaCitySafariZoneSignText

`_FuchsiaCitySafariZoneSignText` · [text/FuchsiaCity.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L50) · `FuchsiaCitySafariZoneSignText`

~~~text
POKéMON PARADISE
SAFARI ZONE
~~~

### FuchsiaCityGymSignText

`_FuchsiaCityGymSignText` · [text/FuchsiaCity.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L55) · `FuchsiaCityGymSignText`

~~~text
FUCHSIA CITY
POKéMON GYM
LEADER: KOGA

The Poisonous
Ninja Master
~~~

### FuchsiaCityChanseySignText

`_FuchsiaCityChanseySignText` · [text/FuchsiaCity.asm:64](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L64) · `FuchsiaCityChanseySignText.Text`

~~~text
Name: CHANSEY

Catching one is
all up to chance.
~~~

### FuchsiaCityVoltorbSignText

`_FuchsiaCityVoltorbSignText` · [text/FuchsiaCity.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L71) · `FuchsiaCityVoltorbSignText.Text`

~~~text
Name: VOLTORB

The very image of
a POKé BALL.
~~~

### FuchsiaCityKangaskhanSignText

`_FuchsiaCityKangaskhanSignText` · [text/FuchsiaCity.asm:78](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L78) · `FuchsiaCityKangaskhanSignText.Text`

~~~text
Name: KANGASKHAN

A maternal POKéMON
that raises its
young in a pouch
on its belly.
~~~

### FuchsiaCitySlowpokeSignText

`_FuchsiaCitySlowpokeSignText` · [text/FuchsiaCity.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L87) · `FuchsiaCitySlowpokeSignText.Text`

~~~text
Name: SLOWPOKE

Friendly and very
slow moving.
~~~

### FuchsiaCityLaprasSignText

`_FuchsiaCityLaprasSignText` · [text/FuchsiaCity.asm:94](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L94) · `FuchsiaCityLaprasSignText.Text`

~~~text
Name: LAPRAS

A.K.A. the king
of the seas.
~~~

### FuchsiaCityFossilSignOmanyteText

`_FuchsiaCityFossilSignOmanyteText` · [text/FuchsiaCity.asm:101](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L101) · `FuchsiaCityFossilSignText.OmanyteText`

~~~text
Name: OMANYTE

A POKéMON that
was resurrected
from a fossil.
~~~

### FuchsiaCityFossilSignKabutoText

`_FuchsiaCityFossilSignKabutoText` · [text/FuchsiaCity.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L109) · `FuchsiaCityFossilSignText.KabutoText`

~~~text
Name: KABUTO

A POKéMON that
was resurrected
from a fossil.
~~~

### FuchsiaCityFossilSignUndeterminedText

`_FuchsiaCityFossilSignUndeterminedText` · [text/FuchsiaCity.asm:117](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaCity.asm#L117) · `FuchsiaCityFossilSignText.UndeterminedText`

~~~text
...
~~~

## Exits and connections

Sources · `data/maps/objects/FuchsiaCity.asm` and `data/maps/headers/FuchsiaCity.asm`

South → [Route19](Route19.md) · West → [Route18](Route18.md) · East → [Route15](Route15.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 5, 13 | [FuchsiaMart](FuchsiaMart.md) | 1 |
| 2 | 11, 27 | [FuchsiaBillsGrandpasHouse](FuchsiaBillsGrandpasHouse.md) | 1 |
| 3 | 19, 27 | [FuchsiaPokecenter](FuchsiaPokecenter.md) | 1 |
| 4 | 27, 27 | [WardensHouse](WardensHouse.md) | 1 |
| 5 | 18, 3 | [SafariZoneGate](SafariZoneGate.md) | 1 |
| 6 | 5, 27 | [FuchsiaGym](FuchsiaGym.md) | 1 |
| 7 | 22, 13 | [FuchsiaMeetingRoom](FuchsiaMeetingRoom.md) | 1 |
| 8 | 31, 27 | [FuchsiaGoodRodHouse](FuchsiaGoodRodHouse.md) | 2 |
| 9 | 31, 24 | [FuchsiaGoodRodHouse](FuchsiaGoodRodHouse.md) | 1 |
