# Route 2, Forêt de Jade et Argenta

## Depuis Jadielle

- Après le [passage nord](jadielle.md#passage-nord), suivre les deux portiques de `data/maps/objects/Route2.asm` vers la [Forêt de Jade](../maps/plans/foret-de-jade.json). Les boîtes de dialogue des portiques ne conditionnent pas la sortie.
- `scripts/ViridianForest.asm` et `data/maps/objects/ViridianForest.asm` décrivent trois chasseurs d'insectes. Leurs portées sont 4, 4 et 1 case. Chaque victoire a son état propre. Les objets visibles sont Antidote, Potion et Poké Ball. Voir `text/ViridianForest.asm` → [`_ViridianForestYoungster2BattleText`](cartes/ViridianForest.md#viridianforestyoungster2battletext).
- **Retour ultérieur** — L'assistant du passage est donne Flash à partir de dix espèces obtenues. Dans `scripts/Route2Gate.asm`, `Route2GateOaksAideText` pose `EVENT_GOT_HM05` après remise. Contrôler 9 puis 10 espèces, sac plein et retour par la Cave Taupiqueur. Cette récompense ne bloque pas la première visite.

- **Échange** — Dans `scripts/Route2TradeHouse.asm`, le garçon propose Mr. Mime contre Abra. Voir `data/events/trades.asm`.

## Éditer la Forêt de Jade

- Ouvrir la zone 442 dans [Kenon](../kenon/docs/lua-people.md). Les deux visiteurs et les trois Scouts sont dans [le module de la carte](../mods/kanto/kenon_npcs.lua). Les panneaux et les trois objets restent dans [le script de la forêt](../mods/kanto/forest.lua).
- Les deux visiteurs changent de direction sur place. Les Scouts conservent les positions, portées, équipes et textes déclarés pour la forêt. L’identifiant de chaque Scout sert à enregistrer sa victoire. Conserver cet identifiant en cas de déplacement.
- Le [test d’Argenta](../mods/kanto/tests/pewter.lua) contrôle les trois combats, le retour après une défaite, la persistance des victoires et la remise des objets.

## Arène et sortie est

1. Dans `scripts/PewterCity.asm`, `PewterCityCheckPlayerLeavingEastScript` intercepte le joueur sur quatre cases tant que `EVENT_BEAT_BROCK` manque. Un garçon le guide à l'arène. Voir `text/PewterCity.asm` → [`_PewterCityYoungsterYoureATrainerFollowMeText`](cartes/PewterCity.md#pewtercityyoungsteryoureatrainerfollowmetext).
2. Dans `scripts/PewterGym.asm`, le combat contre Pierre utilise `BrockData` de `data/trainers/parties.asm` avec Geodude 12 et Onix 14. Voir `text/PewterGym.asm` → [`_PewterGymBrockPreBattleText`](cartes/PewterGym.md#pewtergymbrockprebattletext).
3. La victoire désactive l'autre dresseur et ferme le [duel facultatif](route-22-debut.md). Dans le mod, seul le badge Roche retire le guide et ouvre la [Route 3](mont-selenite.md). Si le moteur refuse la remise, reparler à Pierre pour reprendre sans nouveau combat. La CT34 peut attendre une place dans le sac.
4. Le [test Lua](../mods/kanto/tests/pewter.lua) vérifie les deux cases bloquées après refus et rechargement, puis leur ouverture après remise. Les captures en écran unique partent de deux copies de la démo avec victoire préparée et badge absent. Le [guide](../build-atlas/vague-dette/scenes/guide.mp4) reconduit le joueur à l’arène. [Pierre approché de côté](../build-atlas/vague-dette/scenes/brock.mp4) lui remet le badge puis la CT34. Le combat ne figure pas dans ces prises muettes à vitesse réelle.

## Musée facultatif

- Dans `scripts/Museum1F.asm`, le billet coûte 50. Le retour en ville réinitialise `EVENT_BOUGHT_MUSEUM_TICKET`. L'entrée latérale permet d'obtenir séparément le Vieil Ambre pour le laboratoire de Cramois'Île. `EVENT_GOT_OLD_AMBER` dépend du succès du don.
- Voir `text/Museum1F.asm` → [`_Museum1FScientist2TakeThisToAPokemonLabText`](cartes/Museum1F.md#museum1fscientist2takethistoapokemonlabtext).
- **5G** — Le [plan local](../maps/README.md#argenta) distingue les deux entrées du musée (444) et l'arène (446). Vérifier que les deux lignes de sortie est sont protégées avant le badge, puis libres même si la CT manque.

Le [duel de Pierre](../mods/kanto/pewter.lua) utilise la ligne 11 pour son [bandeau VS](sprites/compat-combat.md) et la classe 104 pour son portrait de combat.

## Fiches de référence 1G

[Museum1F](cartes/Museum1F.md) · [Museum2F](cartes/Museum2F.md) · [PewterCity](cartes/PewterCity.md) · [PewterGym](cartes/PewterGym.md) · [PewterMart](cartes/PewterMart.md) · [PewterNidoranHouse](cartes/PewterNidoranHouse.md) · [PewterPokecenter](cartes/PewterPokecenter.md) · [PewterSpeechHouse](cartes/PewterSpeechHouse.md) · [Route2](cartes/Route2.md) · [Route2Gate](cartes/Route2Gate.md) · [Route2TradeHouse](cartes/Route2TradeHouse.md) · [ViridianForest](cartes/ViridianForest.md) · [ViridianForestNorthGate](cartes/ViridianForestNorthGate.md) · [ViridianForestSouthGate](cartes/ViridianForestSouthGate.md)
