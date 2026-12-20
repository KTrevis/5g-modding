# CinnabarLabMetronomeRoom

[Cramois'Île](../cramois-ile.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 0, 4 | Décor | — | `TEXT_CINNABARLABMETRONOMEROOM_PC_KEYBOARD` | [`CinnabarLabMetronomeRoomPCText`](CinnabarLabMetronomeRoom.md#cinnabarlabmetronomeroompctext) |
| 1, 4 | Décor | — | `TEXT_CINNABARLABMETRONOMEROOM_PC_MONITOR` | [`CinnabarLabMetronomeRoomPCText`](CinnabarLabMetronomeRoom.md#cinnabarlabmetronomeroompctext) |
| 2, 1 | Décor | — | `TEXT_CINNABARLABMETRONOMEROOM_AMBER_PIPE` | [`CinnabarLabMetronomeRoomAmberPipeText`](CinnabarLabMetronomeRoom.md#cinnabarlabmetronomeroomamberpipetext) |
| 7, 2 | `CINNABARLABMETRONOMEROOM_SCIENTIST1` | Fixe, sud | `TEXT_CINNABARLABMETRONOMEROOM_SCIENTIST1` | [`CinnabarLabMetronomeRoomScientist1Text`](CinnabarLabMetronomeRoom.md#cinnabarlabmetronomeroomscientist1text) |
| 2, 3 | `CINNABARLABMETRONOMEROOM_SCIENTIST2` | Marche, axe est–ouest | `TEXT_CINNABARLABMETRONOMEROOM_SCIENTIST2` | [`CinnabarLabMetronomeRoomScientist2Text`](CinnabarLabMetronomeRoom.md#cinnabarlabmetronomeroomscientist2text) |

## Conditions et déroulement

### `scripts/CinnabarLabMetronomeRoom.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`CinnabarLabMetronomeRoomScientist1Text`](CinnabarLabMetronomeRoom.md#cinnabarlabmetronomeroomscientist1text) | 13–24 | Tester `EVENT_GOT_TM35` → actif au départ : `.got_item` · Texte [`_CinnabarLabMetronomeRoomScientist1Text`](CinnabarLabMetronomeRoom.md#cinnabarlabmetronomeroomscientist1text) · Proposer `TM_METRONOME` × 1 → échec : `.bag_full` · Texte [`_CinnabarLabMetronomeRoomScientist1ReceivedTM35Text`](CinnabarLabMetronomeRoom.md#cinnabarlabmetronomeroomscientist1receivedtm35text) · Activer `EVENT_GOT_TM35` |
| `CinnabarLabMetronomeRoomScientist1Text.bag_full` | 26–28 | Texte [`_CinnabarLabMetronomeRoomScientist1TM35NoRoomText`](CinnabarLabMetronomeRoom.md#cinnabarlabmetronomeroomscientist1tm35noroomtext) |
| `CinnabarLabMetronomeRoomScientist1Text.got_item` | 30–31 | Texte [`_CinnabarLabMetronomeRoomScientist1TM35ExplanationText`](CinnabarLabMetronomeRoom.md#cinnabarlabmetronomeroomscientist1tm35explanationtext) |

## Dialogues anglais

### CinnabarLabMetronomeRoomScientist1Text

`_CinnabarLabMetronomeRoomScientist1Text` · [text/CinnabarLabMetronomeRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabMetronomeRoom.asm#L1) · `CinnabarLabMetronomeRoomScientist1Text.Text`

~~~text
Tch-tch-tch!
I made a cool TM!

It can cause all
kinds of fun!
~~~

### CinnabarLabMetronomeRoomScientist1ReceivedTM35Text

`_CinnabarLabMetronomeRoomScientist1ReceivedTM35Text` · [text/CinnabarLabMetronomeRoom.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabMetronomeRoom.asm#L9) · `CinnabarLabMetronomeRoomScientist1Text.ReceivedTM35Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### CinnabarLabMetronomeRoomScientist1TM35ExplanationText

`_CinnabarLabMetronomeRoomScientist1TM35ExplanationText` · [text/CinnabarLabMetronomeRoom.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabMetronomeRoom.asm#L16) · `CinnabarLabMetronomeRoomScientist1Text.TM35ExplanationText`

~~~text
Tch-tch-tch!
That's the sound
of a METRONOME!

It tweaks your
POKéMON's brain
into using moves
it doesn't know!
~~~

### CinnabarLabMetronomeRoomScientist1TM35NoRoomText

`_CinnabarLabMetronomeRoomScientist1TM35NoRoomText` · [text/CinnabarLabMetronomeRoom.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabMetronomeRoom.asm#L27) · `CinnabarLabMetronomeRoomScientist1Text.TM35NoRoomText`

~~~text
Your pack is
crammed full!
~~~

### CinnabarLabMetronomeRoomScientist2Text

`_CinnabarLabMetronomeRoomScientist2Text` · [text/CinnabarLabMetronomeRoom.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabMetronomeRoom.asm#L32) · `CinnabarLabMetronomeRoomScientist2Text`

~~~text
EEVEE can evolve
into 1 of 3 kinds
of POKéMON.
~~~

### CinnabarLabMetronomeRoomPCText

`_CinnabarLabMetronomeRoomPCText` · [text/CinnabarLabMetronomeRoom.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabMetronomeRoom.asm#L38) · `CinnabarLabMetronomeRoomPCText`

~~~text
There's an e-mail
message!

...

The 3 legendary
bird POKéMON are
ARTICUNO, ZAPDOS
and MOLTRES.

Their whereabouts
are unknown.

We plan to explore
the cavern close
to CERULEAN.

From: POKéMON
RESEARCH TEAM

...
~~~

### CinnabarLabMetronomeRoomAmberPipeText

`_CinnabarLabMetronomeRoomAmberPipeText` · [text/CinnabarLabMetronomeRoom.asm:62](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLabMetronomeRoom.asm#L62) · `CinnabarLabMetronomeRoomAmberPipeText`

~~~text
An amber pipe!
~~~

## Accès et passages

Sources · `data/maps/objects/CinnabarLabMetronomeRoom.asm` et `data/maps/headers/CinnabarLabMetronomeRoom.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | [CinnabarLab](CinnabarLab.md) | 4 |
| 2 | 3, 7 | [CinnabarLab](CinnabarLab.md) | 4 |
