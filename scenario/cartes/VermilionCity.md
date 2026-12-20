# VermilionCity

[Carmin sur Mer](../carmin.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 27, 3 | Décor | — | `TEXT_VERMILIONCITY_SIGN` | [`VermilionCitySignText`](VermilionCity.md#vermilioncitysigntext) |
| 37, 13 | Décor | — | `TEXT_VERMILIONCITY_NOTICE_SIGN` | [`VermilionCityNoticeSignText`](VermilionCity.md#vermilioncitynoticesigntext) |
| 24, 13 | Décor | — | `TEXT_VERMILIONCITY_MART_SIGN` | `MartSignText` |
| 12, 3 | Décor | — | `TEXT_VERMILIONCITY_POKECENTER_SIGN` | `PokeCenterSignText` |
| 7, 13 | Décor | — | `TEXT_VERMILIONCITY_POKEMON_FAN_CLUB_SIGN` | [`VermilionCityPokemonFanClubSignText`](VermilionCity.md#vermilioncitypokemonfanclubsigntext) |
| 7, 19 | Décor | — | `TEXT_VERMILIONCITY_GYM_SIGN` | [`VermilionCityGymSignText`](VermilionCity.md#vermilioncitygymsigntext) |
| 29, 15 | Décor | — | `TEXT_VERMILIONCITY_HARBOR_SIGN` | [`VermilionCityHarborSignText`](VermilionCity.md#vermilioncityharborsigntext) |
| 19, 7 | `VERMILIONCITY_BEAUTY` | Marche, axe est–ouest | `TEXT_VERMILIONCITY_BEAUTY` | [`VermilionCityBeautyText`](VermilionCity.md#vermilioncitybeautytext) |
| 14, 6 | `VERMILIONCITY_GAMBLER1` | Fixe, sans direction imposée | `TEXT_VERMILIONCITY_GAMBLER1` | [`VermilionCityGambler1Text`](VermilionCity.md#vermilioncitygambler1didyouseetext) |
| 19, 30 | `VERMILIONCITY_SAILOR1` | Fixe, nord | `TEXT_VERMILIONCITY_SAILOR1` | [`VermilionCitySailor1Text`](VermilionCity.md#vermilioncitysailor1welcometossannetext) |
| 30, 7 | `VERMILIONCITY_GAMBLER2` | Fixe, sans direction imposée | `TEXT_VERMILIONCITY_GAMBLER2` | [`VermilionCityGambler2Text`](VermilionCity.md#vermilioncitygambler2text) |
| 29, 9 | `VERMILIONCITY_MACHOP` | Marche, axe nord–sud | `TEXT_VERMILIONCITY_MACHOP` | [`VermilionCityMachopText`](VermilionCity.md#vermilioncitymachoptext) |
| 25, 27 | `VERMILIONCITY_SAILOR2` | Marche, axe est–ouest | `TEXT_VERMILIONCITY_SAILOR2` | [`VermilionCitySailor2Text`](VermilionCity.md#vermilioncitysailor2text) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 14, 11 | `HiddenItems` | `MAX_ETHER` |

## Conditions et déroulement

### `scripts/VermilionCity.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `VermilionCityLeftSSAnneCallbackScript` | 24–31 | Tester `EVENT_SS_ANNE_LEFT` → inactif au départ : retour · Tester `EVENT_WALKED_PAST_GUARD_AFTER_SS_ANNE_LEFT` · Activer `EVENT_WALKED_PAST_GUARD_AFTER_SS_ANNE_LEFT` · Suite → `VermilionCityPlayerExitShipScript` |
| `VermilionCityDefaultScript` | 42–60 | Lire `wSpritePlayerStateData1FacingDirection` · Voir `SSAnneTicketCheckCoords` · Tester la position → hors zone : retour · Texte [`VermilionCitySailor1Text`](VermilionCity.md#vermilioncitysailor1welcometossannetext) · Tester `EVENT_SS_ANNE_LEFT` → actif au départ : `.ship_departed` |
| `VermilionCityDefaultScript.ship_departed` | 62–69 | Direction `PAD_UP` · Marche imposée · Suite → `VermilionCityPlayerMovingUp1Script` |
| `SSAnneTicketCheckCoords` | 72–73 | Cases (18, 30) |
| `VermilionCityPlayerAllowedToPassScript` | 76–81 | Voir `SSAnneTicketCheckCoords` · Tester la position → sur la zone : retour · Suite → `VermilionCityDefaultScript` |
| `VermilionCityPlayerExitShipScript` | 84–94 | Direction `PAD_UP` · Marche imposée · Suite → `VermilionCityPlayerMovingUp2Script` |
| `VermilionCityPlayerMovingUp2Script` | 97–105 | Suite → `VermilionCityDefaultScript` |
| `VermilionCityPlayerMovingUp1Script` | 108–115 | Suite → `VermilionCityDefaultScript` |
| [`VermilionCityGambler1Text`](VermilionCity.md#vermilioncitygambler1didyouseetext) | 138–143 | Tester `EVENT_SS_ANNE_LEFT` → actif au départ : `.ship_departed` · Texte [`_VermilionCityGambler1DidYouSeeText`](VermilionCity.md#vermilioncitygambler1didyouseetext) |
| `VermilionCityGambler1Text.ship_departed` | 145–146 | Texte [`_VermilionCityGambler1SSAnneDepartedText`](VermilionCity.md#vermilioncitygambler1ssannedepartedtext) |
| [`VermilionCitySailor1Text`](VermilionCity.md#vermilioncitysailor1welcometossannetext) | 159–167 | Tester `EVENT_SS_ANNE_LEFT` → actif au départ : `.ship_departed` · Comparer `wSpritePlayerStateData1FacingDirection` à `SPRITE_FACING_RIGHT` → égal : `.greet_player` · Voir `.inFrontOfOrBehindGuardCoords` · Tester la position → hors zone : `.greet_player_and_check_ticket` |
| `VermilionCitySailor1Text.greet_player` | 169–171 | Texte [`_VermilionCitySailor1WelcomeToSSAnneText`](VermilionCity.md#vermilioncitysailor1welcometossannetext) |
| `VermilionCitySailor1Text.greet_player_and_check_ticket` | 173–182 | Texte [`_VermilionCitySailor1DoYouHaveATicketText`](VermilionCity.md#vermilioncitysailor1doyouhaveatickettext) · Si non nul → `.player_has_ticket` · Texte [`_VermilionCitySailor1YouNeedATicketText`](VermilionCity.md#vermilioncitysailor1youneedatickettext) |
| `VermilionCitySailor1Text.player_has_ticket` | 184–188 | Texte [`_VermilionCitySailor1FlashedTicketText`](VermilionCity.md#vermilioncitysailor1flashedtickettext) · Suite → `VermilionCityPlayerAllowedToPassScript` |
| `VermilionCitySailor1Text.ship_departed` | 190–191 | Texte [`_VermilionCitySailor1ShipSetSailText`](VermilionCity.md#vermilioncitysailor1shipsetsailtext) |
| `VermilionCitySailor1Text.inFrontOfOrBehindGuardCoords` | 196–198 | Cases (19, 29), (19, 31) |
| [`VermilionCityMachopText`](VermilionCity.md#vermilioncitymachoptext) | 225–231 | Texte [`_VermilionCityMachopStompingTheLandFlatText`](VermilionCity.md#vermilioncitymachopstompingthelandflattext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/VermilionCity.asm` et `data/maps/headers/VermilionCity.asm`

Nord → [Route6](Route6.md) · Est → [Route11](Route11.md)

| N° | X, Y | Destination | Entrée cible |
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
