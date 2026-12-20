# CinnabarPokecenter

[Cramois'Île](../cramois-ile.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `CINNABARPOKECENTER_NURSE` | Fixe, sud | `TEXT_CINNABARPOKECENTER_NURSE` | `CinnabarPokecenterNurseText` |
| 9, 4 | `CINNABARPOKECENTER_COOLTRAINER_F` | Marche, toutes directions | `TEXT_CINNABARPOKECENTER_COOLTRAINER_F` | [`CinnabarPokecenterCooltrainerFText`](CinnabarPokecenter.md#cinnabarpokecentercooltrainerftext) |
| 2, 6 | `CINNABARPOKECENTER_GENTLEMAN` | Fixe, sans direction imposée | `TEXT_CINNABARPOKECENTER_GENTLEMAN` | [`CinnabarPokecenterGentlemanText`](CinnabarPokecenter.md#cinnabarpokecentergentlemantext) |
| 11, 2 | `CINNABARPOKECENTER_LINK_RECEPTIONIST` | Fixe, sud | `TEXT_CINNABARPOKECENTER_LINK_RECEPTIONIST` | `CinnabarPokecenterLinkReceptionistText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_UP` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/CinnabarPokecenter.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CinnabarPokecenterNurseText` | 13 | Service partagé `script_pokecenter_nurse` |
| `CinnabarPokecenterLinkReceptionistText` | 24 | Service partagé `script_cable_club_receptionist` |

## Dialogues anglais

### CinnabarPokecenterCooltrainerFText

`_CinnabarPokecenterCooltrainerFText` · [text/CinnabarPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarPokecenter.asm#L1) · `CinnabarPokecenterCooltrainerFText`

~~~text
You can cancel
evolution.

When a POKéMON is
evolving, you can
stop it and leave
it the way it is.
~~~

### CinnabarPokecenterGentlemanText

`_CinnabarPokecenterGentlemanText` · [text/CinnabarPokecenter.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarPokecenter.asm#L11) · `CinnabarPokecenterGentlemanText`

~~~text
Do you have any
friends?

POKéMON you get
in trades grow
very quickly.

I think it's
worth a try!
~~~

## Accès et passages

Sources · `data/maps/objects/CinnabarPokecenter.asm` et `data/maps/headers/CinnabarPokecenter.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 4 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 4 |
