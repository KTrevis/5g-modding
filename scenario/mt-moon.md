# Roads 3 and 4 · Mt. Moon

## Approach

- Since [Pewter City](pewter.md), Route 3 leads to the western part of Route 4. The eight trainers of `data/maps/objects/Route3.asm` have their own states in `scripts/Route3.asm`. No global win counter controls access to the mountain.
- In `scripts/MtMoonPokecenter.asm`, the seller offers a level 5 Magikarp for 500. He does not debit the money and does not pose `EVENT_BOUGHT_MAGIKARP` that after the success of the gift. `text/MtMoonPokecenter.asm` → [`_MtMoonPokecenterMagikarpSalesmanIGotADealText`](maps/MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmanigotadealtext).
- **Controls** — Refuse, try with 499 then 500, test a full team and return after purchase. Detour remains optional.

## Choice of fossil

1. Follow the ladders of `data/maps/objects/MtMoon1F.asm`, `data/maps/objects/MtMoonB1F.asm` and `data/maps/objects/MtMoonB2F.asm`. Four members of Team Rocket are in the second basement. The fight for fossils has its own trigger.
2. In `scripts/MtMoonB2F.asm`, `MtMoonB2FDefaultScript` triggers the fight in (13:8). `data/trainers/parties.asm` → `SuperNerdData`, second team, Grimer, Voltorb and Koffing level 12. `EVENT_BEAT_MT_MOON_EXIT_SUPER_NERD`.
3. The player confirms a single fossil. The refusal or the Bag leaves the choice open. After the donation, place only `EVENT_GOT_DOME_FOSSIL` or `EVENT_GOT_HELIX_FOSSIL`. `MtMoonB2FSuperNerdTakesOtherFossilScript` remove the other copy. Keep the fossil chosen for the resurrection at Cinnabar Island.
4. Exit on Route 4 East about [Cerulean City](cerulean.md). `data/maps/objects/Route4.asm` is located Whirlwind's trainer and CT.

