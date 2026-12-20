# PalletTown

[Bourg Palette](../bourg-palette.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 13, 13 | Décor | — | `TEXT_PALLETTOWN_OAKSLAB_SIGN` | [`PalletTownOaksLabSignText`](PalletTown.md#pallettownoakslabsigntext) |
| 7, 9 | Décor | — | `TEXT_PALLETTOWN_SIGN` | [`PalletTownSignText`](PalletTown.md#pallettownsigntext) |
| 3, 5 | Décor | — | `TEXT_PALLETTOWN_PLAYERSHOUSE_SIGN` | [`PalletTownPlayersHouseSignText`](PalletTown.md#pallettownplayershousesigntext) |
| 11, 5 | Décor | — | `TEXT_PALLETTOWN_RIVALSHOUSE_SIGN` | [`PalletTownRivalsHouseSignText`](PalletTown.md#pallettownrivalshousesigntext) |
| 8, 5 | `PALLETTOWN_OAK` · masqué au départ (`TOGGLE_PALLET_TOWN_OAK`) | Fixe, sans direction imposée | `TEXT_PALLETTOWN_OAK` | [`PalletTownOakText`](PalletTown.md#pallettownoakheywaitdontgoouttext) |
| 3, 8 | `PALLETTOWN_GIRL` | Marche, toutes directions | `TEXT_PALLETTOWN_GIRL` | [`PalletTownGirlText`](PalletTown.md#pallettowngirltext) |
| 11, 14 | `PALLETTOWN_FISHER` | Marche, toutes directions | `TEXT_PALLETTOWN_FISHER` | [`PalletTownFisherText`](PalletTown.md#pallettownfishertext) |

## Conditions et déroulement

### `scripts/PalletTown.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `PalletTown_Script` | 2–4 | Tester `EVENT_GOT_POKEBALLS_FROM_OAK` → inactif au départ : `.next` · Activer `EVENT_PALLET_AFTER_GETTING_POKEBALLS` |
| `PalletTownDefaultScript` | 22–44 | Tester `EVENT_FOLLOWED_OAK_INTO_LAB` → actif au départ : retour · Comparer `wYCoord` à `1` → différent : retour · Orientation `PLAYER_DIR_DOWN` · Activer `EVENT_OAK_APPEARED_IN_PALLET` · Suite → `PalletTownOakHeyWaitScript` |
| `PalletTownOakHeyWaitScript` | 47–61 | Texte [`PalletTownOakText`](PalletTown.md#pallettownoakheywaitdontgoouttext) · Montrer `TOGGLE_PALLET_TOWN_OAK` · Suite → `PalletTownOakWalksToPlayerScript` |
| `PalletTownOakWalksToPlayerScript` | 64–91 | Orientation `SPRITE_FACING_UP` · Déplacer le PNJ · Suite → `PalletTownOakNotSafeComeWithMeScript` |
| `PalletTownOakNotSafeComeWithMeScript` | 94–121 | Texte [`PalletTownOakText`](PalletTown.md#pallettownoakheywaitdontgoouttext) · Suite → `PalletTownPlayerFollowsOakScript` |
| `PalletTownPlayerFollowsOakScript` | 124–131 | Suite → `PalletTownDaisyScript` |
| `PalletTownDaisyScript` | 134–144 | Tester `EVENT_DAISY_WALKING` → actif au départ : `.next` · Tester `EVENT_GOT_TOWN_MAP` et `EVENT_ENTERED_BLUES_HOUSE` → sinon : `.next` · Activer `EVENT_DAISY_WALKING` · Masquer `TOGGLE_DAISY_SITTING` · Montrer `TOGGLE_DAISY_WALKING` |
| `PalletTownDaisyScript.next` | 146–148 | Tester `EVENT_GOT_POKEBALLS_FROM_OAK` → inactif au départ : retour · Activer `EVENT_PALLET_AFTER_GETTING_POKEBALLS_2` |
| [`PalletTownOakText`](PalletTown.md#pallettownoakheywaitdontgoouttext) | 163–170 | Si non nul → `.next` · Texte [`_PalletTownOakHeyWaitDontGoOutText`](PalletTown.md#pallettownoakheywaitdontgoouttext) |
| `PalletTownOakText.next` | 172 | Texte [`_PalletTownOakItsUnsafeText`](PalletTown.md#pallettownoakitsunsafetext) |
| `PalletTownOakText.HeyWaitDontGoOutText` | 178–188 | Orientation `PLAYER_DIR_DOWN` |

## Dialogues anglais

### PalletTownOakHeyWaitDontGoOutText

`_PalletTownOakHeyWaitDontGoOutText` · [text/PalletTown.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PalletTown.asm#L1) · `PalletTownOakText.HeyWaitDontGoOutText`

~~~text
OAK: Hey! Wait!
Don't go out!
~~~

### PalletTownOakItsUnsafeText

`_PalletTownOakItsUnsafeText` · [text/PalletTown.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PalletTown.asm#L6) · `PalletTownOakText.ItsUnsafeText`

~~~text
OAK: It's unsafe!
Wild POKéMON live
in tall grass!

You need your own
POKéMON for your
protection.
I know!

Here, come with
me!
~~~

### PalletTownGirlText

`_PalletTownGirlText` · [text/PalletTown.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PalletTown.asm#L20) · `PalletTownGirlText`

~~~text
I'm raising
POKéMON too!

When they get
strong, they can
protect me!
~~~

### PalletTownFisherText

`_PalletTownFisherText` · [text/PalletTown.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PalletTown.asm#L29) · `PalletTownFisherText`

~~~text
Technology is
incredible!

You can now store
and recall items
and POKéMON as
data via PC!
~~~

### PalletTownOaksLabSignText

`_PalletTownOaksLabSignText` · [text/PalletTown.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PalletTown.asm#L39) · `PalletTownOaksLabSignText`

~~~text
OAK POKéMON
RESEARCH LAB
~~~

### PalletTownSignText

`_PalletTownSignText` · [text/PalletTown.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PalletTown.asm#L44) · `PalletTownSignText`

~~~text
PALLET TOWN
Shades of your
journey await!
~~~

### PalletTownPlayersHouseSignText

`_PalletTownPlayersHouseSignText` · [text/PalletTown.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PalletTown.asm#L50) · `PalletTownPlayersHouseSignText`

~~~text
<PLAYER>'s house
~~~

### PalletTownRivalsHouseSignText

`_PalletTownRivalsHouseSignText` · [text/PalletTown.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PalletTown.asm#L54) · `PalletTownRivalsHouseSignText`

~~~text
<RIVAL>'s house
~~~

## Accès et passages

Sources · `data/maps/objects/PalletTown.asm` et `data/maps/headers/PalletTown.asm`

Nord → [Route1](Route1.md) · Sud → [Route21](Route21.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 5, 5 | [RedsHouse1F](RedsHouse1F.md) | 1 |
| 2 | 13, 5 | [BluesHouse](BluesHouse.md) | 1 |
| 3 | 12, 11 | [OaksLab](OaksLab.md) | 2 |
