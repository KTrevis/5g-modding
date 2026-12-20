# MtMoonPokecenter

[Routes 3 et 4](../mont-selenite.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext) · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `MTMOONPOKECENTER_NURSE` | Fixe, sud | `TEXT_MTMOONPOKECENTER_NURSE` | `MtMoonPokecenterNurseText` |
| 4, 3 | `MTMOONPOKECENTER_YOUNGSTER` | Fixe, nord | `TEXT_MTMOONPOKECENTER_YOUNGSTER` | [`MtMoonPokecenterYoungsterText`](MtMoonPokecenter.md#mtmoonpokecenteryoungstertext) |
| 7, 3 | `MTMOONPOKECENTER_GENTLEMAN` | Fixe, nord | `TEXT_MTMOONPOKECENTER_GENTLEMAN` | [`MtMoonPokecenterGentlemanText`](MtMoonPokecenter.md#mtmoonpokecentergentlemantext) |
| 10, 6 | `MTMOONPOKECENTER_MAGIKARP_SALESMAN` | Marche, axe est–ouest | `TEXT_MTMOONPOKECENTER_MAGIKARP_SALESMAN` | [`MtMoonPokecenterMagikarpSalesmanText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmanigotadealtext) |
| 7, 2 | `MTMOONPOKECENTER_CLIPBOARD` | Fixe, sans direction imposée | `TEXT_MTMOONPOKECENTER_CLIPBOARD` | [`MtMoonPokecenterClipboardText`](MtMoonPokecenter.md#mtmoonpokecenterclipboardtext) |
| 11, 2 | `MTMOONPOKECENTER_LINK_RECEPTIONIST` | Fixe, sud | `TEXT_MTMOONPOKECENTER_LINK_RECEPTIONIST` | `MtMoonPokecenterLinkReceptionistText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/MtMoonPokecenter.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `MtMoonPokecenterNurseText` | 15 | Service partagé `script_pokecenter_nurse` |
| [`MtMoonPokecenterMagikarpSalesmanText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmanigotadealtext) | 26–45 | Tester `EVENT_BOUGHT_MAGIKARP` → retenue : `.alreadyBoughtMagikarp` · Texte [`_MtMoonPokecenterMagikarpSalesmanIGotADealText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmanigotadealtext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.choseNo` · Vérifier le solde |
| [`MtMoonPokecenterMagikarpSalesmanText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmanigotadealtext) | 26–45 | Texte [`_MtMoonPokecenterMagikarpSalesmanNoMoneyText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmannomoneytext) · Vers `.printText` |
| `MtMoonPokecenterMagikarpSalesmanText.enoughMoney` | 47–63 | Proposer `MAGIKARP` niv. 5 · Activer `EVENT_BOUGHT_MAGIKARP` |
| `MtMoonPokecenterMagikarpSalesmanText.choseNo` | 65–66 | Texte [`_MtMoonPokecenterMagikarpSalesmanNoText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmannotext) · Vers `.printText` |
| `MtMoonPokecenterMagikarpSalesmanText.alreadyBoughtMagikarp` | 68 | Texte [`_MtMoonPokecenterMagikarpSalesmanNoRefundsText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmannorefundstext) |
| `MtMoonPokecenterLinkReceptionistText` | 95 | Service partagé `script_cable_club_receptionist` |

## Dialogues anglais

### MtMoonPokecenterYoungsterText

`_MtMoonPokecenterYoungsterText` · [text/MtMoonPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L1) · `MtMoonPokecenterYoungsterText`

~~~text
I've 6 POKé BALLs
set in my belt.

At most, you can
carry 6 POKéMON.
~~~

### MtMoonPokecenterGentlemanText

`_MtMoonPokecenterGentlemanText` · [text/MtMoonPokecenter.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L9) · `MtMoonPokecenterGentlemanText`

~~~text
TEAM ROCKET
attacks CERULEAN
citizens...

TEAM ROCKET is
always in the
news!
~~~

### MtMoonPokecenterMagikarpSalesmanIGotADealText

`_MtMoonPokecenterMagikarpSalesmanIGotADealText` · [text/MtMoonPokecenter.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L19) · `MtMoonPokecenterMagikarpSalesmanText.IGotADealText`

~~~text
MAN: Hello, there!
Have I got a deal
just for you!

I'll let you have
a swell MAGIKARP
for just ¥500!
What do you say?
~~~

### MtMoonPokecenterMagikarpSalesmanNoText

`_MtMoonPokecenterMagikarpSalesmanNoText` · [text/MtMoonPokecenter.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L30) · `MtMoonPokecenterMagikarpSalesmanText.NoText`

~~~text
No? I'm only
doing this as a
favor to you!
~~~

### MtMoonPokecenterMagikarpSalesmanNoMoneyText

`_MtMoonPokecenterMagikarpSalesmanNoMoneyText` · [text/MtMoonPokecenter.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L36) · `MtMoonPokecenterMagikarpSalesmanText.NoMoneyText`

~~~text
You'll need more
money than that!
~~~

### MtMoonPokecenterMagikarpSalesmanNoRefundsText

`_MtMoonPokecenterMagikarpSalesmanNoRefundsText` · [text/MtMoonPokecenter.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L41) · `MtMoonPokecenterMagikarpSalesmanText.NoRefundsText`

~~~text
MAN: Well, I don't
give refunds!
~~~

### MtMoonPokecenterClipboardText

`_MtMoonPokecenterClipboardText` · [text/MtMoonPokecenter.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L46) · `MtMoonPokecenterClipboardText`

*Entrée vide dans la version 1G.*

## Accès et passages

Sources · `data/maps/objects/MtMoonPokecenter.asm` et `data/maps/headers/MtMoonPokecenter.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 1 |
