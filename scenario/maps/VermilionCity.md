# VermilionCity

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 27, 3 | Scenery | — | `TEXT_VERMILIONCITY_SIGN` | [`VermilionCitySignText`](VermilionCity.md#vermilioncitysigntext) |
| 37, 13 | Scenery | — | `TEXT_VERMILIONCITY_NOTICE_SIGN` | [`VermilionCityNoticeSignText`](VermilionCity.md#vermilioncitynoticesigntext) |
| 24, 13 | Scenery | — | `TEXT_VERMILIONCITY_MART_SIGN` | `MartSignText` |
| 12, 3 | Scenery | — | `TEXT_VERMILIONCITY_POKECENTER_SIGN` | `PokeCenterSignText` |
| 7, 13 | Scenery | — | `TEXT_VERMILIONCITY_POKEMON_FAN_CLUB_SIGN` | [`VermilionCityPokemonFanClubSignText`](VermilionCity.md#vermilioncitypokemonfanclubsigntext) |
| 7, 19 | Scenery | — | `TEXT_VERMILIONCITY_GYM_SIGN` | [`VermilionCityGymSignText`](VermilionCity.md#vermilioncitygymsigntext) |
| 29, 15 | Scenery | — | `TEXT_VERMILIONCITY_HARBOR_SIGN` | [`VermilionCityHarborSignText`](VermilionCity.md#vermilioncityharborsigntext) |
| 19, 7 | `VERMILIONCITY_BEAUTY` | Walks east–west | `TEXT_VERMILIONCITY_BEAUTY` | [`VermilionCityBeautyText`](VermilionCity.md#vermilioncitybeautytext) |
| 14, 6 | `VERMILIONCITY_GAMBLER1` | Stationary, any direction | `TEXT_VERMILIONCITY_GAMBLER1` | [`VermilionCityGambler1Text`](VermilionCity.md#vermilioncitygambler1didyouseetext) |
| 19, 30 | `VERMILIONCITY_SAILOR1` | Stationary, facing north | `TEXT_VERMILIONCITY_SAILOR1` | [`VermilionCitySailor1Text`](VermilionCity.md#vermilioncitysailor1welcometossannetext) |
| 30, 7 | `VERMILIONCITY_GAMBLER2` | Stationary, any direction | `TEXT_VERMILIONCITY_GAMBLER2` | [`VermilionCityGambler2Text`](VermilionCity.md#vermilioncitygambler2text) |
| 29, 9 | `VERMILIONCITY_MACHOP` | Walks north–south | `TEXT_VERMILIONCITY_MACHOP` | [`VermilionCityMachopText`](VermilionCity.md#vermilioncitymachoptext) |
| 25, 27 | `VERMILIONCITY_SAILOR2` | Walks east–west | `TEXT_VERMILIONCITY_SAILOR2` | [`VermilionCitySailor2Text`](VermilionCity.md#vermilioncitysailor2text) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 14, 11 | `HiddenItems` | `MAX_ETHER` |

## Conditions and sequence

### `scripts/VermilionCity.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `VermilionCityLeftSSAnneCallbackScript` | 24–31 | Check `EVENT_SS_ANNE_LEFT` → inactive at departure: return · Check `EVENT_WALKED_PAST_GUARD_AFTER_SS_ANNE_LEFT` · Set `EVENT_WALKED_PAST_GUARD_AFTER_SS_ANNE_LEFT` · Next → `VermilionCityPlayerExitShipScript` |
| `VermilionCityDefaultScript` | 42–60 | Read `wSpritePlayerStateData1FacingDirection` · See `SSAnneTicketCheckCoords` · Test Position → off zone: back · Text [`VermilionCitySailor1Text`](VermilionCity.md#vermilioncitysailor1welcometossannetext) · Check `EVENT_SS_ANNE_LEFT` → initially set: `.ship_departed` |
| `VermilionCityDefaultScript.ship_departed` | 62–69 | Directorate `PAD_UP` · Impaired procedure · Next → `VermilionCityPlayerMovingUp1Script` |
| `SSAnneTicketCheckCoords` | 72–73 | Boxes (18, 30) |
| `VermilionCityPlayerAllowedToPassScript` | 76–81 | See `SSAnneTicketCheckCoords` · Test Position → on the area: back · Next → `VermilionCityDefaultScript` |
| `VermilionCityPlayerExitShipScript` | 84–94 | Directorate `PAD_UP` · Impaired procedure · Next → `VermilionCityPlayerMovingUp2Script` |
| `VermilionCityPlayerMovingUp2Script` | 97–105 | Next → `VermilionCityDefaultScript` |
| `VermilionCityPlayerMovingUp1Script` | 108–115 | Next → `VermilionCityDefaultScript` |
| [`VermilionCityGambler1Text`](VermilionCity.md#vermilioncitygambler1didyouseetext) | 138–143 | Check `EVENT_SS_ANNE_LEFT` → initially set: `.ship_departed` · Text [`_VermilionCityGambler1DidYouSeeText`](VermilionCity.md#vermilioncitygambler1didyouseetext) |
| `VermilionCityGambler1Text.ship_departed` | 145–146 | Text [`_VermilionCityGambler1SSAnneDepartedText`](VermilionCity.md#vermilioncitygambler1ssannedepartedtext) |
| [`VermilionCitySailor1Text`](VermilionCity.md#vermilioncitysailor1welcometossannetext) | 159–167 | Check `EVENT_SS_ANNE_LEFT` → initially set: `.ship_departed` · Compare `wSpritePlayerStateData1FacingDirection` to `SPRITE_FACING_RIGHT` → equal: `.greet_player` · See `.inFrontOfOrBehindGuardCoords` · Test Position → Off-area: `.greet_player_and_check_ticket` |
| `VermilionCitySailor1Text.greet_player` | 169–171 | Text [`_VermilionCitySailor1WelcomeToSSAnneText`](VermilionCity.md#vermilioncitysailor1welcometossannetext) |
| `VermilionCitySailor1Text.greet_player_and_check_ticket` | 173–182 | Text [`_VermilionCitySailor1DoYouHaveATicketText`](VermilionCity.md#vermilioncitysailor1doyouhaveatickettext) · If not zero → `.player_has_ticket` · Text [`_VermilionCitySailor1YouNeedATicketText`](VermilionCity.md#vermilioncitysailor1youneedatickettext) |
| `VermilionCitySailor1Text.player_has_ticket` | 184–188 | Text [`_VermilionCitySailor1FlashedTicketText`](VermilionCity.md#vermilioncitysailor1flashedtickettext) · Next → `VermilionCityPlayerAllowedToPassScript` |
| `VermilionCitySailor1Text.ship_departed` | 190–191 | Text [`_VermilionCitySailor1ShipSetSailText`](VermilionCity.md#vermilioncitysailor1shipsetsailtext) |
| `VermilionCitySailor1Text.inFrontOfOrBehindGuardCoords` | 196–198 | Cases (19, 29), (19, 31) |
| [`VermilionCityMachopText`](VermilionCity.md#vermilioncitymachoptext) | 225–231 | Text [`_VermilionCityMachopStompingTheLandFlatText`](VermilionCity.md#vermilioncitymachopstompingthelandflattext) |

## English dialogue

### VermilionCityBeautyText

`_VermilionCityBeautyText` · [text/VermilionCity.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L1) · `VermilionCityBeautyText`

~~~text
We're careful
about pollution!

We've heard GRIMER
multiplies in
toxic sludge!
~~~

### VermilionCityGambler1DidYouSeeText

`_VermilionCityGambler1DidYouSeeText` · [text/VermilionCity.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L10) · `VermilionCityGambler1Text.DidYouSeeText`

~~~text
Did you see S.S.
ANNE moored in
the harbor?
~~~

### VermilionCityGambler1SSAnneDepartedText

`_VermilionCityGambler1SSAnneDepartedText` · [text/VermilionCity.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L16) · `VermilionCityGambler1Text.SSAnneDepartedText`

~~~text
So, S.S.ANNE has
departed!

She'll be back in
about a year.
~~~

### VermilionCitySailor1WelcomeToSSAnneText

`_VermilionCitySailor1WelcomeToSSAnneText` · [text/VermilionCity.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L24) · `VermilionCitySailor1Text.WelcomeToSSAnneText`

~~~text
Welcome to S.S.
ANNE!
~~~

### VermilionCitySailor1DoYouHaveATicketText

`_VermilionCitySailor1DoYouHaveATicketText` · [text/VermilionCity.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L29) · `VermilionCitySailor1Text.DoYouHaveATicketText`

~~~text
Welcome to S.S.
ANNE!

Excuse me, do you
have a ticket?
~~~

### VermilionCitySailor1FlashedTicketText

`_VermilionCitySailor1FlashedTicketText` · [text/VermilionCity.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L37) · `VermilionCitySailor1Text.FlashedTicketText`

~~~text
<PLAYER> flashed
the S.S.TICKET!

Great! Welcome to
S.S.ANNE!
~~~

### VermilionCitySailor1YouNeedATicketText

`_VermilionCitySailor1YouNeedATicketText` · [text/VermilionCity.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L45) · `VermilionCitySailor1Text.YouNeedATicketText`

~~~text
<PLAYER> doesn't
have the needed
S.S.TICKET.

Sorry!

You need a ticket
to get aboard.
~~~

### VermilionCitySailor1ShipSetSailText

`_VermilionCitySailor1ShipSetSailText` · [text/VermilionCity.asm:56](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L56) · `VermilionCitySailor1Text.ShipSetSailText`

~~~text
The ship set sail.
~~~

### VermilionCityGambler2Text

`_VermilionCityGambler2Text` · [text/VermilionCity.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L60) · `VermilionCityGambler2Text`

~~~text
I'm putting up a
building on this
plot of land.

My POKéMON is
tamping the land.
~~~

### VermilionCityMachopText

`_VermilionCityMachopText` · [text/VermilionCity.asm:69](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L69) · `VermilionCityMachopText`

~~~text
MACHOP: Guoh!
Gogogoh!
~~~

### VermilionCityMachopStompingTheLandFlatText

`_VermilionCityMachopStompingTheLandFlatText` · [text/VermilionCity.asm:74](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L74) · `VermilionCityMachopText.StompingTheLandFlatText`

~~~text
A MACHOP is
stomping the land
flat.
~~~

### VermilionCitySailor2Text

`_VermilionCitySailor2Text` · [text/VermilionCity.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L82) · `VermilionCitySailor2Text`

~~~text
S.S.ANNE is a
famous luxury
cruise ship.

We visit VERMILION
once a year.
~~~

### VermilionCitySignText

`_VermilionCitySignText` · [text/VermilionCity.asm:91](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L91) · `VermilionCitySignText`

~~~text
VERMILION CITY
The Port of
Exquisite Sunsets
~~~

### VermilionCityNoticeSignText

`_VermilionCityNoticeSignText` · [text/VermilionCity.asm:97](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L97) · `VermilionCityNoticeSignText`

~~~text
NOTICE!

ROUTE 12 may be
blocked off by a
sleeping POKéMON.

Detour through
ROCK TUNNEL to
LAVENDER TOWN.

VERMILION POLICE
~~~

### VermilionCityPokemonFanClubSignText

`_VermilionCityPokemonFanClubSignText` · [text/VermilionCity.asm:111](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L111) · `VermilionCityPokemonFanClubSignText`

~~~text
POKéMON FAN CLUB
All POKéMON fans
welcome!
~~~

### VermilionCityGymSignText

`_VermilionCityGymSignText` · [text/VermilionCity.asm:117](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L117) · `VermilionCityGymSignText`

~~~text
VERMILION CITY
POKéMON GYM
LEADER: LT.SURGE

The Lightning
American!
~~~

### VermilionCityHarborSignText

`_VermilionCityHarborSignText` · [text/VermilionCity.asm:126](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionCity.asm#L126) · `VermilionCityHarborSignText`

~~~text
VERMILION HARBOR
~~~

## Exits and connections

Sources · `data/maps/objects/VermilionCity.asm` and `data/maps/headers/VermilionCity.asm`

North → [Route6](Route6.md) · East → [Route11](Route11.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 11, 3 | [VermilionPokecenter](VermilionPokecenter.md) | 1 |
| 2 | 9, 13 | [PokemonFanClub](PokemonFanClub.md) | 1 |
| 3 | 23, 13 | [VermilionMart](VermilionMart.md) | 1 |
| 4 | 12, 19 | [VermilionGym](VermilionGym.md) | 1 |
| 5 | 23, 19 | [VermilionPidgeyHouse](VermilionPidgeyHouse.md) | 1 |
| 6 | 18, 31 | [VermilionDock](VermilionDock.md) | 1 |
| 7 | 19, 31 | [VermilionDock](VermilionDock.md) | 1 |
| 8 | 15, 13 | [VermilionTradeHouse](VermilionTradeHouse.md) | 1 |
| 9 | 7, 3 | [VermilionOldRodHouse](VermilionOldRodHouse.md) | 1 |
