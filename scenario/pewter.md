# Route 2, Viridian Forest and Pewter City

## From Viridian City

- After [north passageway](viridian.md#north-passage), follow the two doors from `data/maps/objects/Route2.asm` to [Viridian Forest](../maps/plans/viridian-forest.json). Talking to the gate NPCs is optional.
- `scripts/ViridianForest.asm` and `data/maps/objects/ViridianForest.asm` describe three Bug Catchers. Their detection distances are 4, 4 and 1 tile. Each victory has its own state. The visible objects are Antidote, Potion and Poké Ball. See `text/ViridianForest.asm` → [`_ViridianForestYoungster2BattleText`](maps/ViridianForest.md#viridianforestyoungster2battletext).
- **Subsequent return** — Oak's aide in the east gate gives Flash after the player obtains ten species. In `scripts/Route2Gate.asm`, `Route2GateOaksAideText` sets `EVENT_GOT_HM05` after distribution. Control 9 then 10 species, bag full and return by the Diglett's Cave. This reward does not block the first visit.

- **Trade** — In `scripts/Route2TradeHouse.asm`, the boy proposes Mr. Mime against Abra. See `data/events/trades.asm`.

## Edit Viridian Forest

- Open field 442 in [Kenon](../kenon/docs/lua-people.md). Both visitors and the three Bug Catchers are in [the module of the map](../mods/kanto/kenon_npcs.lua). The signs and the three objects remain in [the script of the forest](../mods/kanto/forest.lua).
- The two visitors change direction on site. Bug Catchers keep the positions, detection distances, teams and texts declared for the forest. The identifier of each Bug Catcher is used to record their victory. Keep this identifier in case of travel.
- The [Pewter City test](../mods/kanto/tests/pewter.lua) controls the three battles, the return after a defeat, the persistence of victories and the distribution of objects.

## Red devant la porte nord

Cette scène du mod complète les trois Scouts de `scripts/ViridianForest.asm`. Avant la victoire contre Pierre, la porte nord reste vide jusqu’à ce que le joueur atteigne (9, 24) ou (10, 24). Red surgit alors du seuil en (10, 22) et rejoint le joueur. Il montre son Badge Roche avant de proposer un duel. Cette animation ne donne aucun badge au joueur. Le panneau occupe la troisième voie. En cas de refus, Red reprend sa place et laisse passer le joueur sans relancer la scène. On peut lui reparler ou revenir dans la forêt.

Red ne soigne pas l’équipe. Il envoie Roucool 7, le troisième starter du [laboratoire](pallet-town.md) au niveau 8, Pikachu 9 et Papilusion 10. L’IA choisit l’ordre après Roucool. La fiche de dresseur `a/0/9/2/491` conserve le VS, utilise le masque IA 7 et retire les deux Hyper Potions. Les répliques 1250 à 1252 de la banque 189 remplacent celles de Bianca.

Après une victoire du joueur, Red rejoint la porte. Une défaite ou une égalité entraîne le retour normal au dernier point de soin. Dans les trois cas, `foughtRedForest` empêche de rejouer le duel. Le [test de la forêt](../mods/kanto/tests/pewter.lua) contrôle le refus, les trois starters, l’absence de soins, les deux chemins, les changements de musique et le rechargement.

## Gym and oriental exit

1. In `scripts/PewterCity.asm`, `PewterCityCheckPlayerLeavingEastScript` intercept the player on four tiles as long as `EVENT_BEAT_BROCK` A boy guides him to the gym. `text/PewterCity.asm` → [`_PewterCityYoungsterYoureATrainerFollowMeText`](maps/PewterCity.md#pewtercityyoungsteryoureatrainerfollowmetext).
2. In `scripts/PewterGym.asm`, the fight against Brock uses `BrockData` of `data/trainers/parties.asm` with Geodude 12 and Onix 14. `text/PewterGym.asm` → [`_PewterGymBrockPreBattleText`](maps/PewterGym.md#pewtergymbrockprebattletext).
3. The win disables the other coach and closes the [optional duel](route-22-early.md). In the mod, only the Boulder Badge removes the guide and opens the [Route 3](mt-moon.md). If the engine cannot award the item, talk to Brock again to resume without another fight. The TM34 can wait for a place in the Bag.
4. The [Lua test](../mods/kanto/tests/pewter.lua) checks the two tiles blocked after refusal and reloading, then their opening after distribution. The single screen captures start from two copies of the demo with prepared victory and missing badge. The [guide](../build-atlas/vague-dette/scenes/guide.mp4) takes the player back to the gym. [Brock approached side](../build-atlas/vague-dette/scenes/brock.mp4) gives him the badge and then the TM34. The fight is not included in these silent catch at real speed.

## Optional museum

- In `scripts/Museum1F.asm`, the ticket costs 50. Returning to town resets `EVENT_BOUGHT_MUSEUM_TICKET`. The side entrance allows you to obtain the Old Amber separately for the Cinnabar Island laboratory. `EVENT_GOT_OLD_AMBER` depends on the success of the donation.
- See `text/Museum1F.asm` → [`_Museum1FScientist2TakeThisToAPokemonLabText`](maps/Museum1F.md#museum1fscientist2takethistoapokemonlabtext).
- **Gen V** — The [Local plan](../maps/README.md#pewter-city) distinguishes the two entrances to the museum (444) and the Gym (446). Check that the two oriental exit lines are protected before the badge, then free even if the TM is missing.

[Brock's duel](../mods/kanto/pewter.lua) uses line 11 for its [VS banner](sprites/compat-battle.md) and class 104 for its combat portrait.

## Gen I reference sheets

[Museum1F](maps/Museum1F.md) · [Museum2F](maps/Museum2F.md) · [PewterCity](maps/PewterCity.md) · [PewterGym](maps/PewterGym.md) · [PewterMart](maps/PewterMart.md) · [PewterNidoranHouse](maps/PewterNidoranHouse.md) · [PewterPokecenter](maps/PewterPokecenter.md) · [PewterSpeechHouse](maps/PewterSpeechHouse.md) · [Route2](maps/Route2.md) · [Route2Gate](maps/Route2Gate.md) · [Route2TradeHouse](maps/Route2TradeHouse.md) · [ViridianForest](maps/ViridianForest.md) · [ViridianForestNorthGate](maps/ViridianForestNorthGate.md) · [ViridianForestSouthGate](maps/ViridianForestSouthGate.md)
