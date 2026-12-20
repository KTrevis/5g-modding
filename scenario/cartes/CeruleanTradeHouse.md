# CeruleanTradeHouse

[Azuria](../azuria.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_WannaTrade1Text`](text_7.md#wannatrade1text)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 4 | `CERULEANTRADEHOUSE_GRANNY` | Fixe, ouest | `TEXT_CERULEANTRADEHOUSE_GRANNY` | [`CeruleanTradeHouseGrannyText`](CeruleanTradeHouse.md#ceruleantradehousegrannytext) |
| 1, 2 | `CERULEANTRADEHOUSE_GAMBLER` | Fixe, sans direction imposée | `TEXT_CERULEANTRADEHOUSE_GAMBLER` | `CeruleanTradeHouseGamblerText` |

## Conditions et déroulement

### `scripts/CeruleanTradeHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CeruleanTradeHouseGamblerText` | 14–18 | Échange `TRADE_FOR_LOLA` · Proposer un échange |

## Dialogues anglais

### CeruleanTradeHouseGrannyText

`_CeruleanTradeHouseGrannyText` · [text/CeruleanTradeHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanTradeHouse.asm#L1) · `CeruleanTradeHouseGrannyText`

~~~text
My husband likes
trading POKéMON.

If you are a
collector, would
you please trade
with him?
~~~

## Accès et passages

Sources · `data/maps/objects/CeruleanTradeHouse.asm` et `data/maps/headers/CeruleanTradeHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 2 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 2 |
