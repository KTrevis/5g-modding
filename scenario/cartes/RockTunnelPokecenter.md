# RockTunnelPokecenter

[Route 11, Cave Taupiqueur et traversée de la Grotte](../grotte.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `ROCKTUNNELPOKECENTER_NURSE` | Fixe, sud | `TEXT_ROCKTUNNELPOKECENTER_NURSE` | `RockTunnelPokecenterNurseText` |
| 7, 3 | `ROCKTUNNELPOKECENTER_GENTLEMAN` | Marche, axe est–ouest | `TEXT_ROCKTUNNELPOKECENTER_GENTLEMAN` | [`RockTunnelPokecenterGentlemanText`](RockTunnelPokecenter.md#rocktunnelpokecentergentlemantext) |
| 2, 5 | `ROCKTUNNELPOKECENTER_FISHER` | Fixe, sans direction imposée | `TEXT_ROCKTUNNELPOKECENTER_FISHER` | [`RockTunnelPokecenterFisherText`](RockTunnelPokecenter.md#rocktunnelpokecenterfishertext) |
| 11, 2 | `ROCKTUNNELPOKECENTER_LINK_RECEPTIONIST` | Fixe, sud | `TEXT_ROCKTUNNELPOKECENTER_LINK_RECEPTIONIST` | `RockTunnelPokecenterLinkReceptionistText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/RockTunnelPokecenter.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `RockTunnelPokecenterNurseText` | 13 | Service partagé `script_pokecenter_nurse` |
| `RockTunnelPokecenterLinkReceptionistText` | 24 | Service partagé `script_cable_club_receptionist` |

## Dialogues anglais

### RockTunnelPokecenterGentlemanText

`_RockTunnelPokecenterGentlemanText` · [text/RockTunnelPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelPokecenter.asm#L1) · `RockTunnelPokecenterGentlemanText`

~~~text
The element types
of POKéMON make
them stronger
than some types
and weaker than
others!
~~~

### RockTunnelPokecenterFisherText

`_RockTunnelPokecenterFisherText` · [text/RockTunnelPokecenter.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelPokecenter.asm#L10) · `RockTunnelPokecenterFisherText`

~~~text
I sold a useless
NUGGET for ¥5000!
~~~

## Accès et passages

Sources · `data/maps/objects/RockTunnelPokecenter.asm` et `data/maps/headers/RockTunnelPokecenter.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 1 |
