# GameCornerPrizeRoom

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 2 | Décor | — | `TEXT_GAMECORNERPRIZEROOM_PRIZE_VENDOR_1` | `GameCornerPRizeRoomPrizeVendorText` |
| 4, 2 | Décor | — | `TEXT_GAMECORNERPRIZEROOM_PRIZE_VENDOR_2` | `GameCornerPRizeRoomPrizeVendorText` |
| 6, 2 | Décor | — | `TEXT_GAMECORNERPRIZEROOM_PRIZE_VENDOR_3` | `GameCornerPRizeRoomPrizeVendorText` |
| 1, 4 | `GAMECORNERPRIZEROOM_BALDING_GUY` | Fixe, sans direction imposée | `TEXT_GAMECORNERPRIZEROOM_BALDING_GUY` | [`GameCornerPrizeRoomBaldingGuyText`](GameCornerPrizeRoom.md#gamecornerprizeroombaldingguytext) |
| 7, 3 | `GAMECORNERPRIZEROOM_GAMBLER` | Marche, axe est–ouest | `TEXT_GAMECORNERPRIZEROOM_GAMBLER` | [`GameCornerPrizeRoomGamblerText`](GameCornerPrizeRoom.md#gamecornerprizeroomgamblertext) |

## Conditions et déroulement

### `scripts/GameCornerPrizeRoom.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `GameCornerPRizeRoomPrizeVendorText` | 22 | Service partagé `script_prize_vendor` |

## Dialogues anglais

### GameCornerPrizeRoomBaldingGuyText

`_GameCornerPrizeRoomBaldingGuyText` · [text/GameCornerPrizeRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCornerPrizeRoom.asm#L1) · `GameCornerPrizeRoomBaldingGuyText`

~~~text
I sure do fancy
that PORYGON!

But, it's hard to
win at slots!
~~~

### GameCornerPrizeRoomGamblerText

`_GameCornerPrizeRoomGamblerText` · [text/GameCornerPrizeRoom.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCornerPrizeRoom.asm#L9) · `GameCornerPrizeRoomGamblerText`

~~~text
I had a major
haul today!
~~~

## Accès et passages

Sources · `data/maps/objects/GameCornerPrizeRoom.asm` et `data/maps/headers/GameCornerPrizeRoom.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 7 | Retour dynamique (`LAST_MAP`) | 10 |
| 2 | 5, 7 | Retour dynamique (`LAST_MAP`) | 10 |
