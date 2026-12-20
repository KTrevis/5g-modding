# CeruleanPokecenter

[Azuria](../azuria.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `CERULEANPOKECENTER_NURSE` | Fixe, sud | `TEXT_CERULEANPOKECENTER_NURSE` | `CeruleanPokecenterNurseText` |
| 10, 5 | `CERULEANPOKECENTER_SUPER_NERD` | Marche, toutes directions | `TEXT_CERULEANPOKECENTER_SUPER_NERD` | [`CeruleanPokecenterSuperNerdText`](CeruleanPokecenter.md#ceruleanpokecentersupernerdtext) |
| 4, 3 | `CERULEANPOKECENTER_GENTLEMAN` | Fixe, sud | `TEXT_CERULEANPOKECENTER_GENTLEMAN` | [`CeruleanPokecenterGentlemanText`](CeruleanPokecenter.md#ceruleanpokecentergentlemantext) |
| 11, 2 | `CERULEANPOKECENTER_LINK_RECEPTIONIST` | Fixe, sud | `TEXT_CERULEANPOKECENTER_LINK_RECEPTIONIST` | `CeruleanPokecenterLinkReceptionistText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/CeruleanPokecenter.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CeruleanPokecenterLinkReceptionistText` | 13 | Service partagé `script_cable_club_receptionist` |
| `CeruleanPokecenterNurseText` | 16 | Service partagé `script_pokecenter_nurse` |

## Dialogues anglais

### CeruleanPokecenterSuperNerdText

`_CeruleanPokecenterSuperNerdText` · [text/CeruleanPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanPokecenter.asm#L1) · `CeruleanPokecenterSuperNerdText`

~~~text
That BILL!

I heard that
he'll do whatever
it takes to get
rare POKéMON!
~~~

### CeruleanPokecenterGentlemanText

`_CeruleanPokecenterGentlemanText` · [text/CeruleanPokecenter.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanPokecenter.asm#L10) · `CeruleanPokecenterGentlemanText`

~~~text
Have you heard
about BILL?

Everyone calls
him a POKéMANIAC!

I think people
are just jealous
of BILL, though.

Who wouldn't want
to boast about
their POKéMON?
~~~

## Accès et passages

Sources · `data/maps/objects/CeruleanPokecenter.asm` et `data/maps/headers/CeruleanPokecenter.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 3 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 3 |
