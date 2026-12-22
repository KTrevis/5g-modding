# Elite Four

Decors taken from `main` (`db959dea1`). The [visits to the rooms](../build-atlas/vague11/main/Ligue.mp4) shows this version. The catches of the original lots show the old decorations.

[Progress of the League](league.md) · [Script](../mods/kanto/elite_four.lua) · [Tests](../mods/kanto/tests/elite_four.lua)

The four plans are original. The local references in [growth](walkthrough.md) are used for rules and teams. The English texts were written for the mod.

| Room | Plan and block | Script and text in pokered | Label before combat | Team of data/trainers/parties.asm |
|---|---|---|---|---|
| 756 | [Lorelei](../maps/plans/elite-four-lorelei.json) · 1545 | LoreleisRoom.asm | _LoreleisRoomLoreleiBeforeBattleText | Dewgong 54, Cloyster 53, Slowbro 54, Jynx 56, Lapras 56 |
| 757 | [Bruno](../maps/plans/elite-four-bruno.json) · 1546 | BrunosRoom.asm | _BrunoBeforeBattleText | Onix 53, Hitmonchan 55, Hitmonlee 55, Onix 56, Machamp 58 |
| 758 | [Agatha](../maps/plans/elite-four-agatha.json) · 1547 | AgathasRoom.asm | _AgathaBeforeBattleText | Gengar 56, Golbat 56, Haunter 55, Arbok 58, Gengar 60 |
| 759 | [Launch](../maps/plans/elite-four-lance.json) · 1548 | LancesRoom.asm | _LancesRoomLanceBeforeBattleText | Gyarados 58, Dragonair 56, Dragonair56, Aerodactyl 60, Dragonite 62 |

The same file names are found in scripts/, text/ and data/maps/objects/. The winning and recall variants bear the EndBattleText and AfterBattleText suffixes. The first three refusals to return are the DontRunAwayText suffx. The positions of the PokemonLeague_* files of pokefirered have been consulted. Geometries, sets and routes are specific to these plans. Capabilities and talents are adapted to Gen V.

## Course and recovery

- The hall launches the attempt with LeagueStage at 1. Each room accepts its challenge number or this number plus one after victory. An inconsistent step takes you back to the hall. The permanent LeagueChampion state remains intact.
- The southern threshold remains blocked in [8,13] at Lorelei, Bruno and Agatha, in [8,15] at Lance. The player joins [8,10]. If he returns to the threshold, a message explains the lock and the player rises from a tile.
- The NPC waits for [8.7]. The first three challenges start by interaction. At Lance, the player automatically joins [8.8] and the duel starts. This straight-line approach adapts WalkToLance. Interaction remains available in case of interruption.
- The victory opens [8.4] before passage 1, in [8.3]. The passage of Lance leads to the Master in zone 760. A second dialogue after victory does not revive any duel.
- The Q1 backup keeps LeagueStage. The loading restores collisions and conversation. A defeat or tie calls plateau.defeat, heals the team and returns to the hall in [16,13] to step 0.

## Resources and controls

- [Library provided](sprites/hgss/README.md). Dragoon land, portraits of MufasaKong. The additional redistribution conditions remain unknown. The player retains his Gen V graphics.
- Bruno and Lance use plates 39 and 41, codes 205 and 207, and the elite-four/bruno-1 portraits and champions/lance-1. Lorelei and Agatha fieldboards are **PurpleZaffre** (compulsory credit, prohibited redistribution). See [sources](sprites/README.md#elite-four). The VS busts and the portraits at the foot of Lorelei & Agatha use Skidmarc's GIFs25. Fixed portraits and their pallets occupy members 616, 617, 623 and 632, 633, 639 of `a/0/7/2`.
- The four teams use five seats. The Commission's native lines keep their introductions. The messages come from `176.msg` and the image/palette pairs from `a/1/8/0`. The order of the bands differs from that of the battles.

| Character | Overworld | Class | Line | Image / palette | Message |
| --- | --- | --- | --- | --- | --- |
| Lorelei (Lorelei) | 113 | 78 | 228 | 15 / 37 | 14 |
| Bruno (Bruno) | 205 | 79 | 229 | 17 / 39 | 16 |
| Agatha | 114 | 80 | 230 | 16 / 38 | 15 |
| Launch (Lance) | 207 | 81 | 231 | 18 / 40 | 17 |

- [Eidos captures](../build-atlas/vague11/sprites/Conseil-VS.mp4) of the side dialogues and the four introductions, on prepared profiles. The videos of the complete duels below precede this change.
- The simulations check the twenty species/level pairs, the two locks, the orientations, the recovery, the stage rejections, the victories, the defeats and the equalitys. Kenon validated and compiled the four plans with the neighbors.
- Eidos on profile copies. Each challenge starts at the threshold, with eight badges, the stage prepared and Mewtwo level 100. The exits resume in [8,8] after victory with the next stage prepared. The auxiliary checks show the lateral dialogues, the refusals and a defeat against Lorelei with Chenipan level 2. The mute videos show the higher screen at normal speed. The extract cuts off the intermediate exchanges and the auxiliary tests. The integral keeps the four duels and these tests.
- A native Eidos backup on a temporary profile was created in zone 758, to the left of Agatha. After changing to memory and then restoring the control point, the terrain ready in [9.7] found Agatha, leagueStage set to 3 and leagueChampion set to true. This technical trial remains out of video.
