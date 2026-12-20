# AgathasRoom

[Plateau Indigo et Panthéon](../ligue.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 2 | `AGATHASROOM_AGATHA` | Fixe, sud | `TEXT_AGATHASROOM_AGATHA` | `AgathasRoomAgathaText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `AGATHASROOM_AGATHA` | `OPP_AGATHA` 1 | Gengar 56, Golbat 56, Haunter 55, Arbok 58, Gengar 60 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `AGATHASROOM_AGATHA` | 0 | `EVENT_BEAT_AGATHAS_ROOM_TRAINER_0` | [`AgathaBeforeBattleText`](AgathasRoom.md#agathabeforebattletext) | [`AgathaEndBattleText`](AgathasRoom.md#agathaendbattletext) | [`AgathaAfterBattleText`](AgathasRoom.md#agathaafterbattletext) |

## Conditions et déroulement

### `scripts/AgathasRoom.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `AgathaShowOrHideExitBlock` | 13–20 | Tester `EVENT_BEAT_AGATHAS_ROOM_TRAINER_0` → inactif au départ : `.blockExitToNextRoom` · Vers `.setExitBlock` |
| `AgathaShowOrHideExitBlock.setExitBlock` | 24–26 | Modifier le décor |
| `AgathaScriptWalkIntoRoom` | 46–60 | Direction `PAD_UP` · Marche imposée · Suite → `AgathasRoomPlayerIsMovingScript` |
| `AgathasRoomDefaultScript` | 63–75 | Voir `AgathaEntranceCoords` · Tester la position → hors zone : `CheckFightingMapTrainers` · Comparer `wCoordIndex` à `$3` → inférieur : `.stopPlayerFromLeaving` · Tester puis activer `EVENT_AUTOWALKED_INTO_AGATHAS_ROOM` → inactif au départ : `AgathaScriptWalkIntoRoom` |
| `AgathasRoomDefaultScript.stopPlayerFromLeaving` | 77–88 | Texte [`_AgathasRoomAgathaDontRunAwayText`](AgathasRoom.md#agathasroomagathadontrunawaytext) · Direction `PAD_UP` · Marche imposée · Suite → `AgathasRoomPlayerIsMovingScript` |
| `AgathaEntranceCoords` | 91–95 | Cases (4, 10), (5, 10), (4, 11), (5, 11) |
| `AgathasRoomAgathaEndBattleScript` | 109–118 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `ResetAgathaScript` · Texte `AgathasRoomAgathaText` |
| `AgathasRoomTrainerHeader0` | 128–129 | `EVENT_BEAT_AGATHAS_ROOM_TRAINER_0` · portée 0 · ouverture, fin, après combat → [`_AgathaBeforeBattleText`](AgathasRoom.md#agathabeforebattletext) / [`_AgathaEndBattleText`](AgathasRoom.md#agathaendbattletext) / [`_AgathaAfterBattleText`](AgathasRoom.md#agathaafterbattletext) |

## Dialogues anglais

### AgathaBeforeBattleText

`_AgathaBeforeBattleText` · [text/AgathasRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/AgathasRoom.asm#L1) · `AgathaBeforeBattleText`

~~~text
I am AGATHA of
the ELITE FOUR!

OAK's taken a lot
of interest in
you, child!

That old duff was
once tough and
handsome! That
was decades ago!

Now he just wants
to fiddle with
his POKéDEX! He's
wrong! POKéMON
are for fighting!

<PLAYER>! I'll show
you how a real
trainer fights!
~~~

### AgathaEndBattleText

`_AgathaEndBattleText` · [text/AgathasRoom.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/AgathasRoom.asm#L25) · `AgathaEndBattleText`

~~~text
Oh ho!
You're something
special, child!
~~~

### AgathaAfterBattleText

`_AgathaAfterBattleText` · [text/AgathasRoom.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/AgathasRoom.asm#L31) · `AgathaAfterBattleText`

~~~text
You win! I see
what the old duff
sees in you now!

I have nothing
else to say! Run
along now, child!
~~~

### AgathasRoomAgathaDontRunAwayText

`_AgathasRoomAgathaDontRunAwayText` · [text/AgathasRoom.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/AgathasRoom.asm#L41) · `AgathasRoomAgathaDontRunAwayText`

~~~text
Someone's voice:
Don't run away!
~~~

## Accès et passages

Sources · `data/maps/objects/AgathasRoom.asm` et `data/maps/headers/AgathasRoom.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 11 | [BrunosRoom](BrunosRoom.md) | 3 |
| 2 | 5, 11 | [BrunosRoom](BrunosRoom.md) | 4 |
| 3 | 4, 0 | [LancesRoom](LancesRoom.md) | 1 |
| 4 | 5, 0 | [LancesRoom](LancesRoom.md) | 1 |
