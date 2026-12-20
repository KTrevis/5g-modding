# MrPsychicsHouse

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 3 | `MRPSYCHICSHOUSE_MR_PSYCHIC` | Fixe, ouest | `TEXT_MRPSYCHICSHOUSE_MR_PSYCHIC` | [`MrPsychicsHouseMrPsychicText`](MrPsychicsHouse.md#mrpsychicshousemrpsychicyouwantedthistext) |

## Conditions et déroulement

### `scripts/MrPsychicsHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`MrPsychicsHouseMrPsychicText`](MrPsychicsHouse.md#mrpsychicshousemrpsychicyouwantedthistext) | 9–20 | Tester `EVENT_GOT_TM29` → actif au départ : `.got_item` · Texte [`_MrPsychicsHouseMrPsychicYouWantedThisText`](MrPsychicsHouse.md#mrpsychicshousemrpsychicyouwantedthistext) · Proposer `TM_PSYCHIC_M` × 1 → échec : `.bag_full` · Texte [`_MrPsychicsHouseMrPsychicReceivedTM29Text`](MrPsychicsHouse.md#mrpsychicshousemrpsychicreceivedtm29text) · Activer `EVENT_GOT_TM29` |
| `MrPsychicsHouseMrPsychicText.bag_full` | 22–24 | Texte [`_MrPsychicsHouseMrPsychicTM29NoRoomText`](MrPsychicsHouse.md#mrpsychicshousemrpsychictm29noroomtext) |
| `MrPsychicsHouseMrPsychicText.got_item` | 26–27 | Texte [`_MrPsychicsHouseMrPsychicTM29ExplanationText`](MrPsychicsHouse.md#mrpsychicshousemrpsychictm29explanationtext) |

## Dialogues anglais

### MrPsychicsHouseMrPsychicYouWantedThisText

`_MrPsychicsHouseMrPsychicYouWantedThisText` · [text/MrPsychicsHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrPsychicsHouse.asm#L1) · `MrPsychicsHouseMrPsychicText.YouWantedThisText`

~~~text
...Wait! Don't
say a word!

You wanted this!
~~~

### MrPsychicsHouseMrPsychicReceivedTM29Text

`_MrPsychicsHouseMrPsychicReceivedTM29Text` · [text/MrPsychicsHouse.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrPsychicsHouse.asm#L8) · `MrPsychicsHouseMrPsychicText.ReceivedTM29Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### MrPsychicsHouseMrPsychicTM29ExplanationText

`_MrPsychicsHouseMrPsychicTM29ExplanationText` · [text/MrPsychicsHouse.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrPsychicsHouse.asm#L15) · `MrPsychicsHouseMrPsychicText.TM29ExplanationText`

~~~text
TM29 is PSYCHIC!

It can lower the
target's SPECIAL
abilities.
~~~

### MrPsychicsHouseMrPsychicTM29NoRoomText

`_MrPsychicsHouseMrPsychicTM29NoRoomText` · [text/MrPsychicsHouse.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrPsychicsHouse.asm#L23) · `MrPsychicsHouseMrPsychicText.TM29NoRoomText`

~~~text
Where do you plan
to put this?
~~~

## Accès et passages

Sources · `data/maps/objects/MrPsychicsHouse.asm` et `data/maps/headers/MrPsychicsHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 8 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 8 |
