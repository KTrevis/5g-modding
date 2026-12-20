# PewterPokecenter

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `PEWTERPOKECENTER_NURSE` | Fixe, sud | `TEXT_PEWTERPOKECENTER_NURSE` | `PewterPokecenterNurseText` |
| 11, 7 | `PEWTERPOKECENTER_GENTLEMAN` | Fixe, ouest | `TEXT_PEWTERPOKECENTER_GENTLEMAN` | [`PewterPokecenterGentlemanText`](PewterPokecenter.md#pewterpokecentergentlemantext) |
| 1, 3 | `PEWTERPOKECENTER_JIGGLYPUFF` | Fixe, sud | `TEXT_PEWTERPOKECENTER_JIGGLYPUFF` | [`PewterPokecenterJigglypuffText`](PewterPokecenter.md#pewterpokecenterjigglypufftext) |
| 11, 2 | `PEWTERPOKECENTER_LINK_RECEPTIONIST` | Fixe, sud | `TEXT_PEWTERPOKECENTER_LINK_RECEPTIONIST` | `PewterPokecenterLinkReceptionistText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/PewterPokecenter.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `PewterPokecenterNurseText` | 13 | Service partagé `script_pokecenter_nurse` |
| [`PewterPokecenterJigglypuffText`](PewterPokecenter.md#pewterpokecenterjigglypufftext) | 20–37 | Texte [`_PewterPokecenterJigglypuffText`](PewterPokecenter.md#pewterpokecenterjigglypufftext) |
| `PewterPokecenterLinkReceptionistText` | 87 | Service partagé `script_cable_club_receptionist` |

## Dialogues anglais

### PewterPokecenterGentlemanText

`_PewterPokecenterGentlemanText` · [text/PewterPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterPokecenter.asm#L1) · `PewterPokecenterGentlemanText`

~~~text
What!?

TEAM ROCKET is
at MT.MOON? Huh?
I'm on the phone!

Scram!
~~~

### PewterPokecenterJigglypuffText

`_PewterPokecenterJigglypuffText` · [text/PewterPokecenter.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterPokecenter.asm#L11) · `PewterPokecenterJigglypuffText.Text`

~~~text
JIGGLYPUFF: Puu
pupuu!
~~~

## Accès et passages

Sources · `data/maps/objects/PewterPokecenter.asm` et `data/maps/headers/PewterPokecenter.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 7 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 7 |
