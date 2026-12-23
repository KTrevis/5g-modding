# Route 22 and post of the League

## Fittings

- [Viridian City](../maps/plans/viridian.json), zone 434, keeps its origin (32,160). The four tiles in X 0–1, Z 16–17 extend the driveway westward.
- [Route 22](../maps/plans/route-22.json), zone 748, block 1470, origin (0,160). The FireRed layout (atlas bounds 64,2992–1008,3504) is compressed horizontally into one block. Walk south around the trees, then north through the grass. Follow the upper path west past the pond and enter the fenced yard from the south. The lower path returns east. Warp 0 at (6,11) connects the [HeartGold gate](models/hgss/README.md#route-22) to exit 0 of the post.
- [Post](../maps/plans/route-22-gate.json), zone 749, block 1471. Exit south (8.14). Passage north 1 in 8.3 to [Route 23](../maps/plans/route-23.json), zone 750, passage 0 in (16.91). Return to (8.4).
- Original plans. The models and textures belong to the project catalogue. The characters take over the codes used at Silph and Saffron City stations. Blue uses sprite 202 and class 103. The guard uses sprite 72.

## Triggers

Dans [route22.lua](../mods/kanto/route22.lua), Blue approche en X 25, Z local 16 ou 17 (176 ou 177 dans la matrice). Après le premier duel, Blue contourne le joueur puis les arbres par le sud en Z local 22. Il poursuit sa marche jusqu’en X 37 sur la route de Jadielle. Après le second duel, il part à l’ouest jusqu’en X 13. Le délai de 540 ticks couvre le détour qui dépassait les 240 ticks par défaut. Une interruption déclenche un fondu de secours.

[Premier duel et sortie dans Eidos](../build-atlas/kanto-audit/sorties/route22.mp4) sur une copie de sauvegarde avec téléportation et Mewtwo niveau 100. [Dernier duel et départ vers l’ouest](../build-atlas/kanto-audit/sorties/route22-final.mp4) avec `beatGiovanniGym` activé sur la copie de test.

- After delivery of the parcel, before Brock, the victory lays `beatRoute22Early`. The player can ignore this detour. The possible donation of Poké Balls to the laboratory is part of [laboratory](route-22-early.md) and is not part of this scene.
- By `beatGiovanniGym`, the second duel takes precedence, even if the first one has been ignored. The victory poses `beatRoute22Final`. Remove the TM later does not reset anything.
- A defeat triggers the return to the care of [pewter_npcs.lua](../mods/kanto/pewter_npcs.lua). Indicators remain available for another attempt. Combat rewards follow the engine. No gift of object on the road.
- The saves without choice of starter require the initial choice. The personal name of the rival remains usable.
- At the post, the guard controls the native badge 0 in (8.8). Without Roche, the game blocks (8.7) and brings back the player in (8.9). The south journey remains free with the badge.

| Player Starter | After Pidgey 9 | After Roucarnage 47 and Rhinocorn 45 |
| --- | --- | --- |
| Bulbasaur | Charmander 8 | Noeun egg 45, Leviator 47, Alakazam 50, Dracaufeu 53 |
| Charmander | Squirrel 8 | Caninos 45, Noeuneuf 47, Alakazam 50, Tortank 53 |
| Squirtle | Bulbasaur 8 | Leviator 45, Caninos 47, Alakazam 50, Florizarre 53 |

## References and controls

- Local revisions according to [growth](walkthrough.md). In pokered, see `scripts/Route22.asm` (Route22DefaultScript, Route22Rival1AfterBattleScript, Route 22Rival2AfterBattlescript), `scripts/Route22Gate.asm` (Route 22GateGuardText) and `data/trainers/parties.asm` (Rival1Data and Rival2Data).
- English references in `text/Route22.asm` (_Route22RivalBeforeBattleText1/2, _Route22RavalAfterBattleText 1/2) and `text/Route22Gate.asm` (_Roue22GateGuardNoBoulderbadgeText, _Rote22GateGardGoRightAheadText). Original Lua dialogues. The internal messages of the battles remain those of the engine. In pokefirered, `data/maps/Route22/map.json` confirms the adjacent triggers.
- [Lua tests](../mods/kanto/tests/route22.lua) with the SDK and simulated fighting. Six compositions, defeat, reloading, recovery, two lines, closing after Brock, duel independence and post collision. The 40 Kanto test scripts pass.
- Kenon validates the complete file. The 222 old zone entries remain identical. Control in Eidos of the two directions of each connection, the two duels, the refusal, the passage and the rotation of the guard approached side.
- Captures in `build-atlas/vague10/route22/`. Temporary copies of the demonstration backup, prepared steps, departures by teleportation before the scenes. Selected Bulbasaur, Mewtwo level 100 with Psychic for wins, Magikarp level 2 with Explosion for defeat. Return to the 390 field of the test backup. The recovery after defeat is simulated in Lua. The wins filmed start from separate sessions.
- The integral also shows the refusal, the lateral conversation and the returns. The extract retains the two wins and the two controls. The upper screen is silent, one capture every eight images, normal speed.
