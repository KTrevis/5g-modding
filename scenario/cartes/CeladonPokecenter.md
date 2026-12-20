# CeladonPokecenter

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `CELADONPOKECENTER_NURSE` | Fixe, sud | `TEXT_CELADONPOKECENTER_NURSE` | `CeladonPokecenterNurseText` |
| 7, 3 | `CELADONPOKECENTER_GENTLEMAN` | Marche, axe est–ouest | `TEXT_CELADONPOKECENTER_GENTLEMAN` | [`CeladonPokecenterGentlemanText`](CeladonPokecenter.md#celadonpokecentergentlemantext) |
| 10, 5 | `CELADONPOKECENTER_BEAUTY` | Marche, toutes directions | `TEXT_CELADONPOKECENTER_BEAUTY` | [`CeladonPokecenterBeautyText`](CeladonPokecenter.md#celadonpokecenterbeautytext) |
| 11, 2 | `CELADONPOKECENTER_LINK_RECEPTIONIST` | Fixe, sud | `TEXT_CELADONPOKECENTER_LINK_RECEPTIONIST` | `CeladonPokecenterLinkReceptionistText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/CeladonPokecenter.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CeladonPokecenterLinkReceptionistText` | 13 | Service partagé `script_cable_club_receptionist` |
| `CeladonPokecenterNurseText` | 16 | Service partagé `script_pokecenter_nurse` |

## Dialogues anglais

### CeladonPokecenterGentlemanText

`_CeladonPokecenterGentlemanText` · [text/CeladonPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonPokecenter.asm#L1) · `CeladonPokecenterGentlemanText`

~~~text
POKé FLUTE awakens
POKéMON with a
sound that only
they can hear!
~~~

### CeladonPokecenterBeautyText

`_CeladonPokecenterBeautyText` · [text/CeladonPokecenter.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonPokecenter.asm#L8) · `CeladonPokecenterBeautyText`

~~~text
I rode uphill on
CYCLING ROAD from
FUCHSIA!
~~~

## Accès et passages

Sources · `data/maps/objects/CeladonPokecenter.asm` et `data/maps/headers/CeladonPokecenter.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 6 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 6 |
