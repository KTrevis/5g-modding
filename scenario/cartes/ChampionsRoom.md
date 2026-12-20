# ChampionsRoom

[Plateau Indigo et Panthéon](../ligue.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 2 | `CHAMPIONSROOM_RIVAL` | Fixe, sud | `TEXT_CHAMPIONSROOM_RIVAL` | [`ChampionsRoomRivalText`](ChampionsRoom.md#championsroomrivalintrotext) |
| 3, 7 | `CHAMPIONSROOM_OAK` · masqué au départ (`TOGGLE_CHAMPIONS_ROOM_OAK`) | Fixe, nord | `TEXT_CHAMPIONSROOM_OAK` | [`ChampionsRoomOakText`](ChampionsRoom.md#championsroomoaktext) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.
Les trois variantes de chaque duel suivent le choix initial du rival, dans l’ordre Squirtle, Bulbasaur, Charmander.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `CHAMPIONSROOM_RIVAL` | `OPP_RIVAL3` 1 | Pidgeot 61, Alakazam 59, Rhydon 61, Arcanine 61, Exeggutor 63, Blastoise 65 |
| `CHAMPIONSROOM_RIVAL` | `OPP_RIVAL3` 2 | Pidgeot 61, Alakazam 59, Rhydon 61, Gyarados 61, Arcanine 63, Venusaur 65 |
| `CHAMPIONSROOM_RIVAL` | `OPP_RIVAL3` 3 | Pidgeot 61, Alakazam 59, Rhydon 61, Exeggutor 61, Gyarados 63, Charizard 65 |

## Conditions et déroulement

### `scripts/ChampionsRoom.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `ChampionsRoomPlayerEntersScript` | 31–41 | Voir `RivalEntrance_RLEMovement` · Marche imposée · Suite → `ChampionsRoomRivalReadyToBattleScript` |
| `RivalEntrance_RLEMovement` | 44–47 | Joueur ↑×3 → ↑ |
| `ChampionsRoomRivalReadyToBattleScript` | 50–76 | Effacer `BIT_BATTLE_ANIMATION` · Texte [`ChampionsRoomRivalText`](ChampionsRoom.md#championsroomrivalintrotext) · Texte [`_RivalDefeatedText`](ChampionsRoom.md#rivaldefeatedtext) · Texte [`_RivalVictoryText`](ChampionsRoom.md#rivalvictorytext) · Duel `OPP_RIVAL3` · Comparer `wRivalStarter` à `STARTER2` → différent : `.NotStarter2` |
| `ChampionsRoomRivalReadyToBattleScript` | 50–76 | Vers `.saveTrainerId` |
| `ChampionsRoomRivalReadyToBattleScript.NotStarter2` | 78–81 | Comparer à `STARTER3` → différent : `.NotStarter3` · Vers `.saveTrainerId` |
| `ChampionsRoomRivalReadyToBattleScript.saveTrainerId` | 85–91 | Suite → `ChampionsRoomRivalDefeatedScript` |
| `ChampionsRoomRivalDefeatedScript` | 94–109 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `ResetRivalScript` · Activer `EVENT_BEAT_CHAMPION_RIVAL` · Texte [`ChampionsRoomRivalText`](ChampionsRoom.md#championsroomrivalintrotext) · Suite → `ChampionsRoomOakArrivesScript` |
| `ChampionsRoomOakArrivesScript` | 112–128 | Texte [`_ChampionsRoomOakText`](ChampionsRoom.md#championsroomoaktext) · Voir `OakEntranceAfterVictoryMovement` · Déplacer le PNJ · Montrer `TOGGLE_CHAMPIONS_ROOM_OAK` · Suite → `ChampionsRoomOakCongratulatesPlayerScript` |
| `OakEntranceAfterVictoryMovement` | 131–136 | PNJ ↑×5 |
| `ChampionsRoomOakCongratulatesPlayerScript` | 139–159 | Orientation `PLAYER_DIR_LEFT` · Orientation `SPRITE_FACING_LEFT` · Texte [`ChampionsRoomOakCongratulatesPlayerText`](ChampionsRoom.md#championsroomoakcongratulatesplayertext) · Suite → `ChampionsRoomOakDisappointedWithRivalScript` |
| `ChampionsRoomOakDisappointedWithRivalScript` | 162–172 | Orientation `SPRITE_FACING_RIGHT` · Texte [`_ChampionsRoomOakDisappointedWithRivalText`](ChampionsRoom.md#championsroomoakdisappointedwithrivaltext) · Suite → `ChampionsRoomOakComeWithMeScript` |
| `ChampionsRoomOakComeWithMeScript` | 175–189 | Texte [`_ChampionsRoomOakComeWithMeText`](ChampionsRoom.md#championsroomoakcomewithmetext) · Voir `OakExitChampionsRoomMovement` · Déplacer le PNJ · Suite → `ChampionsRoomOakExitsScript` |
| `OakExitChampionsRoomMovement` | 192–194 | PNJ ↑×2 |
| `ChampionsRoomOakExitsScript` | 197–205 | Masquer `TOGGLE_CHAMPIONS_ROOM_OAK` · Suite → `ChampionsRoomPlayerFollowsOakScript` |
| `ChampionsRoomPlayerFollowsOakScript` | 208–218 | Voir `WalkToHallOfFame_RLEMovement` · Marche imposée · Suite → `ChampionsRoomCleanupScript` |
| `WalkToHallOfFame_RLEMovement` | 221–223 | Joueur ← ↑×4 |
| `ChampionsRoomCleanupScript` | 226–233 | Suite → `ChampionsRoomDefaultScript` |
| [`ChampionsRoomRivalText`](ChampionsRoom.md#championsroomrivalintrotext) | 252–256 | Tester `EVENT_BEAT_CHAMPION_RIVAL` · Texte [`_ChampionsRoomRivalIntroText`](ChampionsRoom.md#championsroomrivalintrotext) · Texte [`_ChampionsRoomRivalAfterBattleText`](ChampionsRoom.md#championsroomrivalafterbattletext) |
| [`ChampionsRoomOakCongratulatesPlayerText`](ChampionsRoom.md#championsroomoakcongratulatesplayertext) | 282–288 | Lire `wPlayerStarter` · Texte [`_ChampionsRoomOakCongratulatesPlayerText`](ChampionsRoom.md#championsroomoakcongratulatesplayertext) |

## Dialogues anglais

### ChampionsRoomRivalIntroText

`_ChampionsRoomRivalIntroText` · [text/ChampionsRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ChampionsRoom.asm#L1) · `ChampionsRoomRivalText.IntroText`

~~~text
<RIVAL>: Hey!

I was looking
forward to seeing
you, <PLAYER>!

My rival should
be strong to keep
me sharp!

While working on
POKéDEX, I looked
all over for
powerful POKéMON!

Not only that, I
assembled teams
that would beat
any POKéMON type!

And now!

I'm the POKéMON
LEAGUE champion!

<PLAYER>! Do you
know what that
means?

I'll tell you!

I am the most
powerful trainer
in the world!
~~~

### RivalDefeatedText

`_RivalDefeatedText` · [text/ChampionsRoom.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ChampionsRoom.asm#L38) · `RivalDefeatedText`

~~~text
NO!
That can't be!
You beat my best!

After all that
work to become
LEAGUE champ?

My reign is over
already?
It's not fair!
~~~

### RivalVictoryText

`_RivalVictoryText` · [text/ChampionsRoom.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ChampionsRoom.asm#L52) · `RivalVictoryText`

~~~text
Hahaha!
I won, I won!

I'm too good for
you, <PLAYER>!

You did well to
even reach me,
<RIVAL>, the
POKéMON genius!

Nice try, loser!
Hahaha!
~~~

### ChampionsRoomRivalAfterBattleText

`_ChampionsRoomRivalAfterBattleText` · [text/ChampionsRoom.asm:68](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ChampionsRoom.asm#L68) · `ChampionsRoomRivalAfterBattleText`

~~~text
Why?
Why did I lose?

I never made any
mistakes raising
my POKéMON...

Darn it! You're
the new POKéMON
LEAGUE champion!

Although I don't
like to admit it.
~~~

### ChampionsRoomOakText

`_ChampionsRoomOakText` · [text/ChampionsRoom.asm:84](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ChampionsRoom.asm#L84) · `ChampionsRoomOakText`

~~~text
OAK: <PLAYER>!
~~~

### ChampionsRoomOakCongratulatesPlayerText

`_ChampionsRoomOakCongratulatesPlayerText` · [text/ChampionsRoom.asm:88](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ChampionsRoom.asm#L88) · `ChampionsRoomOakCongratulatesPlayerText.Text`

~~~text
OAK: So, you won!
Congratulations!
You're the new
POKéMON LEAGUE
champion!

You've grown up so
much since you
first left with
<wNameBuffer>!

<PLAYER>, you have
come of age!
~~~

### ChampionsRoomOakDisappointedWithRivalText

`_ChampionsRoomOakDisappointedWithRivalText` · [text/ChampionsRoom.asm:106](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ChampionsRoom.asm#L106) · `ChampionsRoomOakDisappointedWithRivalText`

~~~text
OAK: <RIVAL>! I'm
disappointed!

I came when I
heard you beat
the ELITE FOUR!

But, when I got
here, you had
already lost!

<RIVAL>! Do you
understand why
you lost?

You have forgotten
to treat your
POKéMON with
trust and love!

Without them, you
will never become
a champ again!
~~~

### ChampionsRoomOakComeWithMeText

`_ChampionsRoomOakComeWithMeText` · [text/ChampionsRoom.asm:132](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ChampionsRoom.asm#L132) · `ChampionsRoomOakComeWithMeText`

~~~text
OAK: <PLAYER>!

You understand
that your victory
was not just your
own doing!

The bond you share
with your POKéMON
is marvelous!

<PLAYER>!
Come with me!
~~~

## Accès et passages

Sources · `data/maps/objects/ChampionsRoom.asm` et `data/maps/headers/ChampionsRoom.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | [LancesRoom](LancesRoom.md) | 2 |
| 2 | 4, 7 | [LancesRoom](LancesRoom.md) | 3 |
| 3 | 3, 0 | [HallOfFame](HallOfFame.md) | 1 |
| 4 | 4, 0 | [HallOfFame](HallOfFame.md) | 1 |
