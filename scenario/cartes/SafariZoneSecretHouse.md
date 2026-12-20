# SafariZoneSecretHouse

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 3 | `SAFARIZONESECRETHOUSE_FISHING_GURU` | Fixe, sud | `TEXT_SAFARIZONESECRETHOUSE_FISHING_GURU` | [`SafariZoneSecretHouseFishingGuruText`](SafariZoneSecretHouse.md#safarizonesecrethousefishingguruyouhavewontext) |

## Conditions et déroulement

### `scripts/SafariZoneSecretHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`SafariZoneSecretHouseFishingGuruText`](SafariZoneSecretHouse.md#safarizonesecrethousefishingguruyouhavewontext) | 9–20 | Tester `EVENT_GOT_HM03` → actif au départ : `.got_item` · Texte [`_SafariZoneSecretHouseFishingGuruYouHaveWonText`](SafariZoneSecretHouse.md#safarizonesecrethousefishingguruyouhavewontext) · Proposer `HM_SURF` × 1 → échec : `.bag_full` · Texte [`_SafariZoneSecretHouseFishingGuruReceivedHM03Text`](SafariZoneSecretHouse.md#safarizonesecrethousefishinggurureceivedhm03text) · Activer `EVENT_GOT_HM03` |
| `SafariZoneSecretHouseFishingGuruText.bag_full` | 22–24 | Texte [`_SafariZoneSecretHouseFishingGuruHM03NoRoomText`](SafariZoneSecretHouse.md#safarizonesecrethousefishingguruhm03noroomtext) |
| `SafariZoneSecretHouseFishingGuruText.got_item` | 26–27 | Texte [`_SafariZoneSecretHouseFishingGuruHM03ExplanationText`](SafariZoneSecretHouse.md#safarizonesecrethousefishingguruhm03explanationtext) |

## Dialogues anglais

### SafariZoneSecretHouseFishingGuruYouHaveWonText

`_SafariZoneSecretHouseFishingGuruYouHaveWonText` · [text/SafariZoneSecretHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneSecretHouse.asm#L1) · `SafariZoneSecretHouseFishingGuruText.YouHaveWonText`

~~~text
Ah! Finally!

You're the first
person to reach
the SECRET HOUSE!

I was getting
worried that no
one would win our
campaign prize.

Congratulations!
You have won!
~~~

### SafariZoneSecretHouseFishingGuruReceivedHM03Text

`_SafariZoneSecretHouseFishingGuruReceivedHM03Text` · [text/SafariZoneSecretHouse.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneSecretHouse.asm#L17) · `SafariZoneSecretHouseFishingGuruText.ReceivedHM03Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### SafariZoneSecretHouseFishingGuruHM03ExplanationText

`_SafariZoneSecretHouseFishingGuruHM03ExplanationText` · [text/SafariZoneSecretHouse.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneSecretHouse.asm#L24) · `SafariZoneSecretHouseFishingGuruText.HM03ExplanationText`

~~~text
HM03 is SURF!

POKéMON will be
able to ferry you
across water!

And, this HM isn't
disposable! You
can use it over
and over!

You're super lucky
for winning this
fabulous prize!
~~~

### SafariZoneSecretHouseFishingGuruHM03NoRoomText

`_SafariZoneSecretHouseFishingGuruHM03NoRoomText` · [text/SafariZoneSecretHouse.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneSecretHouse.asm#L41) · `SafariZoneSecretHouseFishingGuruText.HM03NoRoomText`

~~~text
You don't have
room for this
fabulous prize!
~~~

## Accès et passages

Sources · `data/maps/objects/SafariZoneSecretHouse.asm` et `data/maps/headers/SafariZoneSecretHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | [SafariZoneWest](SafariZoneWest.md) | 7 |
| 2 | 3, 7 | [SafariZoneWest](SafariZoneWest.md) | 7 |
