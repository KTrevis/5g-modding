# VermilionOldRodHouse

[Carmin sur Mer](../carmin.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 4 | `VERMILIONOLDRODHOUSE_FISHING_GURU` | Fixe, est | `TEXT_VERMILIONOLDRODHOUSE_FISHING_GURU` | [`VermilionOldRodHouseFishingGuruText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurudoyouliketofishtext) |

## Conditions et déroulement

### `scripts/VermilionOldRodHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`VermilionOldRodHouseFishingGuruText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurudoyouliketofishtext) | 9–25 | Tester `BIT_GOT_OLD_ROD` → actif : `.got_old_rod` · Texte [`_VermilionOldRodHouseFishingGuruDoYouLikeToFishText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurudoyouliketofishtext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.refused` · Proposer `OLD_ROD` × 1 → échec : `.bag_full` |
| [`VermilionOldRodHouseFishingGuruText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurudoyouliketofishtext) | 9–25 | Activer `BIT_GOT_OLD_ROD` · Texte [`_VermilionOldRodHouseFishingGuruTakeThisText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurutakethistext) + [`_VermilionOldRodHouseFishingGuruFishingIsAWayOfLifeText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurufishingisawayoflifetext) · Vers `.print_text` |
| `VermilionOldRodHouseFishingGuruText.bag_full` | 27–28 | Texte [`_VermilionOldRodHouseFishingGuruNoRoomText`](VermilionOldRodHouse.md#vermilionoldrodhousefishinggurunoroomtext) · Vers `.print_text` |
| `VermilionOldRodHouseFishingGuruText.refused` | 30–31 | Texte [`_VermilionOldRodHouseFishingGuruThatsSoDisappointingText`](VermilionOldRodHouse.md#vermilionoldrodhousefishingguruthatssodisappointingtext) · Vers `.print_text` |
| `VermilionOldRodHouseFishingGuruText.got_old_rod` | 33 | Texte [`_VermilionOldRodHouseFishingGuruHowAreTheFishBitingText`](VermilionOldRodHouse.md#vermilionoldrodhousefishingguruhowarethefishbitingtext) |

## Dialogues anglais

### VermilionOldRodHouseFishingGuruDoYouLikeToFishText

`_VermilionOldRodHouseFishingGuruDoYouLikeToFishText` · [text/VermilionOldRodHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionOldRodHouse.asm#L1) · `VermilionOldRodHouseFishingGuruText.DoYouLikeToFishText`

~~~text
I'm the FISHING
GURU!

I simply Looove
fishing!

Do you like to
fish?
~~~

### VermilionOldRodHouseFishingGuruTakeThisText

`_VermilionOldRodHouseFishingGuruTakeThisText` · [text/VermilionOldRodHouse.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionOldRodHouse.asm#L12) · `VermilionOldRodHouseFishingGuruText.TakeThisText`

~~~text
Grand! I like
your style!

Take this and
fish, young one!

<PLAYER> received
an <wStringBuffer>!
~~~

### VermilionOldRodHouseFishingGuruFishingIsAWayOfLifeText

`_VermilionOldRodHouseFishingGuruFishingIsAWayOfLifeText` · [text/VermilionOldRodHouse.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionOldRodHouse.asm#L25) · `VermilionOldRodHouseFishingGuruText.TakeThisText`

~~~text
Fishing is a way
of life!

From the seas to
rivers, go out
and land the big
one, young one!
~~~

### VermilionOldRodHouseFishingGuruThatsSoDisappointingText

`_VermilionOldRodHouseFishingGuruThatsSoDisappointingText` · [text/VermilionOldRodHouse.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionOldRodHouse.asm#L37) · `VermilionOldRodHouseFishingGuruText.ThatsSoDisappointingText`

~~~text
Oh... That's so
disappointing...
~~~

### VermilionOldRodHouseFishingGuruHowAreTheFishBitingText

`_VermilionOldRodHouseFishingGuruHowAreTheFishBitingText` · [text/VermilionOldRodHouse.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionOldRodHouse.asm#L42) · `VermilionOldRodHouseFishingGuruText.HowAreTheFishBitingText`

~~~text
Hello there,
<PLAYER>!

How are the fish
biting?
~~~

### VermilionOldRodHouseFishingGuruNoRoomText

`_VermilionOldRodHouseFishingGuruNoRoomText` · [text/VermilionOldRodHouse.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionOldRodHouse.asm#L50) · `VermilionOldRodHouseFishingGuruText.NoRoomText`

~~~text
Oh no!

You have no room
for my gift!
~~~

## Accès et passages

Sources · `data/maps/objects/VermilionOldRodHouse.asm` et `data/maps/headers/VermilionOldRodHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 9 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 9 |
