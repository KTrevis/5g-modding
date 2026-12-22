# ChampionsRoom

[Indigo Plateau and Hall of Fame](../league.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 2 | `CHAMPIONSROOM_RIVAL` | Stationary, facing south | `TEXT_CHAMPIONSROOM_RIVAL` | [`ChampionsRoomRivalText`](ChampionsRoom.md#championsroomrivalintrotext) |
| 3, 7 | `CHAMPIONSROOM_OAK` · initially hidden (`TOGGLE_CHAMPIONS_ROOM_OAK`) | Stationary, facing north | `TEXT_CHAMPIONSROOM_OAK` | [`ChampionsRoomOakText`](ChampionsRoom.md#championsroomoaktext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.
The three variants of each duel follow the initial choice of the rival, in the order Squirtle, Bulbasaur, Charmander.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `CHAMPIONSROOM_RIVAL` | `OPP_RIVAL3` 1 | Pidgeot 61, Alakazam 59, Rhydon 61, Arcanine 61, Exeggutor 63, Blastoise 65 |
| `CHAMPIONSROOM_RIVAL` | `OPP_RIVAL3` 2 | Pidgeot 61, Alakazam 59, Rhydon 61, Gyarados 61, Arcanine 63, Venusaur 65 |
| `CHAMPIONSROOM_RIVAL` | `OPP_RIVAL3` 3 | Pidgeot 61, Alakazam 59, Rhydon 61, Exeggutor 61, Gyarados 63, Charizard 65 |

## Conditions and sequence

### `scripts/ChampionsRoom.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `ChampionsRoomPlayerEntersScript` | 31–41 | See `RivalEntrance_RLEMovement` · Impaired procedure · Next → `ChampionsRoomRivalReadyToBattleScript` |
| `RivalEntrance_RLEMovement` | 44–47 | Player ↑×3 → ↑ |
| `ChampionsRoomRivalReadyToBattleScript` | 50–76 | Clear `BIT_BATTLE_ANIMATION` · Text [`ChampionsRoomRivalText`](ChampionsRoom.md#championsroomrivalintrotext) · Text [`_RivalDefeatedText`](ChampionsRoom.md#rivaldefeatedtext) · Text [`_RivalVictoryText`](ChampionsRoom.md#rivalvictorytext) · Duel `OPP_RIVAL3` · Compare `wRivalStarter` to `STARTER2` → different: `.NotStarter2` |
| `ChampionsRoomRivalReadyToBattleScript` | 50–76 | To `.saveTrainerId` |
| `ChampionsRoomRivalReadyToBattleScript.NotStarter2` | 78–81 | Compare to `STARTER3` → different: `.NotStarter3` · To `.saveTrainerId` |
| `ChampionsRoomRivalReadyToBattleScript.saveTrainerId` | 85–91 | Next → `ChampionsRoomRivalDefeatedScript` |
| `ChampionsRoomRivalDefeatedScript` | 94–109 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `ResetRivalScript` · Set `EVENT_BEAT_CHAMPION_RIVAL` · Text [`ChampionsRoomRivalText`](ChampionsRoom.md#championsroomrivalintrotext) · Next → `ChampionsRoomOakArrivesScript` |
| `ChampionsRoomOakArrivesScript` | 112–128 | Text [`_ChampionsRoomOakText`](ChampionsRoom.md#championsroomoaktext) · See `OakEntranceAfterVictoryMovement` · Move NPC · Show `TOGGLE_CHAMPIONS_ROOM_OAK` · Next → `ChampionsRoomOakCongratulatesPlayerScript` |
| `OakEntranceAfterVictoryMovement` | 131–136 | PNJ ↑×5 |
| `ChampionsRoomOakCongratulatesPlayerScript` | 139–159 | Facing `PLAYER_DIR_LEFT` · Facing `SPRITE_FACING_LEFT` · Text [`ChampionsRoomOakCongratulatesPlayerText`](ChampionsRoom.md#championsroomoakcongratulatesplayertext) · Next → `ChampionsRoomOakDisappointedWithRivalScript` |
| `ChampionsRoomOakDisappointedWithRivalScript` | 162–172 | Facing `SPRITE_FACING_RIGHT` · Text [`_ChampionsRoomOakDisappointedWithRivalText`](ChampionsRoom.md#championsroomoakdisappointedwithrivaltext) · Next → `ChampionsRoomOakComeWithMeScript` |
| `ChampionsRoomOakComeWithMeScript` | 175–189 | Text [`_ChampionsRoomOakComeWithMeText`](ChampionsRoom.md#championsroomoakcomewithmetext) · See `OakExitChampionsRoomMovement` · Move NPC · Next → `ChampionsRoomOakExitsScript` |
| `OakExitChampionsRoomMovement` | 192–194 | PNJ ↑×2 |
| `ChampionsRoomOakExitsScript` | 197–205 | Hide `TOGGLE_CHAMPIONS_ROOM_OAK` · Next → `ChampionsRoomPlayerFollowsOakScript` |
| `ChampionsRoomPlayerFollowsOakScript` | 208–218 | See `WalkToHallOfFame_RLEMovement` · Impaired procedure · Next → `ChampionsRoomCleanupScript` |
| `WalkToHallOfFame_RLEMovement` | 221–223 | Player ← ↑×4 |
| `ChampionsRoomCleanupScript` | 226–233 | Next → `ChampionsRoomDefaultScript` |
| [`ChampionsRoomRivalText`](ChampionsRoom.md#championsroomrivalintrotext) | 252–256 | Check `EVENT_BEAT_CHAMPION_RIVAL` · Text [`_ChampionsRoomRivalIntroText`](ChampionsRoom.md#championsroomrivalintrotext) · Text [`_ChampionsRoomRivalAfterBattleText`](ChampionsRoom.md#championsroomrivalafterbattletext) |
| [`ChampionsRoomOakCongratulatesPlayerText`](ChampionsRoom.md#championsroomoakcongratulatesplayertext) | 282–288 | Read `wPlayerStarter` · Text [`_ChampionsRoomOakCongratulatesPlayerText`](ChampionsRoom.md#championsroomoakcongratulatesplayertext) |

## English dialogue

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

## Exits and connections

Sources · `data/maps/objects/ChampionsRoom.asm` and `data/maps/headers/ChampionsRoom.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | [LancesRoom](LancesRoom.md) | 2 |
| 2 | 4, 7 | [LancesRoom](LancesRoom.md) | 3 |
| 3 | 3, 0 | [HallOfFame](HallOfFame.md) | 1 |
| 4 | 4, 0 | [HallOfFame](HallOfFame.md) | 1 |
