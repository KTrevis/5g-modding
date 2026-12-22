# IndigoPlateauLobby

[Indigo Plateau and Hall of Fame](../league.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 7, 5 | `INDIGOPLATEAULOBBY_NURSE` | Stationary, facing south | `TEXT_INDIGOPLATEAULOBBY_NURSE` | `IndigoPlateauLobbyNurseText` |
| 4, 9 | `INDIGOPLATEAULOBBY_GYM_GUIDE` | Stationary, facing east | `TEXT_INDIGOPLATEAULOBBY_GYM_GUIDE` | [`IndigoPlateauLobbyGymGuideText`](IndigoPlateauLobby.md#indigoplateaulobbygymguidetext) |
| 5, 1 | `INDIGOPLATEAULOBBY_COOLTRAINER_F` | Stationary, facing south | `TEXT_INDIGOPLATEAULOBBY_COOLTRAINER_F` | [`IndigoPlateauLobbyCooltrainerFText`](IndigoPlateauLobby.md#indigoplateaulobbycooltrainerftext) |
| 0, 5 | `INDIGOPLATEAULOBBY_CLERK` | Stationary, facing east | `TEXT_INDIGOPLATEAULOBBY_CLERK` | `IndigoPlateauLobbyClerkText` |
| 13, 6 | `INDIGOPLATEAULOBBY_LINK_RECEPTIONIST` | Stationary, facing south | `TEXT_INDIGOPLATEAULOBBY_LINK_RECEPTIONIST` | `IndigoPlateauLobbyLinkReceptionistText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 15, 7 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

### Countlers

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Selection of seller](choices.md) · `data/items/marts.asm`

- `IndigoPlateauLobbyClerkText` · ULTRA BALL, GREAT BALL, FULL RESTORE, MAX POTION, FULL HEAL, REVIVE, MAX REPEL

## Conditions and sequence

### `scripts/IndigoPlateauLobby.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `IndigoPlateauLobby_Script` | 2–15 | Clear `EVENT_VICTORY_ROAD_1_BOULDER_ON_SWITCH` · Check `BIT_STARTED_ELITE_4` · Clear `BIT_STARTED_ELITE_4` · Clear `INDIGO_PLATEAU_EVENTS_START` to `EVENT_LANCES_ROOM_LOCK_DOOR` |
| `IndigoPlateauLobbyNurseText` | 26 | Shared service `script_pokecenter_nurse` |
| `IndigoPlateauLobbyLinkReceptionistText` | 37 | Shared service `script_cable_club_receptionist` |

## English dialogue

### IndigoPlateauLobbyGymGuideText

`_IndigoPlateauLobbyGymGuideText` · [text/IndigoPlateauLobby.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/IndigoPlateauLobby.asm#L1) · `IndigoPlateauLobbyGymGuideText`

~~~text
Yo! Champ in
making!

At POKéMON LEAGUE,
you have to face
the ELITE FOUR in
succession.

If you lose, you
have to start all
over again! This
is it! Go for it!
~~~

### IndigoPlateauLobbyCooltrainerFText

`_IndigoPlateauLobbyCooltrainerFText` · [text/IndigoPlateauLobby.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/IndigoPlateauLobby.asm#L16) · `IndigoPlateauLobbyCooltrainerFText`

~~~text
From here on, you
face the ELITE
FOUR one by one!

If you win, a
door opens to the
next trainer!
Good luck!
~~~

## Exits and connections

Sources · `data/maps/objects/IndigoPlateauLobby.asm` and `data/maps/headers/IndigoPlateauLobby.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 7, 11 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 8, 11 | Dynamic return (`LAST_MAP`) | 2 |
| 3 | 8, 0 | [LoreleisRoom](LoreleisRoom.md) | 1 |
