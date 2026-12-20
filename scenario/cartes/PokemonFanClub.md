# PokemonFanClub

[Carmin sur Mer](../carmin.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 0 | Décor | — | `TEXT_POKEMONFANCLUB_SIGN_1` | [`PokemonFanClubSign1Text`](PokemonFanClub.md#pokemonfanclubsign1text) |
| 6, 0 | Décor | — | `TEXT_POKEMONFANCLUB_SIGN_2` | [`PokemonFanClubSign2Text`](PokemonFanClub.md#pokemonfanclubsign2text) |
| 6, 3 | `POKEMONFANCLUB_PIKACHU_FAN` | Fixe, ouest | `TEXT_POKEMONFANCLUB_PIKACHU_FAN` | [`PokemonFanClubPikachuFanText`](PokemonFanClub.md#pokemonfanclubpikachufannormaltext) |
| 1, 3 | `POKEMONFANCLUB_SEEL_FAN` | Fixe, est | `TEXT_POKEMONFANCLUB_SEEL_FAN` | [`PokemonFanClubSeelFanText`](PokemonFanClub.md#pokemonfanclubseelfannormaltext) |
| 6, 4 | `POKEMONFANCLUB_PIKACHU` | Fixe, ouest | `TEXT_POKEMONFANCLUB_PIKACHU` | [`PokemonFanClubPikachuText`](PokemonFanClub.md#pokemonfanclubpikachutext) |
| 1, 4 | `POKEMONFANCLUB_SEEL` | Fixe, est | `TEXT_POKEMONFANCLUB_SEEL` | [`PokemonFanClubSeelText`](PokemonFanClub.md#pokemonfanclubseeltext) |
| 3, 1 | `POKEMONFANCLUB_CHAIRMAN` | Fixe, sud | `TEXT_POKEMONFANCLUB_CHAIRMAN` | [`PokemonFanClubChairmanText`](PokemonFanClub.md#pokemonfanclubchairmanintrotext) |
| 5, 1 | `POKEMONFANCLUB_RECEPTIONIST` | Fixe, sud | `TEXT_POKEMONFANCLUB_RECEPTIONIST` | [`PokemonFanClubReceptionistText`](PokemonFanClub.md#pokemonfanclubreceptionisttext) |

## Conditions et déroulement

### `scripts/PokemonFanClub.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `PokemonFanClub_CheckBikeInBag` | 6–12 | Tester `EVENT_GOT_BIKE_VOUCHER` → actif au départ : retour · Vérifier le sac `BICYCLE` → présent : retour · Vérifier le sac `BIKE_VOUCHER` |
| [`PokemonFanClubPikachuFanText`](PokemonFanClub.md#pokemonfanclubpikachufannormaltext) | 26–32 | Tester `EVENT_PIKACHU_FAN_BOAST` → actif au départ : `.mineisbetter` · Texte [`_PokemonFanClubPikachuFanNormalText`](PokemonFanClub.md#pokemonfanclubpikachufannormaltext) · Activer `EVENT_SEEL_FAN_BOAST` |
| `PokemonFanClubPikachuFanText.mineisbetter` | 34–36 | Texte [`_PokemonFanClubPikachuFanBetterText`](PokemonFanClub.md#pokemonfanclubpikachufanbettertext) · Effacer `EVENT_PIKACHU_FAN_BOAST` |
| [`PokemonFanClubSeelFanText`](PokemonFanClub.md#pokemonfanclubseelfannormaltext) | 49–55 | Tester `EVENT_SEEL_FAN_BOAST` → actif au départ : `.mineisbetter` · Texte [`_PokemonFanClubSeelFanNormalText`](PokemonFanClub.md#pokemonfanclubseelfannormaltext) · Activer `EVENT_PIKACHU_FAN_BOAST` |
| `PokemonFanClubSeelFanText.mineisbetter` | 57–59 | Texte [`_PokemonFanClubSeelFanBetterText`](PokemonFanClub.md#pokemonfanclubseelfanbettertext) · Effacer `EVENT_SEEL_FAN_BOAST` |
| [`PokemonFanClubPikachuText`](PokemonFanClub.md#pokemonfanclubpikachutext) | 72–78 | Texte [`_PokemonFanClubPikachuText`](PokemonFanClub.md#pokemonfanclubpikachutext) |
| [`PokemonFanClubSeelText`](PokemonFanClub.md#pokemonfanclubseeltext) | 85–91 | Texte [`_PokemonFanClubSeelText`](PokemonFanClub.md#pokemonfanclubseeltext) |
| [`PokemonFanClubChairmanText`](PokemonFanClub.md#pokemonfanclubchairmanintrotext) | 98–118 | Texte [`_PokemonFanClubChairmanIntroText`](PokemonFanClub.md#pokemonfanclubchairmanintrotext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.nothanks` · Texte [`_PokemonFanClubChairmanStoryText`](PokemonFanClub.md#pokemonfanclubchairmanstorytext) · Proposer `BIKE_VOUCHER` × 1 → échec : `.bag_full` |
| [`PokemonFanClubChairmanText`](PokemonFanClub.md#pokemonfanclubchairmanintrotext) | 98–118 | Texte [`_PokemonFanClubReceivedBikeVoucherText`](PokemonFanClub.md#pokemonfanclubreceivedbikevouchertext) + [`_PokemonFanClubExplainBikeVoucherText`](PokemonFanClub.md#pokemonfanclubexplainbikevouchertext) · Activer `EVENT_GOT_BIKE_VOUCHER` |
| `PokemonFanClubChairmanText.bag_full` | 120–122 | Texte [`_PokemonFanClubBagFullText`](PokemonFanClub.md#pokemonfanclubbagfulltext) |
| `PokemonFanClubChairmanText.nothanks` | 124–126 | Texte [`_PokemonFanClubNoStoryText`](PokemonFanClub.md#pokemonfanclubnostorytext) |
| `PokemonFanClubChairmanText.nothingleft` | 128–129 | Texte [`_PokemonFanClubChairFinalText`](PokemonFanClub.md#pokemonfanclubchairfinaltext) |

## Dialogues anglais

### PokemonFanClubPikachuFanNormalText

`_PokemonFanClubPikachuFanNormalText` · [text/PokemonFanClub.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L1) · `PokemonFanClubPikachuFanText.NormalText`

~~~text
Won't you admire
my PIKACHU's
adorable tail?
~~~

### PokemonFanClubPikachuFanBetterText

`_PokemonFanClubPikachuFanBetterText` · [text/PokemonFanClub.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L7) · `PokemonFanClubPikachuFanText.BetterText`

~~~text
Humph! My PIKACHU
is twice as cute
as that one!
~~~

### PokemonFanClubSeelFanNormalText

`_PokemonFanClubSeelFanNormalText` · [text/PokemonFanClub.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L13) · `PokemonFanClubSeelFanText.NormalText`

~~~text
I just love my
SEEL!

It squeals when I
hug it!
~~~

### PokemonFanClubSeelFanBetterText

`_PokemonFanClubSeelFanBetterText` · [text/PokemonFanClub.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L21) · `PokemonFanClubSeelFanText.BetterText`

~~~text
Oh dear!

My SEEL is far
more attractive!
~~~

### PokemonFanClubPikachuText

`_PokemonFanClubPikachuText` · [text/PokemonFanClub.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L28) · `PokemonFanClubPikachuText.Text`

~~~text
PIKACHU: Chu!
Pikachu!
~~~

### PokemonFanClubSeelText

`_PokemonFanClubSeelText` · [text/PokemonFanClub.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L33) · `PokemonFanClubSeelText.Text`

~~~text
SEEL: Kyuoo!
~~~

### PokemonFanClubChairmanIntroText

`_PokemonFanClubChairmanIntroText` · [text/PokemonFanClub.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L37) · `PokemonFanClubChairmanText.IntroText`

~~~text
I chair the
POKéMON Fan Club!

I have collected
over 100 POKéMON!

I'm very fussy
when it comes to
POKéMON!

So...

Did you come
visit to hear
about my POKéMON?
~~~

### PokemonFanClubChairmanStoryText

`_PokemonFanClubChairmanStoryText` · [text/PokemonFanClub.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L55) · `PokemonFanClubChairmanText.StoryText`

~~~text
Good!
Then listen up!

My favorite
RAPIDASH...

It...cute...
lovely...smart...
plus...amazing...
you think so?...
oh yes...it...
stunning...
kindly...
love it!

Hug it...when...
sleeping...warm
and cuddly...
spectacular...
ravishing...
...Oops! Look at
the time! I kept
you too long!

Thanks for hearing
me out! I want
you to have this!
~~~

### PokemonFanClubReceivedBikeVoucherText

`_PokemonFanClubReceivedBikeVoucherText` · [text/PokemonFanClub.asm:85](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L85) · `PokemonFanClubChairmanText.BikeVoucherText`

~~~text
<PLAYER> received
a <wStringBuffer>!
~~~

### PokemonFanClubExplainBikeVoucherText

`_PokemonFanClubExplainBikeVoucherText` · [text/PokemonFanClub.asm:92](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L92) · `PokemonFanClubChairmanText.BikeVoucherText`

~~~text
Exchange that for
a BICYCLE!

Don't worry, my
FEAROW will FLY
me anywhere!

So, I don't need a
BICYCLE!

I hope you like
cycling!
~~~

### PokemonFanClubNoStoryText

`_PokemonFanClubNoStoryText` · [text/PokemonFanClub.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L109) · `PokemonFanClubChairmanText.NoStoryText`

~~~text
Oh. Come back
when you want to
hear my story!
~~~

### PokemonFanClubChairFinalText

`_PokemonFanClubChairFinalText` · [text/PokemonFanClub.asm:115](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L115) · `PokemonFanClubChairmanText.FinalText`

~~~text
Hello, <PLAYER>!

Did you come see
me about my
POKéMON again?

No? Too bad!
~~~

### PokemonFanClubBagFullText

`_PokemonFanClubBagFullText` · [text/PokemonFanClub.asm:125](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L125) · `PokemonFanClubChairmanText.BagFullText`

~~~text
Make room for
this!
~~~

### PokemonFanClubReceptionistText

`_PokemonFanClubReceptionistText` · [text/PokemonFanClub.asm:130](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L130) · `PokemonFanClubReceptionistText`

~~~text
Our Chairman is
very vocal about
POKéMON.
~~~

### PokemonFanClubSign1Text

`_PokemonFanClubSign1Text` · [text/PokemonFanClub.asm:136](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L136) · `PokemonFanClubSign1Text`

~~~text
Let's all listen
politely to other
trainers!
~~~

### PokemonFanClubSign2Text

`_PokemonFanClubSign2Text` · [text/PokemonFanClub.asm:142](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonFanClub.asm#L142) · `PokemonFanClubSign2Text`

~~~text
If someone brags,
brag right back!
~~~

## Accès et passages

Sources · `data/maps/objects/PokemonFanClub.asm` et `data/maps/headers/PokemonFanClub.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 2 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 2 |
