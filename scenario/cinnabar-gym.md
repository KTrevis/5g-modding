# Cinnabar Island · Blaine Gym

## Access and route

- [Original plan 739](../maps/plans/cinnabar-gym.json) uses block 1440. Door 4 of [Island 726](../maps/plans/cinnabar-island.json) leads to exit 0, width three. The return leads to (55, 395) in the matrix.
- [The script](../mods/kanto/blaine.lua) locks the door (55, 394) unless the Bag contains Secret Key 661. Walk freely across (55, 395) or face north and press A to read the warning. The key remains in the Bag.
- The guide is held in (18:27). The statues in (12:28) and (18:28) indicate specialty and victory. From the entrance, head north on column 15.
- Each partition has an opening. A black construction cone (181) materializes the closing. Press A in front of the cone to read the question. A good answer removes the barrier and leaves the optional duel. Cancel does not change anything. An error launches the duel of the post. Beat directly its coach also frees the passage.
- The optional Avery student doesn't command any doors. The seven challenges stop after the victory over Blaine.

| Door (Z) | Answer | Trainer (X, Z) | Team |
|---|---|---|---|
| Free | — | Avery (18, 26) | Goupix 36 × 2, Feunard 36 |
| 1 (25) | Yes | Quinn (12, 26) | Caninos 36, Goupix 36, Feunard 36 |
| 2 (21) | No | Erik (18, 22) | Ponyta 34, Charmander 34, Goupix 34, Caninos 34 |
| 3 (17) | No | Ramon (12, 18) | Ponyta 41 |
| 4 (13) | No | Derek (18, 14) | Galopa 41 |
| 5 (9) | Yes | Dusty (12, 10) | Goupix 37, Caninos 37 |
| 6 (5) | No | Zac (18, 6) | Caninos 37, Goupix 37 |
| Champion | — | Blaine (15, 3) | Caninos 42, Ponyta 40, Galopa 42, Arcanin 47 |

## Progress

- The [saved fields](../mods/kanto/blaine_fields.lua) separate the six openings `cinnabarGate1…6` from the seven victories `beatCinnabarTrainer0…6`. A defeat retains the previous openings.
- `beatBlaine` validates the duel. The Volcan Badge award checks bit 6 before and after the call. This bit enters the control of Viridian City.
- `gotTM38` follows the TM38 Native Deflagration (365). If the Bag refuses the object, talk to the champion resumes the distribution. A copy already present is enough. No object modified.

## References and adaptation

- See [Reference revisions](walkthrough.md), [Gen I form](maps/CinnabarGym.md) and [the island](cinnabar-island.md). In pokered, consult `scripts/CinnabarIsland.asm` → `CinnabarIslandDefaultScript`, `engine/events/hidden_events/cinnabar_gym_quiz.asm` → `CinnabarGymQuiz_AskQuestion`, `scripts/CinnabarGym.asm` → `CinnabarGymOpenGateScript` and `CinnabarGymBlainePostBattleScript`. The teams come from `data/trainers/parties.asm`.
- The questions take up the themes of the `data/text/text_2.asm` → `_CinnabarQuizQuestionsText1…6`The English dialogues are original. The positions replace the separate machines. The coach engages the fight from his post. No external plan imported.
- Blaine uses the [Dragoon’s overworld sheet 49](sprites/hgss/overworld/sprites/49-blaine.png), code 106 of the mod. [portrait of MufasaKong](sprites/hgss/battle/kanto/blaine-1.png) uses members 424, 425 and 431. The [duel line 131](../mods/kanto/pewter_npcs.lua) receives four seats, class 54. The headband comes from the Blaine cell (98, 428, 96 × 64) of board 27185 provided, members 12 and 34, message 11. See [Library conditions](sprites/hgss/README.md).
- Students use native field and combat couples 61/57 and 73/52. The player retains his Gen V resources.

## Checks

- [Lua tests](../mods/kanto/tests/blaine.lua) with the quest SDK, bag and simulated fights. They cover the threshold, the six errors followed by defeats, cancellation, answers, direct duels, rotation, reloading, zero, the refused badge and the full bag.
- Eidos with temporary profiles. Checking the threshold with and without key, the output, the six responses in a continuous crossing, the duel after error, the lateral approaches, the banner, the portrait and the two rewards.
