# LoreleisRoom

[Plateau Indigo et Panthéon](../ligue.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 2 | `LORELEISROOM_LORELEI` | Fixe, sud | `TEXT_LORELEISROOM_LORELEI` | `LoreleisRoomLoreleiText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `LORELEISROOM_LORELEI` | `OPP_LORELEI` 1 | Dewgong 54, Cloyster 53, Slowbro 54, Jynx 56, Lapras 56 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `LORELEISROOM_LORELEI` | 0 | `EVENT_BEAT_LORELEIS_ROOM_TRAINER_0` | [`LoreleisRoomLoreleiBeforeBattleText`](LoreleisRoom.md#loreleisroomloreleibeforebattletext) | [`LoreleisRoomLoreleiEndBattleText`](LoreleisRoom.md#loreleisroomloreleiendbattletext) | [`LoreleisRoomLoreleiAfterBattleText`](LoreleisRoom.md#loreleisroomloreleiafterbattletext) |

## Conditions et déroulement

### `scripts/LoreleisRoom.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `LoreleiShowOrHideExitBlock` | 13–22 | Activer `BIT_STARTED_ELITE_4` · Tester `EVENT_BEAT_LORELEIS_ROOM_TRAINER_0` → inactif au départ : `.blockExitToNextRoom` · Vers `.setExitBlock` |
| `LoreleiShowOrHideExitBlock.setExitBlock` | 26–28 | Modifier le décor |
| `LoreleiScriptWalkIntoRoom` | 48–62 | Direction `PAD_UP` · Marche imposée · Suite → `LoreleisRoomPlayerIsMovingScript` |
| `LoreleisRoomDefaultScript` | 65–77 | Voir `LoreleiEntranceCoords` · Tester la position → hors zone : `CheckFightingMapTrainers` · Comparer `wCoordIndex` à `$3` → inférieur : `.stopPlayerFromLeaving` · Tester puis activer `EVENT_AUTOWALKED_INTO_LORELEIS_ROOM` → inactif au départ : `LoreleiScriptWalkIntoRoom` |
| `LoreleisRoomDefaultScript.stopPlayerFromLeaving` | 79–90 | Texte [`_LoreleisRoomLoreleiDontRunAwayText`](LoreleisRoom.md#loreleisroomloreleidontrunawaytext) · Direction `PAD_UP` · Marche imposée · Suite → `LoreleisRoomPlayerIsMovingScript` |
| `LoreleiEntranceCoords` | 93–97 | Cases (4, 10), (5, 10), (4, 11), (5, 11) |
| `LoreleisRoomLoreleiEndBattleScript` | 111–117 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `ResetLoreleiScript` · Texte `LoreleisRoomLoreleiText` |
| `LoreleisRoomTrainerHeader0` | 127–128 | `EVENT_BEAT_LORELEIS_ROOM_TRAINER_0` · portée 0 · ouverture, fin, après combat → [`_LoreleisRoomLoreleiBeforeBattleText`](LoreleisRoom.md#loreleisroomloreleibeforebattletext) / [`_LoreleisRoomLoreleiEndBattleText`](LoreleisRoom.md#loreleisroomloreleiendbattletext) / [`_LoreleisRoomLoreleiAfterBattleText`](LoreleisRoom.md#loreleisroomloreleiafterbattletext) |

## Dialogues anglais

### LoreleisRoomLoreleiBeforeBattleText

`_LoreleisRoomLoreleiBeforeBattleText` · [text/LoreleisRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LoreleisRoom.asm#L1) · `LoreleisRoomLoreleiBeforeBattleText`

~~~text
Welcome to
POKéMON LEAGUE!

I am LORELEI of
the ELITE FOUR!

No one can best
me when it comes
to icy POKéMON!

Freezing moves
are powerful!

Your POKéMON will
be at my mercy
when they are
frozen solid!

Hahaha!
Are you ready?
~~~

### LoreleisRoomLoreleiEndBattleText

`_LoreleisRoomLoreleiEndBattleText` · [text/LoreleisRoom.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LoreleisRoom.asm#L24) · `LoreleisRoomLoreleiEndBattleText`

~~~text
How
dare you!
~~~

### LoreleisRoomLoreleiAfterBattleText

`_LoreleisRoomLoreleiAfterBattleText` · [text/LoreleisRoom.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LoreleisRoom.asm#L29) · `LoreleisRoomLoreleiAfterBattleText`

~~~text
You're better
than I thought!
Go on ahead!

You only got a
taste of POKéMON
LEAGUE power!
~~~

### LoreleisRoomLoreleiDontRunAwayText

`_LoreleisRoomLoreleiDontRunAwayText` · [text/LoreleisRoom.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LoreleisRoom.asm#L39) · `LoreleisRoomLoreleiDontRunAwayText`

~~~text
Someone's voice:
Don't run away!
~~~

## Accès et passages

Sources · `data/maps/objects/LoreleisRoom.asm` et `data/maps/headers/LoreleisRoom.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 11 | [IndigoPlateauLobby](IndigoPlateauLobby.md) | 3 |
| 2 | 5, 11 | [IndigoPlateauLobby](IndigoPlateauLobby.md) | 3 |
| 3 | 4, 0 | [BrunosRoom](BrunosRoom.md) | 1 |
| 4 | 5, 0 | [BrunosRoom](BrunosRoom.md) | 2 |
