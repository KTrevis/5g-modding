# SaffronCity

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 17, 5 | Scenery | — | `TEXT_SAFFRONCITY_SIGN` | [`SaffronCitySignText`](SaffronCity.md#saffroncitysigntext) |
| 27, 5 | Scenery | — | `TEXT_SAFFRONCITY_FIGHTING_DOJO_SIGN` | [`SaffronCityFightingDojoSignText`](SaffronCity.md#saffroncityfightingdojosigntext) |
| 35, 5 | Scenery | — | `TEXT_SAFFRONCITY_GYM_SIGN` | [`SaffronCityGymSignText`](SaffronCity.md#saffroncitygymsigntext) |
| 26, 11 | Scenery | — | `TEXT_SAFFRONCITY_MART_SIGN` | `MartSignText` |
| 39, 19 | Scenery | — | `TEXT_SAFFRONCITY_TRAINER_TIPS1` | [`SaffronCityTrainerTips1Text`](SaffronCity.md#saffroncitytrainertips1text) |
| 5, 21 | Scenery | — | `TEXT_SAFFRONCITY_TRAINER_TIPS2` | [`SaffronCityTrainerTips2Text`](SaffronCity.md#saffroncitytrainertips2text) |
| 15, 21 | Scenery | — | `TEXT_SAFFRONCITY_SILPH_CO_SIGN` | [`SaffronCitySilphCoSignText`](SaffronCity.md#saffroncitysilphcosigntext) |
| 10, 29 | Scenery | — | `TEXT_SAFFRONCITY_POKECENTER_SIGN` | `PokeCenterSignText` |
| 27, 29 | Scenery | — | `TEXT_SAFFRONCITY_MR_PSYCHICS_HOUSE_SIGN` | [`SaffronCityMrPsychicsHouseSignText`](SaffronCity.md#saffroncitymrpsychicshousesigntext) |
| 1, 19 | Scenery | — | `TEXT_SAFFRONCITY_SILPH_CO_LATEST_PRODUCT_SIGN` | [`SaffronCitySilphCoLatestProductSignText`](SaffronCity.md#saffroncitysilphcolatestproductsigntext) |
| 7, 6 | `SAFFRONCITY_ROCKET1` · initially visible (`TOGGLE_SAFFRON_CITY_1`) | Stationary, any direction | `TEXT_SAFFRONCITY_ROCKET1` | [`SaffronCityRocket1Text`](SaffronCity.md#saffroncityrocket1text) |
| 20, 8 | `SAFFRONCITY_ROCKET2` · initially visible (`TOGGLE_SAFFRON_CITY_2`) | Walks east–west | `TEXT_SAFFRONCITY_ROCKET2` | [`SaffronCityRocket2Text`](SaffronCity.md#saffroncityrocket2text) |
| 34, 4 | `SAFFRONCITY_ROCKET3` · initially visible (`TOGGLE_SAFFRON_CITY_3`) | Stationary, any direction | `TEXT_SAFFRONCITY_ROCKET3` | [`SaffronCityRocket3Text`](SaffronCity.md#saffroncityrocket3text) |
| 13, 12 | `SAFFRONCITY_ROCKET4` · initially visible (`TOGGLE_SAFFRON_CITY_4`) | Stationary, any direction | `TEXT_SAFFRONCITY_ROCKET4` | [`SaffronCityRocket4Text`](SaffronCity.md#saffroncityrocket4text) |
| 11, 25 | `SAFFRONCITY_ROCKET5` · initially visible (`TOGGLE_SAFFRON_CITY_5`) | Walks east–west | `TEXT_SAFFRONCITY_ROCKET5` | [`SaffronCityRocket5Text`](SaffronCity.md#saffroncityrocket5text) |
| 32, 13 | `SAFFRONCITY_ROCKET6` · initially visible (`TOGGLE_SAFFRON_CITY_6`) | Walks east–west | `TEXT_SAFFRONCITY_ROCKET6` | [`SaffronCityRocket6Text`](SaffronCity.md#saffroncityrocket6text) |
| 18, 30 | `SAFFRONCITY_ROCKET7` · initially visible (`TOGGLE_SAFFRON_CITY_7`) | Walks east–west | `TEXT_SAFFRONCITY_ROCKET7` | [`SaffronCityRocket7Text`](SaffronCity.md#saffroncityrocket7text) |
| 8, 14 | `SAFFRONCITY_SCIENTIST` · initially hidden (`TOGGLE_SAFFRON_CITY_8`) | Walk, all directions | `TEXT_SAFFRONCITY_SCIENTIST` | [`SaffronCityScientistText`](SaffronCity.md#saffroncityscientisttext) |
| 23, 23 | `SAFFRONCITY_SILPH_WORKER_M` · initially hidden (`TOGGLE_SAFFRON_CITY_9`) | Stationary, any direction | `TEXT_SAFFRONCITY_SILPH_WORKER_M` | [`SaffronCitySilphWorkerMText`](SaffronCity.md#saffroncitysilphworkermtext) |
| 17, 30 | `SAFFRONCITY_SILPH_WORKER_F` · initially hidden (`TOGGLE_SAFFRON_CITY_A`) | Walks east–west | `TEXT_SAFFRONCITY_SILPH_WORKER_F` | [`SaffronCitySilphWorkerFText`](SaffronCity.md#saffroncitysilphworkerftext) |
| 30, 12 | `SAFFRONCITY_GENTLEMAN` · initially hidden (`TOGGLE_SAFFRON_CITY_B`) | Stationary, facing south | `TEXT_SAFFRONCITY_GENTLEMAN` | [`SaffronCityGentlemanText`](SaffronCity.md#saffroncitygentlemantext) |
| 31, 12 | `SAFFRONCITY_PIDGEOT` · initially hidden (`TOGGLE_SAFFRON_CITY_C`) | Stationary, facing south | `TEXT_SAFFRONCITY_PIDGEOT` | [`SaffronCityPidgeotText`](SaffronCity.md#saffroncitypidgeottext) |
| 18, 8 | `SAFFRONCITY_ROCKER` · initially hidden (`TOGGLE_SAFFRON_CITY_D`) | Stationary, facing north | `TEXT_SAFFRONCITY_ROCKER` | [`SaffronCityRockerText`](SaffronCity.md#saffroncityrockertext) |
| 18, 22 | `SAFFRONCITY_ROCKET8` · initially visible (`TOGGLE_SAFFRON_CITY_E`) | Stationary, facing south | `TEXT_SAFFRONCITY_ROCKET8` | [`SaffronCityRocket8Text`](SaffronCity.md#saffroncityrocket8text) |
| 19, 22 | `SAFFRONCITY_ROCKET9` · initially hidden (`TOGGLE_SAFFRON_CITY_F`) | Stationary, facing south | `TEXT_SAFFRONCITY_ROCKET9` | [`SaffronCityRocket9Text`](SaffronCity.md#saffroncityrocket9text) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### SaffronCityRocket1Text

`_SaffronCityRocket1Text` · [text/SaffronCity.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L1) · `SaffronCityRocket1Text`

~~~text
What do you want?
Get lost!
~~~

### SaffronCityRocket2Text

`_SaffronCityRocket2Text` · [text/SaffronCity.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L6) · `SaffronCityRocket2Text`

~~~text
BOSS said he'll
take this town!
~~~

### SaffronCityRocket3Text

`_SaffronCityRocket3Text` · [text/SaffronCity.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L11) · `SaffronCityRocket3Text`

~~~text
Get out of the
way!
~~~

### SaffronCityRocket4Text

`_SaffronCityRocket4Text` · [text/SaffronCity.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L16) · `SaffronCityRocket4Text`

~~~text
SAFFRON belongs
to TEAM ROCKET!
~~~

### SaffronCityRocket5Text

`_SaffronCityRocket5Text` · [text/SaffronCity.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L21) · `SaffronCityRocket5Text`

~~~text
Being evil makes
me feel so alive!
~~~

### SaffronCityRocket6Text

`_SaffronCityRocket6Text` · [text/SaffronCity.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L26) · `SaffronCityRocket6Text`

~~~text
Ow! Watch where
you're walking!
~~~

### SaffronCityRocket7Text

`_SaffronCityRocket7Text` · [text/SaffronCity.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L31) · `SaffronCityRocket7Text`

~~~text
With SILPH under
control, we can
exploit POKéMON
around the world!
~~~

### SaffronCityScientistText

`_SaffronCityScientistText` · [text/SaffronCity.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L38) · `SaffronCityScientistText`

~~~text
You beat TEAM
ROCKET all alone?
That's amazing!
~~~

### SaffronCitySilphWorkerMText

`_SaffronCitySilphWorkerMText` · [text/SaffronCity.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L44) · `SaffronCitySilphWorkerMText`

~~~text
Yeah! TEAM ROCKET
is gone!
It's safe to go
out again!
~~~

### SaffronCitySilphWorkerFText

`_SaffronCitySilphWorkerFText` · [text/SaffronCity.asm:51](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L51) · `SaffronCitySilphWorkerFText`

~~~text
People should be
flocking back to
SAFFRON now.
~~~

### SaffronCityGentlemanText

`_SaffronCityGentlemanText` · [text/SaffronCity.asm:57](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L57) · `SaffronCityGentlemanText`

~~~text
I flew here on my
PIDGEOT when I
read about SILPH.

It's already over?
I missed the
media action.
~~~

### SaffronCityPidgeotText

`_SaffronCityPidgeotText` · [text/SaffronCity.asm:67](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L67) · `SaffronCityPidgeotText`

~~~text
PIDGEOT: Bi bibii!
~~~

### SaffronCityRockerText

`_SaffronCityRockerText` · [text/SaffronCity.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L71) · `SaffronCityRockerText`

~~~text
I saw ROCKET
BOSS escaping
SILPH's building.
~~~

### SaffronCityRocket8Text

`_SaffronCityRocket8Text` · [text/SaffronCity.asm:77](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L77) · `SaffronCityRocket8Text`

~~~text
I'm a security
guard.

Suspicious kids I
don't allow in!
~~~

### SaffronCityRocket9Text

`_SaffronCityRocket9Text` · [text/SaffronCity.asm:85](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L85) · `SaffronCityRocket9Text`

~~~text
...
Snore...

Hah! He's taking
a snooze!
~~~

### SaffronCitySignText

`_SaffronCitySignText` · [text/SaffronCity.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L93) · `SaffronCitySignText`

~~~text
SAFFRON CITY
Shining, Golden
Land of Commerce
~~~

### SaffronCityFightingDojoSignText

`_SaffronCityFightingDojoSignText` · [text/SaffronCity.asm:99](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L99) · `SaffronCityFightingDojoSignText`

~~~text
FIGHTING DOJO
~~~

### SaffronCityGymSignText

`_SaffronCityGymSignText` · [text/SaffronCity.asm:103](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L103) · `SaffronCityGymSignText`

~~~text
SAFFRON CITY
POKéMON GYM
LEADER: SABRINA

The Master of
Psychic POKéMON!
~~~

### SaffronCityTrainerTips1Text

`_SaffronCityTrainerTips1Text` · [text/SaffronCity.asm:112](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L112) · `SaffronCityTrainerTips1Text`

~~~text
TRAINER TIPS

FULL HEAL cures
all ailments like
sleep and burns.

It costs a bit
more, but it's
more convenient.
~~~

### SaffronCityTrainerTips2Text

`_SaffronCityTrainerTips2Text` · [text/SaffronCity.asm:124](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L124) · `SaffronCityTrainerTips2Text`

~~~text
TRAINER TIPS

New GREAT BALL
offers improved
capture rates.

Try it on those
hard-to-catch
POKéMON.
~~~

### SaffronCitySilphCoSignText

`_SaffronCitySilphCoSignText` · [text/SaffronCity.asm:136](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L136) · `SaffronCitySilphCoSignText`

~~~text
SILPH CO.
OFFICE BUILDING
~~~

### SaffronCityMrPsychicsHouseSignText

`_SaffronCityMrPsychicsHouseSignText` · [text/SaffronCity.asm:141](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L141) · `SaffronCityMrPsychicsHouseSignText`

~~~text
MR.PSYCHIC's
HOUSE
~~~

### SaffronCitySilphCoLatestProductSignText

`_SaffronCitySilphCoLatestProductSignText` · [text/SaffronCity.asm:146](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronCity.asm#L146) · `SaffronCitySilphCoLatestProductSignText`

~~~text
SILPH's latest
product!

Release to be
determined...
~~~

## Exits and connections

Sources · `data/maps/objects/SaffronCity.asm` and `data/maps/headers/SaffronCity.asm`

North → [Route5](Route5.md) · South → [Route6](Route6.md) · West → [Route7](Route7.md) · East → [Route8](Route8.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 7, 5 | [CopycatsHouse1F](CopycatsHouse1F.md) | 1 |
| 2 | 26, 3 | [FightingDojo](FightingDojo.md) | 1 |
| 3 | 34, 3 | [SaffronGym](SaffronGym.md) | 1 |
| 4 | 13, 11 | [SaffronPidgeyHouse](SaffronPidgeyHouse.md) | 1 |
| 5 | 25, 11 | [SaffronMart](SaffronMart.md) | 1 |
| 6 | 18, 21 | [SilphCo1F](SilphCo1F.md) | 1 |
| 7 | 9, 29 | [SaffronPokecenter](SaffronPokecenter.md) | 1 |
| 8 | 29, 29 | [MrPsychicsHouse](MrPsychicsHouse.md) | 1 |
