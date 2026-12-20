# SaffronPokecenter

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `SAFFRONPOKECENTER_NURSE` | Fixe, sud | `TEXT_SAFFRONPOKECENTER_NURSE` | `SaffronPokecenterNurseText` |
| 5, 5 | `SAFFRONPOKECENTER_BEAUTY` | Fixe, sans direction imposée | `TEXT_SAFFRONPOKECENTER_BEAUTY` | [`SaffronPokecenterBeautyText`](SaffronPokecenter.md#saffronpokecenterbeautytext) |
| 8, 3 | `SAFFRONPOKECENTER_GENTLEMAN` | Fixe, sud | `TEXT_SAFFRONPOKECENTER_GENTLEMAN` | [`SaffronPokecenterGentlemanText`](SaffronPokecenter.md#saffronpokecentergentlemantext) |
| 11, 2 | `SAFFRONPOKECENTER_LINK_RECEPTIONIST` | Fixe, sud | `TEXT_SAFFRONPOKECENTER_LINK_RECEPTIONIST` | `SaffronPokecenterLinkReceptionistText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_UP` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/SaffronPokecenter.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SaffronPokecenterNurseText` | 13 | Service partagé `script_pokecenter_nurse` |
| `SaffronPokecenterLinkReceptionistText` | 24 | Service partagé `script_cable_club_receptionist` |

## Dialogues anglais

### SaffronPokecenterBeautyText

`_SaffronPokecenterBeautyText` · [text/SaffronPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronPokecenter.asm#L1) · `SaffronPokecenterBeautyText`

~~~text
POKéMON growth
rates differ from
specie to specie.
~~~

### SaffronPokecenterGentlemanText

`_SaffronPokecenterGentlemanText` · [text/SaffronPokecenter.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronPokecenter.asm#L7) · `SaffronPokecenterGentlemanText`

~~~text
SILPH CO. is very
famous. That's
why it attracted
TEAM ROCKET!
~~~

## Accès et passages

Sources · `data/maps/objects/SaffronPokecenter.asm` et `data/maps/headers/SaffronPokecenter.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 7 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 7 |
