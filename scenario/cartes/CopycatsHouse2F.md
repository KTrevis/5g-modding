# CopycatsHouse2F

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 5 | Décor | — | `TEXT_COPYCATSHOUSE2F_SNES` | [`CopycatsHouse2FSNESText`](CopycatsHouse2F.md#copycatshouse2fsnestext) |
| 0, 1 | Décor | — | `TEXT_COPYCATSHOUSE2F_PC` | [`CopycatsHouse2FPCText`](CopycatsHouse2F.md#copycatshouse2fpcmysecretstext) |
| 4, 3 | `COPYCATSHOUSE2F_COPYCAT` | Marche, toutes directions | `TEXT_COPYCATSHOUSE2F_COPYCAT` | [`CopycatsHouse2FCopycatText`](CopycatsHouse2F.md#copycatshouse2fcopycatdoyoulikepokemontext) |
| 4, 6 | `COPYCATSHOUSE2F_DODUO` | Marche, axe est–ouest | `TEXT_COPYCATSHOUSE2F_DODUO` | [`CopycatsHouse2FDoduoText`](CopycatsHouse2F.md#copycatshouse2fdoduotext) |
| 5, 1 | `COPYCATSHOUSE2F_MONSTER` | Fixe, sud | `TEXT_COPYCATSHOUSE2F_MONSTER` | [`CopycatsHouse2FRareDollText`](CopycatsHouse2F.md#copycatshouse2fraredolltext) |
| 2, 0 | `COPYCATSHOUSE2F_BIRD` | Fixe, sud | `TEXT_COPYCATSHOUSE2F_BIRD` | [`CopycatsHouse2FRareDollText`](CopycatsHouse2F.md#copycatshouse2fraredolltext) |
| 1, 6 | `COPYCATSHOUSE2F_FAIRY` | Fixe, est | `TEXT_COPYCATSHOUSE2F_FAIRY` | [`CopycatsHouse2FRareDollText`](CopycatsHouse2F.md#copycatshouse2fraredolltext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 1, 1 | `HiddenItems` | `NUGGET` |

## Conditions et déroulement

### `scripts/CopycatsHouse2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`CopycatsHouse2FCopycatText`](CopycatsHouse2F.md#copycatshouse2fcopycatdoyoulikepokemontext) | 15–36 | Tester `EVENT_GOT_TM31` → actif au départ : `.got_item` · Texte [`_CopycatsHouse2FCopycatDoYouLikePokemonText`](CopycatsHouse2F.md#copycatshouse2fcopycatdoyoulikepokemontext) · Vérifier le sac `POKE_DOLL` → absent : `.done` · Texte [`_CopycatsHouse2FCopycatTM31PreReceiveText`](CopycatsHouse2F.md#copycatshouse2fcopycattm31prereceivetext) · Proposer `TM_MIMIC` × 1 → échec : `.bag_full` · Texte [`_CopycatsHouse2FCopycatReceivedTM31Text`](CopycatsHouse2F.md#copycatshouse2fcopycatreceivedtm31text) |
| [`CopycatsHouse2FCopycatText`](CopycatsHouse2F.md#copycatshouse2fcopycatdoyoulikepokemontext) | 15–36 | Retirer un objet · Activer `EVENT_GOT_TM31` |
| `CopycatsHouse2FCopycatText.bag_full` | 38–40 | Texte [`_CopycatsHouse2FCopycatTM31NoRoomText`](CopycatsHouse2F.md#copycatshouse2fcopycattm31noroomtext) |
| `CopycatsHouse2FCopycatText.got_item` | 42–43 | Texte [`_CopycatsHouse2FCopycatTM31Explanation2Text`](CopycatsHouse2F.md#copycatshouse2fcopycattm31explanation2text) |
| [`CopycatsHouse2FPCText`](CopycatsHouse2F.md#copycatshouse2fpcmysecretstext) | 85–90 | Texte [`_CopycatsHouse2FPCCantSeeText`](CopycatsHouse2F.md#copycatshouse2fpccantseetext) · Texte [`_CopycatsHouse2FPCMySecretsText`](CopycatsHouse2F.md#copycatshouse2fpcmysecretstext) |

## Dialogues anglais

### CopycatsHouse2FCopycatDoYouLikePokemonText

`_CopycatsHouse2FCopycatDoYouLikePokemonText` · [text/CopycatsHouse2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse2F.asm#L1) · `CopycatsHouse2FCopycatText.DoYouLikePokemonText`

~~~text
<PLAYER>: Hi! Do
you like POKéMON?

<PLAYER>: Uh no, I
just asked you.

<PLAYER>: Huh?
You're strange!

COPYCAT: Hmm?
Quit mimicking?

But, that's my
favorite hobby!
~~~

### CopycatsHouse2FCopycatTM31PreReceiveText

`_CopycatsHouse2FCopycatTM31PreReceiveText` · [text/CopycatsHouse2F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse2F.asm#L18) · `CopycatsHouse2FCopycatText.TM31PreReceiveText`

~~~text
Oh wow!
A POKé DOLL!

For me?
Thank you!

You can have
this, then!
~~~

### CopycatsHouse2FCopycatReceivedTM31Text

`_CopycatsHouse2FCopycatReceivedTM31Text` · [text/CopycatsHouse2F.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse2F.asm#L29) · `CopycatsHouse2FCopycatText.ReceivedTM31Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### CopycatsHouse2FCopycatTM31Explanation1Text

`_CopycatsHouse2FCopycatTM31Explanation1Text` · [text/CopycatsHouse2F.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse2F.asm#L36) · `CopycatsHouse2FCopycatText.TM31Explanation1Text`

~~~text
TM31 contains my
favorite, MIMIC!

Use it on a good
POKéMON!
~~~

### CopycatsHouse2FCopycatTM31Explanation2Text

`_CopycatsHouse2FCopycatTM31Explanation2Text` · [text/CopycatsHouse2F.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse2F.asm#L46) · `CopycatsHouse2FCopycatText.TM31Explanation2Text`

~~~text
<PLAYER>: Hi!
Thanks for TM31!

<PLAYER>: Pardon?

<PLAYER>: Is it
that fun to mimic
my every move?

COPYCAT: You bet!
It's a scream!
~~~

### CopycatsHouse2FCopycatTM31NoRoomText

`_CopycatsHouse2FCopycatTM31NoRoomText` · [text/CopycatsHouse2F.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse2F.asm#L60) · `CopycatsHouse2FCopycatText.TM31NoRoomText`

~~~text
Don't you want
this?
~~~

### CopycatsHouse2FDoduoText

`_CopycatsHouse2FDoduoText` · [text/CopycatsHouse2F.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse2F.asm#L65) · `CopycatsHouse2FDoduoText`

~~~text
DODUO: Giiih!

MIRROR MIRROR ON
THE WALL, WHO IS
THE FAIREST ONE
OF ALL?
~~~

### CopycatsHouse2FRareDollText

`_CopycatsHouse2FRareDollText` · [text/CopycatsHouse2F.asm:74](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse2F.asm#L74) · `CopycatsHouse2FRareDollText`

~~~text
This is a rare
POKéMON! Huh?
It's only a doll!
~~~

### CopycatsHouse2FSNESText

`_CopycatsHouse2FSNESText` · [text/CopycatsHouse2F.asm:80](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse2F.asm#L80) · `CopycatsHouse2FSNESText`

~~~text
A game with MARIO
wearing a bucket
on his head!
~~~

### CopycatsHouse2FPCMySecretsText

`_CopycatsHouse2FPCMySecretsText` · [text/CopycatsHouse2F.asm:86](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse2F.asm#L86) · `CopycatsHouse2FPCText.MySecretsText`

~~~text
...

My Secrets!

Skill: Mimicry!
Hobby: Collecting
dolls!
Favorite POKéMON:
CLEFAIRY!
~~~

### CopycatsHouse2FPCCantSeeText

`_CopycatsHouse2FPCCantSeeText` · [text/CopycatsHouse2F.asm:98](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse2F.asm#L98) · `CopycatsHouse2FPCText.CantSeeText`

~~~text
Huh? Can't see!
~~~

## Accès et passages

Sources · `data/maps/objects/CopycatsHouse2F.asm` et `data/maps/headers/CopycatsHouse2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 7, 1 | [CopycatsHouse1F](CopycatsHouse1F.md) | 3 |
