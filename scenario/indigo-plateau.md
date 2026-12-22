# Indigo Plateau

Decors taken from `main` (`db959dea1`). The [visits to the rooms](../build-atlas/vague11/main/Ligue.mp4) shows this version. The catches of the original lots show the old decorations.

[Route 23](route-23.md) · [League](league.md) · [Outside](../maps/plans/indigo-plateau.json) · [Hall](../maps/plans/indigo-plateau-hall.json) · [Scenario](../mods/kanto/plateau.lua)

## References and adaptation

- The local reference pokered `1982c0c` gives the roles in `data/maps/objects/IndigoPlateauLobby.asm`. The script `scripts/IndigoPlateauLobby.asm` erases the attempt at entry. The `_IndigoPlateauLobbyGymGuideText` and `_IndigoPlateauLobbyCooltrainerFText` labels of `text/IndigoPlateauLobby.asm` describe the tips. The English lines of the mod are original.
- The exterior preserves the cliffs and the facade of wave 11. The hall and the [Communications Room](../maps/plans/indigo-plateau-communication.json) take over the hand plans. The staircase connects (3,16) in 755 to (4.9) in 762. The terminals are decorative.
- The [collar](../build-atlas/vague11/col/Col-Indigo.mp4) crosses on foot. Matrix 577 places the plateau in (0.0) and Route 23 in (0.32). The coordinates of the table are local to each area.

## Passages

| Start | Destination | Observed arrival |
| --- | --- | --- |
| 750, north edge (20.00) | 754, south edge | (20,31) |
| 754, south edge (20.31) | 750, north edge | (20,0) |
| 754, door 0 (16.11) | 755, exit 0 (13–15,18) | (14,18) |
| 755, exit 0 | 754, door 0 | (16,12) |
| Gate 1 (6.3) | 756, exit 0 | (8,13), then walk to (8,10) |

## Attempt and recovery

- The nurse in (16.11) looks after from the counter (16.12). The seller in (2.9) offers Hyper Potion, Full Restore, Revive and Full Heal at the counter (3.9). The counsellors wait in (9.12) and (8.6).
- In (6.5), registration controls badges 0 to 7 and the presence of a Pokémon. The player can try again with A in front of the threshold. Confirmation unlocks (6.4) and fixes `leagueStage = 1`. Exiting the line or returning to the lobby cancels the attempt. Room 756 prohibits the return on foot.
- After a defeat or a draw, the scripts 756 to 760 call `require("plateau").defeat()`. This function heals the team, resets `leagueStage` to zero and brings the player back in (16,13), against the nurse. This specific return to the League does not change the native Rescue Center and does not withdraw any money. The Hall of Fame remains owner of `leagueChampion`.

## Checks

- [Lua Hall Test](../mods/kanto/tests/plateau.lua) with every missing badge, empty team, refusal, care, purchase, refund, lack of funds, withdrawal, new registration and defeat. Lua carl tests, route 23, advice, master and pantheon pass as well. Python tests on roads 23 and Victoire pass.
- Kenon reports the two tiles behind the staff counters. Eidos confirms both interactions from the public side.
- Eidos on disposable copies of the Black profile. Round trip from the pass to the hall, signboards, side dialogues with back to the pose, refusal without badge, care from 5 to 107 PV, purchase of a Hyper Potion for 1,200 out of 3,000. With eight badges, a Pokémon level 55 to 1 PV and the permanent title already obtained, defeat in the first room, return to the hall at 107 PV and new entry in the same part. The title remains acquired.
- The recovery after closing the game and the other defeats are not filmed by this lot. The two silent MP4s of `build-atlas/vague11/plateau/` show the higher screen at normal speed. The integral gathers the final sockets. The extract omits the signaling, the tips, the reverse route and the refusal.