- **English** — `text/MtMoonB2F.asm` → [`_MtMoonB2FSuperNerdTheyreBothMineText`](maps/MtMoonB2F.md#mtmoonb2fsupernerdtheyrebothminetext), [`_MtMoonB2FDomeFossilYouWantText`](maps/MtMoonB2F.md#mtmoonb2fdomefossilyouwanttext), [`_MtMoonB2FHelixFossilYouWantText`](maps/MtMoonB2F.md#mtmoonb2fhelixfossilyouwanttext), [`_MtMoonB2FYouHaveNoRoomText`](maps/MtMoonB2F.md#mtmoonb2fyouhavenoroomtext).
- **Gen V** — Distinguish [Centre](../maps/plans/route-4-center.json) (453) from [sortie orientale](../maps/plans/route-4-east.json) (454) Check the trainer's travel on [Second basement](../maps/plans/mt-moon-b2f.json) for both choices, then reload the map and check that both fossils have disappeared.

## Adaptation of the Kanto mod

- [Scenes](../mods/kanto/moon.lua) and [persistent status](../mods/kanto/moon_fields.lua). Fighting takes over Red and Blue's species and levels. Capabilities and talents are chosen for Black. English dialogues are adapted. Each coach has his own win indicator. Each [combat sheet](shared-interactions.md#replies-during-fighting) contains the trainer's team and the loss line. The integration test runs Calvin and Robin and checks both teams and both wins.
- **Routes** — The eight drivers of Route 3 occupy area 451. The western part of Route 4 is in 452, its Centre in 453. The seller with blue apron in (4, 16) only collects the 500 after Magikarp arrives on the team or PC. Field `boughtMagikarp` prohibits a second purchase. On the eastern part (454), the trainer is in (104, 76) and TM04 Cyclone in (94, 78).
- **Galleries** — The seven trainers and the six objects on the ground floor (455) leave the ladders open. The first basement (456) connects the galleries. The four grunts on the second basement (457) use Team Rocket's two uniforms and portraits. The objects on the floor and duels have independent states.
- **Fossiles** — The researcher waits in (21, 21). The tile (22, 21), the two tiles in front of the fossils and direct interaction can trigger the duel. A victory records `beatMoonScientist`. Black's dark and clear stones (sprites 143 and 144) occupy the two tiles of the passage in (21, 19) and (22, 19). The successful donation of the Dome or Nautile inscribed `"Dome"` or `"Helix"` respectively in `moonFossil`. The researcher advances towards the other fossil, then takes it away. These two objects also disappear at the reloading. The laboratory of Cinnabar Island will have to control the object in the Bag before its restoration.
- **References** — See `scripts/Route3.asm`, `scripts/Route4.asm`, `scripts/MtMoon1F.asm` and `scripts/MtMoonB2F.asm` for trainers detection distances, then homonymous files of `text/` for variants `BattleText`, `EndBattleText` and `AfterBattleText`. Investments start from local plans and files `data/maps/<map>/map.json` of FireRed for `Route3`, `Route4`, `Route4_PokemonCenter_1F`, `MtMoon_1F` and `MtMoon_B2F`.

## Détection et musique de rencontre

- Sur la Route 3, Janice et Colton voient à trois cases. Greg regarde vers l’ouest pour éviter le rebord au sud. Sur la Route 4, Crissy regarde aussi vers l’ouest. Le moteur vérifie l’alignement, la hauteur et les obstacles.
- [Les thèmes de rencontre](../mods/kanto/encounter_music.lua) dépendent du sprite de terrain. Les PNJ natifs des arènes utilisent leur classe. La musique démarre au repérage. Le combat utilise sa propre piste. La musique précédente reprend sur la même carte, y compris après une approche interrompue.
- Eidos, copie de la sauvegarde de démonstration avec Mewtwo niveau 90, placement initial par téléportation et approche à pied. [Janice, HG_1113](../build-atlas/vision/route-3/janice.mp4) et [Colton, HG_1114](../build-atlas/vision/route-3/colton.mp4). Les vidéos conservent la durée du jeu à 10 images par seconde.

## Checks

- The [manager of fixed trainers](../mods/kanto/trainer.lua) uses local detection distances and distinguishes the defeat text from the following dialogue. The simulation also checks Colton's rotation side and his pose after the conversation.
- [Calvin and Robin in the same game](../build-atlas/vague-tech/dresseurs/kanto.mp4). Both trainers receive temporary maps 616 and 617. Their lines "Just one wasn't enough." and "You stayed awake!" appear during the fight. The two wins each bring 224 的. The capture without acceleration uses a copy of the demo, Mewtwo level 90 and a test placement before each duel.
- The [Previous capture of Calvin, Robin and Colton](../build-atlas/audit/calvin/route-3.mp4) shows the save operation with Black's shared plugs.
- The [Lua simulation](../mods/kanto/tests/moon.lua) checks the 21 wins, the recovery after defeat, the objects, the refusal to purchase, the balances of 499 and 500, the failure of the donation and the transfer to the PC. It tests the two choices of fossil with refusal, bag full and recharge.
- In Eidos, the teleportation tests confirmed the presence of the eight drivers of Route 3 from the middle of the journey, the walker, the seller and the two actors of Route 4 East. The Centre validated the purchase. The ground floor loaded its thirteen actors. In the second basement, the researcher's duel went to the victory. Two separate tests started after this victory to check the choice of the Dome and the Nautile. In each case, the two fossils disappear and the researcher stands in front of the remaining fossil.
- The continuous crossing from Pewter City, each line of sight, the branches of refusal or full inventory and the subsequent restoration of the fossil remains to be checked in the game.

### Eidos reward presentation

The seller shows Magikarp and its level after payment. The chosen fossil gets its own item fanfare before the scientist takes the other fossil.

[Magikarp](../build-atlas/kanto-rewards/magikarp/magikarp.mp4) · [Helix Fossil](../build-atlas/kanto-rewards/moon/moon.mp4) (temporary save, scene prerequisites set, normal speed)

## Gen I reference sheets

[MtMoon1F](maps/MtMoon1F.md) · [MtMoonB1F](maps/MtMoonB1F.md) · [MtMoonB2F](maps/MtMoonB2F.md) · [MtMoonPokecenter](maps/MtMoonPokecenter.md) · [Route3](maps/Route3.md) · [Route4](maps/Route4.md)
