# HallOfFame

[Plateau Indigo et Panthéon](../ligue.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 2 | `HALLOFFAME_OAK` | Fixe, sud | `TEXT_HALLOFFAME_OAK` | [`HallOfFameOakText`](HallOfFame.md#halloffameoaktext) |

## Conditions et déroulement

### `scripts/HallOfFame.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `HallOfFameResetEventsAndSaveScript` | 24–51 | Activer `BIT_UNUSED_BEAT_ELITE_4` · Effacer `INDIGO_PLATEAU_EVENTS_START` à `INDIGO_PLATEAU_EVENTS_END` |
| `HallOfFameDefaultScript` | 61–71 | Voir `HallOfFameEntryMovement` · Marche imposée · Suite → `HallOfFameOakCongratulationsScript` |
| `HallOfFameEntryMovement` | 74–75 | Joueur ↑×5 |
| `HallOfFameOakCongratulationsScript` | 78–104 | Orientation `PLAYER_DIR_RIGHT` · Orientation `SPRITE_FACING_LEFT` · Texte [`_HallOfFameOakText`](HallOfFame.md#halloffameoaktext) · Masquer `TOGGLE_CERULEAN_CAVE_GUY` · Suite → `HallOfFameResetEventsAndSaveScript` |

## Dialogues anglais

### HallOfFameOakText

`_HallOfFameOakText` · [text/HallOfFame.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/HallOfFame.asm#L1) · `HallOfFameOakText`

~~~text
OAK: Er-hem!
Congratulations
<PLAYER>!

This floor is the
POKéMON HALL OF
FAME!

POKéMON LEAGUE
champions are
honored for their
exploits here!

Their POKéMON are
also recorded in
the HALL OF FAME!

<PLAYER>! You have
endeavored hard
to become the new
LEAGUE champion!

Congratulations,
<PLAYER>, you and
your POKéMON are
HALL OF FAMERs!
~~~

## Accès et passages

Sources · `data/maps/objects/HallOfFame.asm` et `data/maps/headers/HallOfFame.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 7 | [ChampionsRoom](ChampionsRoom.md) | 3 |
| 2 | 5, 7 | [ChampionsRoom](ChampionsRoom.md) | 4 |
