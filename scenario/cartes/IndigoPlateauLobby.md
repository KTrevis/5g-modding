# IndigoPlateauLobby

[Plateau Indigo et Panthéon](../ligue.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 7, 5 | `INDIGOPLATEAULOBBY_NURSE` | Fixe, sud | `TEXT_INDIGOPLATEAULOBBY_NURSE` | `IndigoPlateauLobbyNurseText` |
| 4, 9 | `INDIGOPLATEAULOBBY_GYM_GUIDE` | Fixe, est | `TEXT_INDIGOPLATEAULOBBY_GYM_GUIDE` | [`IndigoPlateauLobbyGymGuideText`](IndigoPlateauLobby.md#indigoplateaulobbygymguidetext) |
| 5, 1 | `INDIGOPLATEAULOBBY_COOLTRAINER_F` | Fixe, sud | `TEXT_INDIGOPLATEAULOBBY_COOLTRAINER_F` | [`IndigoPlateauLobbyCooltrainerFText`](IndigoPlateauLobby.md#indigoplateaulobbycooltrainerftext) |
| 0, 5 | `INDIGOPLATEAULOBBY_CLERK` | Fixe, est | `TEXT_INDIGOPLATEAULOBBY_CLERK` | `IndigoPlateauLobbyClerkText` |
| 13, 6 | `INDIGOPLATEAULOBBY_LINK_RECEPTIONIST` | Fixe, sud | `TEXT_INDIGOPLATEAULOBBY_LINK_RECEPTIONIST` | `IndigoPlateauLobbyLinkReceptionistText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 15, 7 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

### Comptoirs

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Choix du vendeur](choix.md) · `data/items/marts.asm`

- `IndigoPlateauLobbyClerkText` · ULTRA BALL, GREAT BALL, FULL RESTORE, MAX POTION, FULL HEAL, REVIVE, MAX REPEL

## Conditions et déroulement

### `scripts/IndigoPlateauLobby.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `IndigoPlateauLobby_Script` | 2–15 | Effacer `EVENT_VICTORY_ROAD_1_BOULDER_ON_SWITCH` · Tester `BIT_STARTED_ELITE_4` · Effacer `BIT_STARTED_ELITE_4` · Effacer `INDIGO_PLATEAU_EVENTS_START` à `EVENT_LANCES_ROOM_LOCK_DOOR` |
| `IndigoPlateauLobbyNurseText` | 26 | Service partagé `script_pokecenter_nurse` |
| `IndigoPlateauLobbyLinkReceptionistText` | 37 | Service partagé `script_cable_club_receptionist` |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/IndigoPlateauLobby.asm` et `data/maps/headers/IndigoPlateauLobby.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 7, 11 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 8, 11 | Retour dynamique (`LAST_MAP`) | 2 |
| 3 | 8, 0 | [LoreleisRoom](LoreleisRoom.md) | 1 |
