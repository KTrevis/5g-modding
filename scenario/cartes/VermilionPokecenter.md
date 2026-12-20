# VermilionPokecenter

[Carmin sur Mer](../carmin.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `VERMILIONPOKECENTER_NURSE` | Fixe, sud | `TEXT_VERMILIONPOKECENTER_NURSE` | `VermilionPokecenterNurseText` |
| 10, 5 | `VERMILIONPOKECENTER_FISHING_GURU` | Fixe, sans direction imposée | `TEXT_VERMILIONPOKECENTER_FISHING_GURU` | [`VermilionPokecenterFishingGuruText`](VermilionPokecenter.md#vermilionpokecenterfishinggurutext) |
| 5, 4 | `VERMILIONPOKECENTER_SAILOR` | Fixe, sans direction imposée | `TEXT_VERMILIONPOKECENTER_SAILOR` | [`VermilionPokecenterSailorText`](VermilionPokecenter.md#vermilionpokecentersailortext) |
| 11, 2 | `VERMILIONPOKECENTER_LINK_RECEPTIONIST` | Fixe, sud | `TEXT_VERMILIONPOKECENTER_LINK_RECEPTIONIST` | `VermilionPokecenterLinkReceptionistText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/VermilionPokecenter.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `VermilionPokecenterNurseText` | 13 | Service partagé `script_pokecenter_nurse` |
| `VermilionPokecenterLinkReceptionistText` | 24 | Service partagé `script_cable_club_receptionist` |

## Dialogues anglais

### VermilionPokecenterFishingGuruText

`_VermilionPokecenterFishingGuruText` · [text/VermilionPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionPokecenter.asm#L1) · `VermilionPokecenterFishingGuruText`

~~~text
Even if they are
the same level,
POKéMON can have
very different
abilities.

A POKéMON raised
by a trainer is
stronger than one
in the wild.
~~~

### VermilionPokecenterSailorText

`_VermilionPokecenterSailorText` · [text/VermilionPokecenter.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionPokecenter.asm#L14) · `VermilionPokecenterSailorText`

~~~text
My POKéMON was
poisoned! It
fainted while we
were walking!
~~~

## Accès et passages

Sources · `data/maps/objects/VermilionPokecenter.asm` et `data/maps/headers/VermilionPokecenter.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 1 |
