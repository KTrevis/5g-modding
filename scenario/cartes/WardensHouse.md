# WardensHouse

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext) · [`_BoulderText`](text_1.md#bouldertext) · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 3 | Décor | — | `TEXT_WARDENSHOUSE_DISPLAY_LEFT` | [`WardensHouseDisplayText`](WardensHouse.md#wardenshousedisplayphotosandfossilstext) |
| 5, 3 | Décor | — | `TEXT_WARDENSHOUSE_DISPLAY_RIGHT` | [`WardensHouseDisplayText`](WardensHouse.md#wardenshousedisplayphotosandfossilstext) |
| 2, 3 | `WARDENSHOUSE_WARDEN` | Fixe, sans direction imposée | `TEXT_WARDENSHOUSE_WARDEN` | [`WardensHouseWardenText`](WardensHouse.md#wardenshousewardengibberish1text) |
| 8, 3 | `WARDENSHOUSE_RARE_CANDY` · visible au départ (`TOGGLE_WARDENS_HOUSE_ITEM`) · objet `RARE_CANDY` | Fixe, sans direction imposée | `TEXT_WARDENSHOUSE_RARE_CANDY` | `PickUpItemText` |
| 8, 4 | `WARDENSHOUSE_BOULDER` | Fixe, rocher mobile | `TEXT_WARDENSHOUSE_BOULDER` | `BoulderText` |

## Conditions et déroulement

### `scripts/WardensHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`WardensHouseWardenText`](WardensHouse.md#wardenshousewardengibberish1text) | 13–28 | Tester `EVENT_GOT_HM04` → actif au départ : `.got_item` · Vérifier le sac `GOLD_TEETH` → présent : `.have_gold_teeth` · Tester `EVENT_GAVE_GOLD_TEETH` → actif au départ : `.gave_gold_teeth` · Texte [`_WardensHouseWardenGibberish1Text`](WardensHouse.md#wardenshousewardengibberish1text) · Choix oui/non · Lire `wCurrentMenuItem` |
| [`WardensHouseWardenText`](WardensHouse.md#wardenshousewardengibberish1text) | 13–28 | Texte [`_WardensHouseWardenGibberish3Text`](WardensHouse.md#wardenshousewardengibberish3text) · Texte [`_WardensHouseWardenGibberish2Text`](WardensHouse.md#wardenshousewardengibberish2text) |
| `WardensHouseWardenText.have_gold_teeth` | 33–38 | Texte [`_WardensHouseWardenGaveTheGoldTeethText`](WardensHouse.md#wardenshousewardengavethegoldteethtext) · Retirer un objet · Activer `EVENT_GAVE_GOLD_TEETH` |
| `WardensHouseWardenText.gave_gold_teeth` | 40–48 | Texte [`_WardensHouseWardenThanksText`](WardensHouse.md#wardenshousewardenthankstext) · Proposer `HM_STRENGTH` × 1 → échec : `.bag_full` · Texte [`_WardensHouseWardenReceivedHM04Text`](WardensHouse.md#wardenshousewardenreceivedhm04text) · Activer `EVENT_GOT_HM04` |
| `WardensHouseWardenText.got_item` | 50–52 | Texte [`_WardensHouseWardenHM04ExplanationText`](WardensHouse.md#wardenshousewardenhm04explanationtext) |
| `WardensHouseWardenText.bag_full` | 54–55 | Texte [`_WardensHouseWardenHM04NoRoomText`](WardensHouse.md#wardenshousewardenhm04noroomtext) |
| [`WardensHouseDisplayText`](WardensHouse.md#wardenshousedisplayphotosandfossilstext) | 97–102 | Texte [`_WardensHouseDisplayMerchandiseText`](WardensHouse.md#wardenshousedisplaymerchandisetext) · Texte [`_WardensHouseDisplayPhotosAndFossilsText`](WardensHouse.md#wardenshousedisplayphotosandfossilstext) |

## Dialogues anglais

### WardensHouseWardenGibberish1Text

`_WardensHouseWardenGibberish1Text` · [text/WardensHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L1) · `WardensHouseWardenText.Gibberish1Text`

~~~text
WARDEN: Hif fuff
hefifoo!

Ha lof ha feef ee
hafahi ho. Heff
hee fwee!
~~~

### WardensHouseWardenGibberish2Text

`_WardensHouseWardenGibberish2Text` · [text/WardensHouse.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L10) · `WardensHouseWardenText.Gibberish2Text`

~~~text
Ah howhee ho hoo!
Eef ee hafahi ho!
~~~

### WardensHouseWardenGibberish3Text

`_WardensHouseWardenGibberish3Text` · [text/WardensHouse.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L15) · `WardensHouseWardenText.Gibberish3Text`

~~~text
Ha? He ohay heh
ha hoo ee haheh!
~~~

### WardensHouseWardenGaveTheGoldTeethText

`_WardensHouseWardenGaveTheGoldTeethText` · [text/WardensHouse.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L20) · `WardensHouseWardenText.GaveTheGoldTeethText`

~~~text
<PLAYER> gave the
GOLD TEETH to the
WARDEN!
~~~

### WardensHouseWardenTeethPoppedInHisTeethText

`_WardensHouseWardenTeethPoppedInHisTeethText` · [text/WardensHouse.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L26) · `WardensHouseWardenText.PoppedInHisTeethText`

~~~text
The WARDEN popped
in his teeth!
~~~

### WardensHouseWardenThanksText

`_WardensHouseWardenThanksText` · [text/WardensHouse.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L33) · `WardensHouseWardenText.ThanksText`

~~~text
WARDEN: Thanks,
kid! No one could
understand a word
that I said.

I couldn't work
that way.
Let me give you
something for
your trouble.
~~~

### WardensHouseWardenReceivedHM04Text

`_WardensHouseWardenReceivedHM04Text` · [text/WardensHouse.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L46) · `WardensHouseWardenText.ReceivedHM04Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### WardensHouseWardenHM04ExplanationText

`_WardensHouseWardenHM04ExplanationText` · [text/WardensHouse.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L53) · `WardensHouseWardenText.HM04ExplanationText`

~~~text
WARDEN: HM04
teaches STRENGTH!

It lets POKéMON
move boulders
when you're out-
side of battle.

Oh yes, did you
find SECRET HOUSE
in SAFARI ZONE?

If you do, you
win an HM!

I hear it's the
rare SURF HM.
~~~

### WardensHouseWardenHM04NoRoomText

`_WardensHouseWardenHM04NoRoomText` · [text/WardensHouse.asm:73](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L73) · `WardensHouseWardenText.HM04NoRoomText`

~~~text
Your pack is
stuffed full!
~~~

### WardensHouseDisplayPhotosAndFossilsText

`_WardensHouseDisplayPhotosAndFossilsText` · [text/WardensHouse.asm:78](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L78) · `WardensHouseDisplayText.PhotosAndFossilsText`

~~~text
POKéMON photos
and fossils.
~~~

### WardensHouseDisplayMerchandiseText

`_WardensHouseDisplayMerchandiseText` · [text/WardensHouse.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/WardensHouse.asm#L83) · `WardensHouseDisplayText.MerchandiseText`

~~~text
Old POKéMON
merchandise.
~~~

## Accès et passages

Sources · `data/maps/objects/WardensHouse.asm` et `data/maps/headers/WardensHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 7 | Retour dynamique (`LAST_MAP`) | 4 |
| 2 | 5, 7 | Retour dynamique (`LAST_MAP`) | 4 |
