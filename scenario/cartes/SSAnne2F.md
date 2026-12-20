# SSAnne2F

[Carmin sur Mer](../carmin.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 7 | `SSANNE2F_WAITER` | Marche, axe nord–sud | `TEXT_SSANNE2F_WAITER` | [`SSAnne2FWaiterText`](SSAnne2F.md#ssanne2fwaitertext) |
| 36, 4 | `SSANNE2F_RIVAL` · masqué au départ (`TOGGLE_SS_ANNE_2F_RIVAL`) | Fixe, sud | `TEXT_SSANNE2F_RIVAL` | [`SSAnne2FRivalText`](SSAnne2F.md#ssanne2frivaltext) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.
Les trois variantes de chaque duel suivent le choix initial du rival, dans l’ordre Squirtle, Bulbasaur, Charmander.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `SSANNE2F_RIVAL` | `OPP_RIVAL2` 1 | Pidgeotto 19, Raticate 16, Kadabra 18, Wartortle 20 |
| `SSANNE2F_RIVAL` | `OPP_RIVAL2` 2 | Pidgeotto 19, Raticate 16, Kadabra 18, Ivysaur 20 |
| `SSANNE2F_RIVAL` | `OPP_RIVAL2` 3 | Pidgeotto 19, Raticate 16, Kadabra 18, Charmeleon 20 |

## Conditions et déroulement

### `scripts/SSAnne2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SSAnne2FDefaultScript` | 25–51 | Tester la position → hors zone : retour · Montrer `TOGGLE_SS_ANNE_2F_RIVAL` · Comparer `hSavedCoordIndex` à `$2` → différent : `.player_standing_right` · Voir `.RivalDownFourMovement` · Vers `.move_sprite` |
| `SSAnne2FDefaultScript.player_standing_right` | 53 | Voir `.RivalDownThreeMovement` |
| `SSAnne2FDefaultScript.move_sprite` | 55–58 | Déplacer le PNJ · Suite → `SSAnne2FRivalStartBattleScript` |
| `SSAnne2FDefaultScript.RivalDownFourMovement` | 61 | PNJ ↓ |
| `SSAnne2FDefaultScript.RivalDownThreeMovement` | 63–66 | PNJ ↓×3 |
| `SSAnne2FDefaultScript.PlayerCoordinatesArray` | 69–71 | Cases (36, 8), (37, 8) |
| `SSAnne2FSetFacingDirectionScript` | 74–80 | Comparer `wXCoord` à `37` → différent : `.player_standing_left` · Orientation `PLAYER_DIR_LEFT` · Orientation `SPRITE_FACING_RIGHT` · Vers `.set_facing_direction` |
| `SSAnne2FRivalStartBattleScript` | 90–108 | Vers `SSAnne2FSetFacingDirectionScript` · Texte [`SSAnne2FRivalText`](SSAnne2F.md#ssanne2frivaltext) · Duel `OPP_RIVAL2` · Comparer `wRivalStarter` à `STARTER2` → différent : `.NotSquirtle` |
| `SSAnne2FRivalStartBattleScript.NotSquirtle` | 110–113 | Comparer à `STARTER3` → différent : `.Charmander` |
| `SSAnne2FRivalStartBattleScript.done` | 117–122 | Vers `SSAnne2FSetFacingDirectionScript` · Suite → `SSAnne2FRivalAfterBattleScript` |
| `SSAnne2FRivalAfterBattleScript` | 125–141 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `SSAnne2FResetScripts` · Vers `SSAnne2FSetFacingDirectionScript` · Texte [`_SSAnne2FRivalCutMasterText`](SSAnne2F.md#ssanne2frivalcutmastertext) · Comparer `wXCoord` à `37` → différent : `.player_standing_left` · Voir `.RivalDownFourMovement` · Vers `.move_sprite` |
| `SSAnne2FRivalAfterBattleScript.player_standing_left` | 143 | Voir `.RivalWalkAroundPlayerMovement` |
| `SSAnne2FRivalAfterBattleScript.move_sprite` | 145–154 | Déplacer le PNJ · Suite → `SSAnne2FRivalExitScript` |
| `SSAnne2FRivalAfterBattleScript.RivalWalkAroundPlayerMovement` | 157–158 | PNJ → ↓ |
| `SSAnne2FRivalAfterBattleScript.RivalDownFourMovement` | 160–164 | PNJ ↓×4 |
| `SSAnne2FRivalExitScript` | 167–178 | Masquer `TOGGLE_SS_ANNE_2F_RIVAL` · Suite → `SSAnne2FNoopScript` |
| [`SSAnne2FRivalText`](SSAnne2F.md#ssanne2frivaltext) | 191–200 | Texte [`_SSAnne2FRivalText`](SSAnne2F.md#ssanne2frivaltext) · Texte [`_SSAnne2FRivalDefeatedText`](SSAnne2F.md#ssanne2frivaldefeatedtext) · Texte [`_SSAnne2FRivalVictoryText`](SSAnne2F.md#ssanne2frivalvictorytext) |

## Dialogues anglais

### SSAnne2FWaiterText

`_SSAnne2FWaiterText` · [text/SSAnne2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2F.asm#L1) · `SSAnne2FWaiterText`

~~~text
This ship, she is
a luxury liner
for trainers!

At every port, we
hold parties with
invited trainers!
~~~

### SSAnne2FRivalText

`_SSAnne2FRivalText` · [text/SSAnne2F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2F.asm#L11) · `SSAnne2FRivalText.Text`

~~~text
<RIVAL>: Bonjour!
<PLAYER>!

Imagine seeing
you here!

<PLAYER>, were you
really invited?

So how's your
POKéDEX coming?

I already caught
40 kinds, pal!

Different kinds
are everywhere!

Crawl around in
grassy areas!
~~~

### SSAnne2FRivalDefeatedText

`_SSAnne2FRivalDefeatedText` · [text/SSAnne2F.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2F.asm#L34) · `SSAnne2FRivalDefeatedText`

~~~text
Humph!

At least you're
raising your
POKéMON!
~~~

### SSAnne2FRivalVictoryText

`_SSAnne2FRivalVictoryText` · [text/SSAnne2F.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2F.asm#L42) · `SSAnne2FRivalVictoryText`

~~~text
<PLAYER>! What are
you, seasick?

You should shape
up, pal!
~~~

### SSAnne2FRivalCutMasterText

`_SSAnne2FRivalCutMasterText` · [text/SSAnne2F.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2F.asm#L50) · `SSAnne2FRivalCutMasterText`

~~~text
<RIVAL>: I heard
there was a CUT
master on board.

But, he was just a
seasick, old man!

But, CUT itself is
really useful!

You should go see
him! Smell ya!
~~~

## Accès et passages

Sources · `data/maps/objects/SSAnne2F.asm` et `data/maps/headers/SSAnne2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 9, 11 | [SSAnne2FRooms](SSAnne2FRooms.md) | 1 |
| 2 | 13, 11 | [SSAnne2FRooms](SSAnne2FRooms.md) | 3 |
| 3 | 17, 11 | [SSAnne2FRooms](SSAnne2FRooms.md) | 5 |
| 4 | 21, 11 | [SSAnne2FRooms](SSAnne2FRooms.md) | 7 |
| 5 | 25, 11 | [SSAnne2FRooms](SSAnne2FRooms.md) | 9 |
| 6 | 29, 11 | [SSAnne2FRooms](SSAnne2FRooms.md) | 11 |
| 7 | 2, 4 | [SSAnne1F](SSAnne1F.md) | 9 |
| 8 | 2, 12 | [SSAnne3F](SSAnne3F.md) | 2 |
| 9 | 36, 4 | [SSAnneCaptainsRoom](SSAnneCaptainsRoom.md) | 1 |
