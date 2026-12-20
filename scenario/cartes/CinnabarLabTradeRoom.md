# CinnabarLabTradeRoom

[Cramois'Île](../cramois-ile.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_WannaTrade1Text`](text_7.md#wannatrade1text)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 2 | `CINNABARLABTRADEROOM_SUPER_NERD` | Fixe, sud | `TEXT_CINNABARLABTRADEROOM_SUPER_NERD` | [`CinnabarLabTradeRoomSuperNerdText`](CinnabarLabTradeRoom.md#cinnabarlabtraderoomsupernerdtext) |
| 1, 4 | `CINNABARLABTRADEROOM_GRAMPS` | Fixe, sans direction imposée | `TEXT_CINNABARLABTRADEROOM_GRAMPS` | `CinnabarLabTradeRoomGrampsText` |
| 5, 5 | `CINNABARLABTRADEROOM_BEAUTY` | Fixe, nord | `TEXT_CINNABARLABTRADEROOM_BEAUTY` | `CinnabarLabTradeRoomBeautyText` |

## Conditions et déroulement

### `scripts/CinnabarLabTradeRoom.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CinnabarLabTradeRoomGrampsText` | 15–18 | Échange `TRADE_FOR_DORIS` |
| `CinnabarLabTradeRoomBeautyText` | 21–23 | Échange `TRADE_FOR_CRINKLES` |
| `CinnabarLabTradeRoomDoTrade` | 25–26 | Proposer un échange |

## Dialogues anglais

### CinnabarLabTradeRoomSuperNerdText

`_CinnabarLabTradeRoomSuperNerdText` · [text/CinnabarLabTradeRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabTradeRoom.asm#L1) · `CinnabarLabTradeRoomSuperNerdText`

~~~text
I found this very
strange fossil in
MT.MOON!

I think it's a
rare, prehistoric
POKéMON!
~~~

## Accès et passages

Sources · `data/maps/objects/CinnabarLabTradeRoom.asm` et `data/maps/headers/CinnabarLabTradeRoom.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | [CinnabarLab](CinnabarLab.md) | 3 |
| 2 | 3, 7 | [CinnabarLab](CinnabarLab.md) | 3 |
