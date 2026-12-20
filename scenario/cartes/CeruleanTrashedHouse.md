# CeruleanTrashedHouse

[Azuria](../azuria.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 0 | Décor | — | `TEXT_CERULEANTRASHEDHOUSE_WALL_HOLE` | [`CeruleanTrashedHouseWallHoleText`](CeruleanTrashedHouse.md#ceruleantrashedhousewallholetext) |
| 2, 1 | `CERULEANTRASHEDHOUSE_FISHING_GURU` | Fixe, sud | `TEXT_CERULEANTRASHEDHOUSE_FISHING_GURU` | [`CeruleanTrashedHouseFishingGuruText`](CeruleanTrashedHouse.md#ceruleantrashedhousefishinggurutheystoleatmtext) |
| 5, 6 | `CERULEANTRASHEDHOUSE_GIRL` | Marche, axe est–ouest | `TEXT_CERULEANTRASHEDHOUSE_GIRL` | [`CeruleanTrashedHouseGirlText`](CeruleanTrashedHouse.md#ceruleantrashedhousegirltext) |

## Conditions et déroulement

### `scripts/CeruleanTrashedHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`CeruleanTrashedHouseFishingGuruText`](CeruleanTrashedHouse.md#ceruleantrashedhousefishinggurutheystoleatmtext) | 12–19 | Texte [`_CeruleanTrashedHouseFishingGuruWhatsLostIsLostText`](CeruleanTrashedHouse.md#ceruleantrashedhousefishingguruwhatslostislosttext) |
| `CeruleanTrashedHouseFishingGuruText.no_dig_tm` | 21–22 | Texte [`_CeruleanTrashedHouseFishingGuruTheyStoleATMText`](CeruleanTrashedHouse.md#ceruleantrashedhousefishinggurutheystoleatmtext) |

## Dialogues anglais

### CeruleanTrashedHouseFishingGuruTheyStoleATMText

`_CeruleanTrashedHouseFishingGuruTheyStoleATMText` · [text/CeruleanTrashedHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanTrashedHouse.asm#L1) · `CeruleanTrashedHouseFishingGuruText.TheyStoleATMText`

~~~text
Those miserable
ROCKETs!

Look what they
did here!

They stole a TM
for teaching
POKéMON how to
DIG holes!

That cost me a
bundle, it did!
~~~

### CeruleanTrashedHouseFishingGuruWhatsLostIsLostText

`_CeruleanTrashedHouseFishingGuruWhatsLostIsLostText` · [text/CeruleanTrashedHouse.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanTrashedHouse.asm#L17) · `CeruleanTrashedHouseFishingGuruText.WhatsLostIsLostText`

~~~text
I figure what's
lost is lost!

I decided to teach
DIGLETT how to
DIG without a TM!
~~~

### CeruleanTrashedHouseGirlText

`_CeruleanTrashedHouseGirlText` · [text/CeruleanTrashedHouse.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanTrashedHouse.asm#L26) · `CeruleanTrashedHouseGirlText`

~~~text
TEAM ROCKET must
be trying to DIG
their way into no
good!
~~~

### CeruleanTrashedHouseWallHoleText

`_CeruleanTrashedHouseWallHoleText` · [text/CeruleanTrashedHouse.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanTrashedHouse.asm#L33) · `CeruleanTrashedHouseWallHoleText`

~~~text
TEAM ROCKET left
a way out!
~~~

## Accès et passages

Sources · `data/maps/objects/CeruleanTrashedHouse.asm` et `data/maps/headers/CeruleanTrashedHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 3 | 3, 0 | Retour dynamique (`LAST_MAP`) | 8 |
