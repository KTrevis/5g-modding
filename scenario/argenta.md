# Route 2, Forêt de Jade et Argenta

## Depuis Jadielle

- Après le [passage nord](jadielle.md#passage-nord), suivre les deux portiques de `data/maps/objects/Route2.asm` vers la [Forêt de Jade](../maps/plans/foret-de-jade.json). Les boîtes de dialogue des portiques ne conditionnent pas la sortie.
- `scripts/ViridianForest.asm` et `data/maps/objects/ViridianForest.asm` décrivent trois chasseurs d'insectes. Leurs portées sont 4, 4 et 1 case. Chaque victoire a son état propre. Les objets visibles sont Antidote, Potion et Poké Ball. Voir `text/ViridianForest.asm` → [`_ViridianForestYoungster2BattleText`](cartes/ViridianForest.md#viridianforestyoungster2battletext).
- **Retour ultérieur** — L'assistant du passage est donne Flash à partir de dix espèces obtenues. Dans `scripts/Route2Gate.asm`, `Route2GateOaksAideText` pose `EVENT_GOT_HM05` après remise. Contrôler 9 puis 10 espèces, sac plein et retour par la Cave Taupiqueur. Cette récompense ne bloque pas la première visite.

- **Échange** — Dans `scripts/Route2TradeHouse.asm`, le garçon propose Mr. Mime contre Abra. Voir `data/events/trades.asm`.

## Arène et sortie est

1. Dans `scripts/PewterCity.asm`, `PewterCityCheckPlayerLeavingEastScript` intercepte le joueur sur quatre cases tant que `EVENT_BEAT_BROCK` manque. Un garçon le guide à l'arène. Voir `text/PewterCity.asm` → [`_PewterCityYoungsterYoureATrainerFollowMeText`](cartes/PewterCity.md#pewtercityyoungsteryoureatrainerfollowmetext).
2. Dans `scripts/PewterGym.asm`, le combat contre Pierre utilise `BrockData` de `data/trainers/parties.asm` avec Geodude 12 et Onix 14. Voir `text/PewterGym.asm` → [`_PewterGymBrockPreBattleText`](cartes/PewterGym.md#pewtergymbrockprebattletext).
3. La victoire accorde le badge, désactive l'autre dresseur, retire le guide et ferme le [duel facultatif](route-22-debut.md). Si le sac est plein, reparler à Pierre pour obtenir la CT34. `EVENT_GOT_TM34` est indépendant de l'ouverture de la [Route 3](mont-selenite.md).

## Musée facultatif

- Dans `scripts/Museum1F.asm`, le billet coûte 50. Le retour en ville réinitialise `EVENT_BOUGHT_MUSEUM_TICKET`. L'entrée latérale permet d'obtenir séparément le Vieil Ambre pour le laboratoire de Cramois'Île. `EVENT_GOT_OLD_AMBER` dépend du succès du don.
- Voir `text/Museum1F.asm` → [`_Museum1FScientist2TakeThisToAPokemonLabText`](cartes/Museum1F.md#museum1fscientist2takethistoapokemonlabtext).
- **5G** — Le [plan local](../maps/README.md#argenta) distingue les deux entrées du musée (444) et l'arène (446). Vérifier que les deux lignes de sortie est sont protégées avant le badge, puis libres même si la CT manque.

Le [duel de Pierre](../mods/kanto/pewter.lua) utilise la ligne 11 pour son [bandeau VS](sprites/compat-combat.md) et la classe 104 pour son portrait de combat.

## Fiches de référence 1G

[Museum1F](cartes/Museum1F.md) · [Museum2F](cartes/Museum2F.md) · [PewterCity](cartes/PewterCity.md) · [PewterGym](cartes/PewterGym.md) · [PewterMart](cartes/PewterMart.md) · [PewterNidoranHouse](cartes/PewterNidoranHouse.md) · [PewterPokecenter](cartes/PewterPokecenter.md) · [PewterSpeechHouse](cartes/PewterSpeechHouse.md) · [Route2](cartes/Route2.md) · [Route2Gate](cartes/Route2Gate.md) · [Route2TradeHouse](cartes/Route2TradeHouse.md) · [ViridianForest](cartes/ViridianForest.md) · [ViridianForestNorthGate](cartes/ViridianForestNorthGate.md) · [ViridianForestSouthGate](cartes/ViridianForestSouthGate.md)
