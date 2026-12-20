# Route2TradeHouse

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_WannaTrade1Text`](text_7.md#wannatrade1text)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 4 | `ROUTE2TRADEHOUSE_SCIENTIST` | Fixe, est | `TEXT_ROUTE2TRADEHOUSE_SCIENTIST` | [`Route2TradeHouseScientistText`](Route2TradeHouse.md#route2tradehousescientisttext) |
| 4, 1 | `ROUTE2TRADEHOUSE_GAMEBOY_KID` | Fixe, sud | `TEXT_ROUTE2TRADEHOUSE_GAMEBOY_KID` | `Route2TradeHouseGameboyKidText` |

## Conditions et déroulement

### `scripts/Route2TradeHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route2TradeHouseGameboyKidText` | 14–18 | Échange `TRADE_FOR_MARCEL` · Proposer un échange |

## Dialogues anglais

### Route2TradeHouseScientistText

`_Route2TradeHouseScientistText` · [text/Route2TradeHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route2TradeHouse.asm#L1) · `Route2TradeHouseScientistText`

~~~text
A fainted POKéMON
can't fight. But,
it can still use
moves like CUT!
~~~

## Accès et passages

Sources · `data/maps/objects/Route2TradeHouse.asm` et `data/maps/headers/Route2TradeHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 3 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 3 |
