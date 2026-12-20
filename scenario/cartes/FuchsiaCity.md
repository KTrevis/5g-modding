# FuchsiaCity

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 15, 23 | Décor inaccessible | — | `TEXT_FUCHSIACITY_SIGN1` | [`FuchsiaCitySignText`](FuchsiaCity.md#fuchsiacitysigntext) |
| 25, 15 | Décor | — | `TEXT_FUCHSIACITY_SIGN2` | [`FuchsiaCitySignText`](FuchsiaCity.md#fuchsiacitysigntext) |
| 17, 5 | Décor | — | `TEXT_FUCHSIACITY_SAFARI_GAME_SIGN` | [`FuchsiaCitySafariGameSignText`](FuchsiaCity.md#fuchsiacitysafarigamesigntext) |
| 6, 13 | Décor | — | `TEXT_FUCHSIACITY_MART_SIGN` | `MartSignText` |
| 20, 27 | Décor | — | `TEXT_FUCHSIACITY_POKECENTER_SIGN` | `PokeCenterSignText` |
| 27, 29 | Décor | — | `TEXT_FUCHSIACITY_WARDENS_HOME_SIGN` | [`FuchsiaCityWardensHomeSignText`](FuchsiaCity.md#fuchsiacitywardenshomesigntext) |
| 21, 15 | Décor | — | `TEXT_FUCHSIACITY_SAFARI_ZONE_SIGN` | [`FuchsiaCitySafariZoneSignText`](FuchsiaCity.md#fuchsiacitysafarizonesigntext) |
| 5, 29 | Décor | — | `TEXT_FUCHSIACITY_GYM_SIGN` | [`FuchsiaCityGymSignText`](FuchsiaCity.md#fuchsiacitygymsigntext) |
| 33, 7 | Décor | — | `TEXT_FUCHSIACITY_CHANSEY_SIGN` | [`FuchsiaCityChanseySignText`](FuchsiaCity.md#fuchsiacitychanseysigntext) |
| 27, 7 | Décor | — | `TEXT_FUCHSIACITY_VOLTORB_SIGN` | [`FuchsiaCityVoltorbSignText`](FuchsiaCity.md#fuchsiacityvoltorbsigntext) |
| 13, 7 | Décor | — | `TEXT_FUCHSIACITY_KANGASKHAN_SIGN` | [`FuchsiaCityKangaskhanSignText`](FuchsiaCity.md#fuchsiacitykangaskhansigntext) |
| 31, 13 | Décor | — | `TEXT_FUCHSIACITY_SLOWPOKE_SIGN` | [`FuchsiaCitySlowpokeSignText`](FuchsiaCity.md#fuchsiacityslowpokesigntext) |
| 13, 15 | Décor | — | `TEXT_FUCHSIACITY_LAPRAS_SIGN` | [`FuchsiaCityLaprasSignText`](FuchsiaCity.md#fuchsiacitylaprassigntext) |
| 7, 7 | Décor | — | `TEXT_FUCHSIACITY_FOSSIL_SIGN` | [`FuchsiaCityFossilSignText`](FuchsiaCity.md#fuchsiacityfossilsignomanytetext) |
| 10, 12 | `FUCHSIACITY_YOUNGSTER1` | Marche, axe est–ouest | `TEXT_FUCHSIACITY_YOUNGSTER1` | [`FuchsiaCityYoungster1Text`](FuchsiaCity.md#fuchsiacityyoungster1text) |
| 28, 17 | `FUCHSIACITY_GAMBLER` | Marche, axe est–ouest | `TEXT_FUCHSIACITY_GAMBLER` | [`FuchsiaCityGamblerText`](FuchsiaCity.md#fuchsiacitygamblertext) |
| 30, 14 | `FUCHSIACITY_ERIK` | Fixe, sud | `TEXT_FUCHSIACITY_ERIK` | [`FuchsiaCityErikText`](FuchsiaCity.md#fuchsiacityeriktext) |
| 24, 8 | `FUCHSIACITY_YOUNGSTER2` | Fixe, nord | `TEXT_FUCHSIACITY_YOUNGSTER2` | [`FuchsiaCityYoungster2Text`](FuchsiaCity.md#fuchsiacityyoungster2text) |
| 31, 5 | `FUCHSIACITY_CHANSEY` | Marche, toutes directions | `TEXT_FUCHSIACITY_CHANSEY` | [`FuchsiaCityPokemonText`](FuchsiaCity.md#fuchsiacitypokemontext) |
| 25, 6 | `FUCHSIACITY_VOLTORB` | Fixe, sans direction imposée | `TEXT_FUCHSIACITY_VOLTORB` | [`FuchsiaCityPokemonText`](FuchsiaCity.md#fuchsiacitypokemontext) |
| 12, 6 | `FUCHSIACITY_KANGASKHAN` | Marche, axe est–ouest | `TEXT_FUCHSIACITY_KANGASKHAN` | [`FuchsiaCityPokemonText`](FuchsiaCity.md#fuchsiacitypokemontext) |
| 30, 12 | `FUCHSIACITY_SLOWPOKE` | Marche, axe est–ouest | `TEXT_FUCHSIACITY_SLOWPOKE` | [`FuchsiaCityPokemonText`](FuchsiaCity.md#fuchsiacitypokemontext) |
| 8, 17 | `FUCHSIACITY_LAPRAS` | Marche, toutes directions | `TEXT_FUCHSIACITY_LAPRAS` | [`FuchsiaCityPokemonText`](FuchsiaCity.md#fuchsiacitypokemontext) |
| 6, 5 | `FUCHSIACITY_FOSSIL` | Fixe, sans direction imposée | `TEXT_FUCHSIACITY_FOSSIL` | [`FuchsiaCityPokemonText`](FuchsiaCity.md#fuchsiacitypokemontext) |

## Conditions et déroulement

### `scripts/FuchsiaCity.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`FuchsiaCityChanseySignText`](FuchsiaCity.md#fuchsiacitychanseysigntext) | 72–77 | Texte [`_FuchsiaCityChanseySignText`](FuchsiaCity.md#fuchsiacitychanseysigntext) |
| [`FuchsiaCityVoltorbSignText`](FuchsiaCity.md#fuchsiacityvoltorbsigntext) | 84–89 | Texte [`_FuchsiaCityVoltorbSignText`](FuchsiaCity.md#fuchsiacityvoltorbsigntext) |
| [`FuchsiaCityKangaskhanSignText`](FuchsiaCity.md#fuchsiacitykangaskhansigntext) | 96–101 | Texte [`_FuchsiaCityKangaskhanSignText`](FuchsiaCity.md#fuchsiacitykangaskhansigntext) |
| [`FuchsiaCitySlowpokeSignText`](FuchsiaCity.md#fuchsiacityslowpokesigntext) | 108–113 | Texte [`_FuchsiaCitySlowpokeSignText`](FuchsiaCity.md#fuchsiacityslowpokesigntext) |
| [`FuchsiaCityLaprasSignText`](FuchsiaCity.md#fuchsiacitylaprassigntext) | 120–125 | Texte [`_FuchsiaCityLaprasSignText`](FuchsiaCity.md#fuchsiacitylaprassigntext) |
| [`FuchsiaCityFossilSignText`](FuchsiaCity.md#fuchsiacityfossilsignomanytetext) | 132–139 | Tester `EVENT_GOT_DOME_FOSSIL` → actif au départ : `.got_dome_fossil` · Tester `EVENT_GOT_HELIX_FOSSIL` → actif au départ : `.got_helix_fossil` · Texte [`_FuchsiaCityFossilSignUndeterminedText`](FuchsiaCity.md#fuchsiacityfossilsignundeterminedtext) |
| `FuchsiaCityFossilSignText.got_dome_fossil` | 141–144 | Texte [`_FuchsiaCityFossilSignOmanyteText`](FuchsiaCity.md#fuchsiacityfossilsignomanytetext) · Vers `.display` |
| `FuchsiaCityFossilSignText.got_helix_fossil` | 146–148 | Texte [`_FuchsiaCityFossilSignKabutoText`](FuchsiaCity.md#fuchsiacityfossilsignkabutotext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/FuchsiaCity.asm` et `data/maps/headers/FuchsiaCity.asm`

Sud → [Route19](Route19.md) · Ouest → [Route18](Route18.md) · Est → [Route15](Route15.md)

| N° | X, Y | Destination | Entrée cible |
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
