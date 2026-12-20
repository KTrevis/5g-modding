# FuchsiaPokecenter

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `FUCHSIAPOKECENTER_NURSE` | Fixe, sud | `TEXT_FUCHSIAPOKECENTER_NURSE` | `FuchsiaPokecenterNurseText` |
| 2, 3 | `FUCHSIAPOKECENTER_ROCKER` | Fixe, sans direction imposée | `TEXT_FUCHSIAPOKECENTER_ROCKER` | [`FuchsiaPokecenterRockerText`](FuchsiaPokecenter.md#fuchsiapokecenterrockertext) |
| 6, 5 | `FUCHSIAPOKECENTER_COOLTRAINER_F` | Marche, axe est–ouest | `TEXT_FUCHSIAPOKECENTER_COOLTRAINER_F` | [`FuchsiaPokecenterCooltrainerFText`](FuchsiaPokecenter.md#fuchsiapokecentercooltrainerftext) |
| 11, 2 | `FUCHSIAPOKECENTER_LINK_RECEPTIONIST` | Fixe, sud | `TEXT_FUCHSIAPOKECENTER_LINK_RECEPTIONIST` | `FuchsiaPokecenterLinkReceptionistText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/FuchsiaPokecenter.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `FuchsiaPokecenterNurseText` | 13 | Service partagé `script_pokecenter_nurse` |
| `FuchsiaPokecenterLinkReceptionistText` | 24 | Service partagé `script_cable_club_receptionist` |

## Dialogues anglais

### FuchsiaPokecenterRockerText

`_FuchsiaPokecenterRockerText` · [text/FuchsiaPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaPokecenter.asm#L1) · `FuchsiaPokecenterRockerText`

~~~text
You can't win
with just one
strong POKéMON.

It's tough, but
you have to raise
them evenly.
~~~

### FuchsiaPokecenterCooltrainerFText

`_FuchsiaPokecenterCooltrainerFText` · [text/FuchsiaPokecenter.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaPokecenter.asm#L11) · `FuchsiaPokecenterCooltrainerFText`

~~~text
There's a narrow
trail west of
VIRIDIAN CITY.

It goes to POKéMON
LEAGUE HQ.
The HQ governs
all trainers.
~~~

## Accès et passages

Sources · `data/maps/objects/FuchsiaPokecenter.asm` et `data/maps/headers/FuchsiaPokecenter.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 3 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 3 |
