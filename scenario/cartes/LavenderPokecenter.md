# LavenderPokecenter

[Lavanville](../lavanville.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `LAVENDERPOKECENTER_NURSE` | Fixe, sud | `TEXT_LAVENDERPOKECENTER_NURSE` | `LavenderPokecenterNurseText` |
| 5, 3 | `LAVENDERPOKECENTER_GENTLEMAN` | Fixe, sans direction imposée | `TEXT_LAVENDERPOKECENTER_GENTLEMAN` | [`LavenderPokecenterGentlemanText`](LavenderPokecenter.md#lavenderpokecentergentlemantext) |
| 2, 6 | `LAVENDERPOKECENTER_LITTLE_GIRL` | Marche, axe nord–sud | `TEXT_LAVENDERPOKECENTER_LITTLE_GIRL` | [`LavenderPokecenterLittleGirlText`](LavenderPokecenter.md#lavenderpokecenterlittlegirltext) |
| 11, 2 | `LAVENDERPOKECENTER_LINK_RECEPTIONIST` | Fixe, sud | `TEXT_LAVENDERPOKECENTER_LINK_RECEPTIONIST` | `LavenderPokecenterLinkReceptionistText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/LavenderPokecenter.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `LavenderPokecenterLinkReceptionistText` | 13 | Service partagé `script_cable_club_receptionist` |
| `LavenderPokecenterNurseText` | 16 | Service partagé `script_pokecenter_nurse` |

## Dialogues anglais

### LavenderPokecenterGentlemanText

`_LavenderPokecenterGentlemanText` · [text/LavenderPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderPokecenter.asm#L1) · `LavenderPokecenterGentlemanText`

~~~text
TEAM ROCKET will
do anything for
the sake of gold!
~~~

### LavenderPokecenterLittleGirlText

`_LavenderPokecenterLittleGirlText` · [text/LavenderPokecenter.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderPokecenter.asm#L7) · `LavenderPokecenterLittleGirlText`

~~~text
I saw CUBONE's
mother die trying
to escape from
TEAM ROCKET!
~~~

## Accès et passages

Sources · `data/maps/objects/LavenderPokecenter.asm` et `data/maps/headers/LavenderPokecenter.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 1 |
