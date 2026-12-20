# BrunosRoom

[Plateau Indigo et Panthéon](../ligue.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 2 | `BRUNOSROOM_BRUNO` | Fixe, sud | `TEXT_BRUNOSROOM_BRUNO` | `BrunosRoomBrunoText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `BRUNOSROOM_BRUNO` | `OPP_BRUNO` 1 | Onix 53, Hitmonchan 55, Hitmonlee 55, Onix 56, Machamp 58 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `BRUNOSROOM_BRUNO` | 0 | `EVENT_BEAT_BRUNOS_ROOM_TRAINER_0` | [`BrunoBeforeBattleText`](BrunosRoom.md#brunobeforebattletext) | [`BrunoEndBattleText`](BrunosRoom.md#brunoendbattletext) | [`BrunoAfterBattleText`](BrunosRoom.md#brunoafterbattletext) |

## Conditions et déroulement

### `scripts/BrunosRoom.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `BrunoShowOrHideExitBlock` | 13–20 | Tester `EVENT_BEAT_BRUNOS_ROOM_TRAINER_0` → inactif au départ : `.blockExitToNextRoom` · Vers `.setExitBlock` |
| `BrunoShowOrHideExitBlock.setExitBlock` | 24–26 | Modifier le décor |
| `BrunoScriptWalkIntoRoom` | 46–60 | Direction `PAD_UP` · Marche imposée · Suite → `BrunosRoomPlayerIsMovingScript` |
| `BrunosRoomDefaultScript` | 63–75 | Voir `BrunoEntranceCoords` · Tester la position → hors zone : `CheckFightingMapTrainers` · Comparer `wCoordIndex` à `$3` → inférieur : `.stopPlayerFromLeaving` · Tester puis activer `EVENT_AUTOWALKED_INTO_BRUNOS_ROOM` → inactif au départ : `BrunoScriptWalkIntoRoom` |
| `BrunosRoomDefaultScript.stopPlayerFromLeaving` | 77–88 | Texte [`_BrunosRoomBrunoDontRunAwayText`](BrunosRoom.md#brunosroombrunodontrunawaytext) · Direction `PAD_UP` · Marche imposée · Suite → `BrunosRoomPlayerIsMovingScript` |
| `BrunoEntranceCoords` | 91–95 | Cases (4, 10), (5, 10), (4, 11), (5, 11) |
| `BrunosRoomBrunoEndBattleScript` | 109–115 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `ResetBrunoScript` · Texte `BrunosRoomBrunoText` |
| `BrunosRoomTrainerHeader0` | 125–126 | `EVENT_BEAT_BRUNOS_ROOM_TRAINER_0` · portée 0 · ouverture, fin, après combat → [`_BrunoBeforeBattleText`](BrunosRoom.md#brunobeforebattletext) / [`_BrunoEndBattleText`](BrunosRoom.md#brunoendbattletext) / [`_BrunoAfterBattleText`](BrunosRoom.md#brunoafterbattletext) |

## Dialogues anglais

### BrunoBeforeBattleText

`_BrunoBeforeBattleText` · [text/BrunosRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BrunosRoom.asm#L1) · `BrunoBeforeBattleText`

~~~text
I am BRUNO of
the ELITE FOUR!

Through rigorous
training, people
and POKéMON can
become stronger!

I've weight
trained with
my POKéMON!

<PLAYER>!

We will grind you
down with our
superior power!

Hoo hah!
~~~

### BrunoEndBattleText

`_BrunoEndBattleText` · [text/BrunosRoom.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BrunosRoom.asm#L23) · `BrunoEndBattleText`

~~~text
Why?
How could I lose?
~~~

### BrunoAfterBattleText

`_BrunoAfterBattleText` · [text/BrunosRoom.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BrunosRoom.asm#L28) · `BrunoAfterBattleText`

~~~text
My job is done!
Go face your next
challenge!
~~~

### BrunosRoomBrunoDontRunAwayText

`_BrunosRoomBrunoDontRunAwayText` · [text/BrunosRoom.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BrunosRoom.asm#L34) · `BrunosRoomBrunoDontRunAwayText`

~~~text
Someone's voice:
Don't run away!
~~~

## Accès et passages

Sources · `data/maps/objects/BrunosRoom.asm` et `data/maps/headers/BrunosRoom.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 11 | [LoreleisRoom](LoreleisRoom.md) | 3 |
| 2 | 5, 11 | [LoreleisRoom](LoreleisRoom.md) | 4 |
| 3 | 4, 0 | [AgathasRoom](AgathasRoom.md) | 1 |
| 4 | 5, 0 | [AgathasRoom](AgathasRoom.md) | 2 |
