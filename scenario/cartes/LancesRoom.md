# LancesRoom

[Plateau Indigo et Panthéon](../ligue.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 6, 1 | `LANCESROOM_LANCE` | Fixe, sud | `TEXT_LANCESROOM_LANCE` | `LancesRoomLanceText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `LANCESROOM_LANCE` | `OPP_LANCE` 1 | Gyarados 58, Dragonair 56, Dragonair 56, Aerodactyl 60, Dragonite 62 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `LANCESROOM_LANCE` | 0 | `EVENT_BEAT_LANCES_ROOM_TRAINER_0` | [`LancesRoomLanceBeforeBattleText`](LancesRoom.md#lancesroomlancebeforebattletext) | [`LancesRoomLanceEndBattleText`](LancesRoom.md#lancesroomlanceendbattletext) | [`LancesRoomLanceAfterBattleText`](LancesRoom.md#lancesroomlanceafterbattletext) |

## Conditions et déroulement

### `scripts/LancesRoom.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `LanceShowOrHideEntranceBlocks` | 12–21 | Tester `EVENT_LANCES_ROOM_LOCK_DOOR` → actif au départ : `.closeEntrance` · Vers `.setEntranceBlocks` |
| `LanceShowOrHideEntranceBlocks.SetEntranceBlock` | 36 | Modifier le décor |
| `LancesRoomDefaultScript` | 55–67 | Tester `EVENT_BEAT_LANCE` → actif au départ : retour · Voir `LanceTriggerMovementCoords` · Tester la position → hors zone : `CheckFightingMapTrainers` · Comparer `wCoordIndex` à `$3` → supérieur ou égal : `.notStandingNextToLance` · Texte `LancesRoomLanceText` |
| `LancesRoomDefaultScript.notStandingNextToLance` | 69–77 | Comparer à `$5` → égal : `WalkToLance` · Tester puis activer `EVENT_LANCES_ROOM_LOCK_DOOR` → actif au départ : retour |
| `LanceTriggerMovementCoords` | 80–85 | Cases (5, 1), (6, 2), (5, 11), (6, 11), (24, 16) |
| `LancesRoomLanceEndBattleScript` | 88–94 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `ResetLanceScript` · Texte `LancesRoomLanceText` |
| `WalkToLance` | 98–109 | Voir `WalkToLance_RLEList` · Marche imposée · Suite → `LancesRoomPlayerIsMovingScript` |
| `WalkToLance_RLEList` | 112–116 | Joueur ←×6 ↓×7 ←×12 ↑×12 |
| `LancesRoomTrainerHeader0` | 136–137 | `EVENT_BEAT_LANCES_ROOM_TRAINER_0` · portée 0 · ouverture, fin, après combat → [`_LancesRoomLanceBeforeBattleText`](LancesRoom.md#lancesroomlancebeforebattletext) / [`_LancesRoomLanceEndBattleText`](LancesRoom.md#lancesroomlanceendbattletext) / [`_LancesRoomLanceAfterBattleText`](LancesRoom.md#lancesroomlanceafterbattletext) |
| [`LancesRoomLanceAfterBattleText`](LancesRoom.md#lancesroomlanceafterbattletext) | 154–157 | Activer `EVENT_BEAT_LANCE` |

## Dialogues anglais

### LancesRoomLanceBeforeBattleText

`_LancesRoomLanceBeforeBattleText` · [text/LancesRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LancesRoom.asm#L1) · `LancesRoomLanceBeforeBattleText`

~~~text
Ah! I heard about
you <PLAYER>!

I lead the ELITE
FOUR! You can
call me LANCE the
dragon trainer!

You know that
dragons are
mythical POKéMON!

They're hard to
catch and raise,
but their powers
are superior!

They're virtually
indestructible!

Well, are you
ready to lose?

Your LEAGUE
challenge ends
with me, <PLAYER>!
~~~

### LancesRoomLanceEndBattleText

`_LancesRoomLanceEndBattleText` · [text/LancesRoom.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LancesRoom.asm#L30) · `LancesRoomLanceEndBattleText`

~~~text
That's it!

I hate to admit
it, but you are a
POKéMON master!
~~~

### LancesRoomLanceAfterBattleText

`_LancesRoomLanceAfterBattleText` · [text/LancesRoom.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LancesRoom.asm#L38) · `LancesRoomLanceAfterBattleText`

~~~text
I still can't
believe my
dragons lost to
you, <PLAYER>!

You are now the
POKéMON LEAGUE
champion!

...Or, you would
have been, but
you have one more
challenge ahead.

You have to face
another trainer!
His name is...

<RIVAL>!
He beat the ELITE
FOUR before you!

He is the real
POKéMON LEAGUE
champion!
~~~

## Accès et passages

Sources · `data/maps/objects/LancesRoom.asm` et `data/maps/headers/LancesRoom.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 24, 16 | [AgathasRoom](AgathasRoom.md) | 3 |
| 2 | 5, 0 | [ChampionsRoom](ChampionsRoom.md) | 1 |
| 3 | 6, 0 | [ChampionsRoom](ChampionsRoom.md) | 1 |
