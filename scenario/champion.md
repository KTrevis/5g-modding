# Master's Hall

The crown marks Blue's position. Four blue crystals frame the duel. The south driveway and the north door keep their axis. [FireRed](../build-atlas/ligue/champion/map.png) · [Compiled plan](../build-atlas/ligue/champion/kenon.png) · [Eidos view](../build-atlas/ligue/champion/eidos.png)

[Filmed trail](../build-atlas/ligue/blue/blue.mp4) on a copy of the demonstration backup. The catch starts at stage 6 after the duel, in front of the south entrance of zone 760. It shows the escort, door and arrival at the Hall of Fame. The catches of wave 11 below precede this change of scenery.

[Back to the League](league.md) · [Original plan](../maps/plans/champion.json) · [Scene](../mods/kanto/champion.lua) · [Test](../mods/kanto/tests/champion.lua)

## References

Revisions to the [growth](walkthrough.md). In pokered, see `scripts/ChampionsRoom.asm` of `ChampionsRoomPlayerEntersScript` to `ChampionsRoomCleanupScript`, `data/maps/objects/ChampionsRoom.asm` and `data/trainers/parties.asm` under `Rival3Data`. Text references in `text/ChampionsRoom.asm` are `_ChampionsRoomRivalIntroText`, `_RivalDefeatedText`, `_RivalVictoryText`, `_ChampionsRoomRivalAfterBattleText`, `_ChampionsRoomOakCongratulatesPlayerText`, `_ChampionsRoomOakDisappointedWithRivalText` and `_ChampionsRoomOakComeWithMeText`. The mod's English dialogs are original. The map of pokefirered `data/maps/PokemonLeague_ChampionsRoom/map.json` serves only to locate Oak's entrance behind the player.

## Gen V course

- Zone 760 uses block 1560. The south passage (8.19) joins 759:1. The north gate (8.3) joins 761-0. The pivot of model 40985 in X 8.97 centers the animated swing on column 8.
- In step 5, the player walks towards (8.10) against the rival in (8.9). The automatic scene keeps the controls until the zone changes. An out-of-step entry 5 and 6 returns to the lobby. Step 6 takes over the escort directly.
- Blue reuses board 202, class 103 and the provided headband, line 591 with six seats. A custom name uses line 434 to avoid the fixed name of Blue. The player retains his Gen V graphics.
- The rival starts with Roucarnage 61, Alakazam 59 and Rhinoferos 61. The last three are at levels 61, 63 and 65. The abilities and talents are adapted to Black.

| Player's first partner | 61 | 63 | 65 |
| --- | --- | --- | --- |
| Bulbasaur | Noadkoko | Leviator | Dracaudeuve |
| Charmander | Arcanin | Noadkoko | Tortank |
| Squirtle | Leviator | Arcanin | Florizarre |

- A defeat or a tie calls `plateau.defeat()`. The player returns neatly in 755, step 0. The permanent title remains intact.
- The victory goes to stage 6. Oak, sprite 203, enters from the south, addresses the player and then the rival and leads the player from the left to the door. Oak and the player open the door successively. Only the [Hall of Fame](hall-of-fame.md) assigns the title.

## Checks

- Lua with the search engine of deposit and simulated gaming services. The three choices cover defeat, equality, victory, Q1 recovery in stages 5 and 6, the custom name and refusal in stage 4. Tests `champion.lua`, `route22.lua` and `parcel.lua` passed.
- Kenon has controlled and published the locked plans. Pre-existing matrices and origins remain the same. The room has 148 free tiles. Global warnings on inaccessible tiles persist.
- Eidos on profile copies. Departure prepared in 759 after Lance, eight badges, choice Bulbasaur, Mewtwo 100 with Dracochoc. Passage 759 → 760, Blue stripe, victory, Oak entrance, orientations, two openings and finish in 761 checked. Successful native backup then back in 428 (44,261), title acquired and step 0 at reloading. The other two choices were checked until the launch of the duel and the six entries of the team, with the name Rudy for Charmander.
- Second course prepared in 760 in stage 5, eight badges, title already acquired, Magikarp 2 with Explosion. Defeated, hall 755, new registration and arrival in 756 in stage 1 with title intact. Equality and reloading in the full room are simulated in Lua.
- Captures in `build-atlas/vague11/maitre/`. The MP4s show the upper screen without sound, at real speed. The 207 s integral goes from the Lance Room to the finish at Oak. The 99 s extract cuts the intermediate turns of the fight. The defeat and recovery last 62 s. The generic, backup and additional variants do not appear in these videos.
