# ViridianPokecenter

[Jadielle](../jadielle.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `VIRIDIANPOKECENTER_NURSE` | Fixe, sud | `TEXT_VIRIDIANPOKECENTER_NURSE` | `ViridianPokecenterNurseText` |
| 10, 5 | `VIRIDIANPOKECENTER_GENTLEMAN` | Marche, axe nord–sud | `TEXT_VIRIDIANPOKECENTER_GENTLEMAN` | [`ViridianPokecenterGentlemanText`](ViridianPokecenter.md#viridianpokecentergentlemantext) |
| 4, 3 | `VIRIDIANPOKECENTER_COOLTRAINER_M` | Fixe, sans direction imposée | `TEXT_VIRIDIANPOKECENTER_COOLTRAINER_M` | [`ViridianPokecenterCooltrainerMText`](ViridianPokecenter.md#viridianpokecentercooltrainermtext) |
| 11, 2 | `VIRIDIANPOKECENTER_LINK_RECEPTIONIST` | Fixe, sud | `TEXT_VIRIDIANPOKECENTER_LINK_RECEPTIONIST` | `ViridianPokecenterLinkReceptionistText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/ViridianPokecenter.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `ViridianPokecenterNurseText` | 13 | Service partagé `script_pokecenter_nurse` |
| `ViridianPokecenterLinkReceptionistText` | 24 | Service partagé `script_cable_club_receptionist` |

## Dialogues anglais

### ViridianPokecenterGentlemanText

`_ViridianPokecenterGentlemanText` · [text/ViridianPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianPokecenter.asm#L1) · `ViridianPokecenterGentlemanText`

~~~text
You can use that
PC in the corner.

The receptionist
told me. So kind!
~~~

### ViridianPokecenterCooltrainerMText

`_ViridianPokecenterCooltrainerMText` · [text/ViridianPokecenter.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianPokecenter.asm#L9) · `ViridianPokecenterCooltrainerMText`

~~~text
There's a POKéMON
CENTER in every
town ahead.

They don't charge
any money either!
~~~

## Accès et passages

Sources · `data/maps/objects/ViridianPokecenter.asm` et `data/maps/headers/ViridianPokecenter.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 1 |
