# SSAnneCaptainsRoom

[Carmin sur Mer](../carmin.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 1 | Décor | — | `TEXT_SSANNECAPTAINSROOM_TRASH` | [`SSAnneCaptainsRoomTrashText`](SSAnneCaptainsRoom.md#ssannecaptainsroomtrashtext) |
| 1, 2 | Décor | — | `TEXT_SSANNECAPTAINSROOM_SEASICK_BOOK` | [`SSAnneCaptainsRoomSeasickBookText`](SSAnneCaptainsRoom.md#ssannecaptainsroomseasickbooktext) |
| 4, 2 | `SSANNECAPTAINSROOM_CAPTAIN` | Fixe, nord | `TEXT_SSANNECAPTAINSROOM_CAPTAIN` | `SSAnneCaptainsRoomCaptainText` |

## Conditions et déroulement

### `scripts/SSAnneCaptainsRoom.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SSAnneCaptainsRoom_Script` | 2–3 | Vers `SSAnneCaptainsRoomEventScript` |
| `SSAnneCaptainsRoomEventScript` | 6–10 | Tester `EVENT_RUBBED_CAPTAINS_BACK` → actif au départ : retour · Activer `BIT_NO_NPC_FACE_PLAYER` |
| `SSAnneCaptainsRoomCaptainText` | 19–32 | Tester `EVENT_GOT_HM01` → actif au départ : `.got_item` · Texte [`_SSAnneCaptainsRoomRubCaptainsBackText`](SSAnneCaptainsRoom.md#ssannecaptainsroomrubcaptainsbacktext) · Texte [`_SSAnneCaptainsRoomCaptainIFeelMuchBetterText`](SSAnneCaptainsRoom.md#ssannecaptainsroomcaptainifeelmuchbettertext) · Proposer `HM_CUT` × 1 → échec : `.bag_full` · Texte [`_SSAnneCaptainsRoomCaptainReceivedHM01Text`](SSAnneCaptainsRoom.md#ssannecaptainsroomcaptainreceivedhm01text) · Activer `EVENT_GOT_HM01` |
| `SSAnneCaptainsRoomCaptainText.bag_full` | 34–38 | Texte [`_SSAnneCaptainsRoomCaptainHM01NoRoomText`](SSAnneCaptainsRoom.md#ssannecaptainsroomcaptainhm01noroomtext) · Activer `BIT_NO_NPC_FACE_PLAYER` |
| `SSAnneCaptainsRoomCaptainText.got_item` | 40–41 | Texte [`_SSAnneCaptainsRoomCaptainNotSickAnymoreText`](SSAnneCaptainsRoom.md#ssannecaptainsroomcaptainnotsickanymoretext) |
| `SSAnneCaptainsRoomRubCaptainsBackText.loop` | 62–69 | Comparer `wChannelSoundIDs` à `MUSIC_PKMN_HEALED` → égal : `.loop` · Activer `EVENT_RUBBED_CAPTAINS_BACK` · Effacer `BIT_NO_NPC_FACE_PLAYER` |

## Dialogues anglais

### SSAnneCaptainsRoomRubCaptainsBackText

`_SSAnneCaptainsRoomRubCaptainsBackText` · [text/SSAnneCaptainsRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L1) · `SSAnneCaptainsRoomRubCaptainsBackText`

~~~text
CAPTAIN: Ooargh...
I feel hideous...
Urrp! Seasick...

<PLAYER> rubbed
the CAPTAIN's
back!

Rub-rub...
Rub-rub...
~~~

### SSAnneCaptainsRoomCaptainIFeelMuchBetterText

`_SSAnneCaptainsRoomCaptainIFeelMuchBetterText` · [text/SSAnneCaptainsRoom.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L14) · `SSAnneCaptainsRoomCaptainIFeelMuchBetterText`

~~~text
CAPTAIN: Whew!
Thank you! I
feel much better!

You want to see
my CUT technique?

I could show you
if I wasn't ill...

I know! You can
have this!

Teach it to your
POKéMON and you
can see it CUT
any time!
~~~

### SSAnneCaptainsRoomCaptainReceivedHM01Text

`_SSAnneCaptainsRoomCaptainReceivedHM01Text` · [text/SSAnneCaptainsRoom.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L34) · `SSAnneCaptainsRoomCaptainReceivedHM01Text`

~~~text
<PLAYER> got
<wStringBuffer>!
~~~

### SSAnneCaptainsRoomCaptainNotSickAnymoreText

`_SSAnneCaptainsRoomCaptainNotSickAnymoreText` · [text/SSAnneCaptainsRoom.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L41) · `SSAnneCaptainsRoomCaptainNotSickAnymoreText`

~~~text
CAPTAIN: Whew!

Now that I'm not
sick any more, I
guess it's time.
~~~

### SSAnneCaptainsRoomCaptainHM01NoRoomText

`_SSAnneCaptainsRoomCaptainHM01NoRoomText` · [text/SSAnneCaptainsRoom.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L49) · `SSAnneCaptainsRoomCaptainHM01NoRoomText`

~~~text
Oh no! You have
no room for this!
~~~

### SSAnneCaptainsRoomTrashText

`_SSAnneCaptainsRoomTrashText` · [text/SSAnneCaptainsRoom.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L54) · `SSAnneCaptainsRoomTrashText`

~~~text
Yuck! Shouldn't
have looked!
~~~

### SSAnneCaptainsRoomSeasickBookText

`_SSAnneCaptainsRoomSeasickBookText` · [text/SSAnneCaptainsRoom.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneCaptainsRoom.asm#L59) · `SSAnneCaptainsRoomSeasickBookText`

~~~text
How to Conquer
Seasickness...
The CAPTAIN's
reading this!
~~~

## Accès et passages

Sources · `data/maps/objects/SSAnneCaptainsRoom.asm` et `data/maps/headers/SSAnneCaptainsRoom.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 0, 7 | [SSAnne2F](SSAnne2F.md) | 9 |
