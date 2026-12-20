# ViridianMart

[Jadielle](../jadielle.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 0, 5 | `VIRIDIANMART_CLERK` | Fixe, est | `TEXT_VIRIDIANMART_CLERK` | [`ViridianMartClerkSayHiToOakText`](ViridianMart.md#viridianmartclerksayhitooaktext) puis `ViridianMartClerkText` après livraison |
| 5, 5 | `VIRIDIANMART_YOUNGSTER` | Marche, axe nord–sud | `TEXT_VIRIDIANMART_YOUNGSTER` | [`ViridianMartYoungsterText`](ViridianMart.md#viridianmartyoungstertext) |
| 3, 3 | `VIRIDIANMART_COOLTRAINER_M` | Fixe, sans direction imposée | `TEXT_VIRIDIANMART_COOLTRAINER_M` | [`ViridianMartCooltrainerMText`](ViridianMart.md#viridianmartcooltrainermtext) |

### Comptoirs

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Choix du vendeur](choix.md) · `data/items/marts.asm`

- `ViridianMartClerkText` · POKE BALL, ANTIDOTE, PARLYZ HEAL, BURN HEAL

## Conditions et déroulement

### `scripts/ViridianMart.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `ViridianMart_Script` | 2–6 | Vers `ViridianMartCheckParcelDeliveredScript` |
| `ViridianMartCheckParcelDeliveredScript` | 9–12 | Tester `EVENT_OAK_GOT_PARCEL` → actif au départ : `.delivered_parcel` · Voir `ViridianMart_TextPointers` |
| `ViridianMartCheckParcelDeliveredScript.delivered_parcel` | 14 | Voir `ViridianMart_TextPointers2` |
| `ViridianMartDefaultScript` | 29–41 | Texte [`_ViridianMartClerkYouCameFromPalletTownText`](ViridianMart.md#viridianmartclerkyoucamefrompallettowntext) · Voir `.PlayerMovement` · Marche imposée · Suite → `ViridianMartOaksParcelScript` |
| `ViridianMartDefaultScript.PlayerMovement` | 44–46 | Joueur ↑×2 ← |
| `ViridianMartOaksParcelScript` | 49–60 | Texte [`_ViridianMartClerkParcelQuestText`](ViridianMart.md#viridianmartclerkparcelquesttext) · Proposer `OAKS_PARCEL` × 1 · Activer `EVENT_GOT_OAKS_PARCEL` · Suite → `ViridianMartNoopScript` |

## Dialogues anglais

### ViridianMartClerkSayHiToOakText

`_ViridianMartClerkSayHiToOakText` · [text/ViridianMart.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianMart.asm#L1) · `ViridianMartClerkSayHiToOakText`

~~~text
Okay! Say hi to
PROF.OAK for me!
~~~

### ViridianMartClerkYouCameFromPalletTownText

`_ViridianMartClerkYouCameFromPalletTownText` · [text/ViridianMart.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianMart.asm#L6) · `ViridianMartClerkYouCameFromPalletTownText`

~~~text
Hey! You came from
PALLET TOWN?
~~~

### ViridianMartClerkParcelQuestText

`_ViridianMartClerkParcelQuestText` · [text/ViridianMart.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianMart.asm#L11) · `ViridianMartClerkParcelQuestText`

~~~text
You know PROF.
OAK, right?

His order came in.
Will you take it
to him?

<PLAYER> got
OAK's PARCEL!
~~~

### ViridianMartYoungsterText

`_ViridianMartYoungsterText` · [text/ViridianMart.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianMart.asm#L23) · `ViridianMartYoungsterText`

~~~text
This shop sells
many ANTIDOTEs.
~~~

### ViridianMartCooltrainerMText

`_ViridianMartCooltrainerMText` · [text/ViridianMart.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianMart.asm#L28) · `ViridianMartCooltrainerMText`

~~~text
No! POTIONs are
all sold out.
~~~

## Accès et passages

Sources · `data/maps/objects/ViridianMart.asm` et `data/maps/headers/ViridianMart.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 2 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 2 |
