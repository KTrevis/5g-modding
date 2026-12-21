# Cramois'Île · Cinnabar Island

## Deux arrivées

- Depuis Bourg Palette, emprunter la Route 21 vers le sud avec Surf. `scripts/Route21.asm` gère les dresseurs du trajet. Cette approche ne suppose ni Force ni la traversée des [îles Écume](iles-ecume.md).
- Depuis la Route 20, rejoindre l'île par l'est. Dans les deux cas, `CinnabarIslandDefaultScript` dans `scripts/CinnabarIsland.asm` cherche `SECRET_KEY` dans le sac. Sans clé, le joueur recule d'une case devant l'arène. Voir `text/CinnabarIsland.asm` → [`_CinnabarIslandDoorIsLockedText`](cartes/CinnabarIsland.md#cinnabarislanddoorislockedtext).

## Manoir

1. Les statues commandent un état commun, `EVENT_MANSION_SWITCH_ON`. Les scripts `scripts/PokemonMansion1F.asm` et `scripts/PokemonMansion2F.asm` basculent les portes. Le retour sur la carte extérieure réinitialise cet état.
2. Dans `scripts/PokemonMansion3F.asm`, `PokemonMansion3FDefaultScript` distingue les chutes vers 1F et 2F. Utiliser la chute vers 1F pour rejoindre l'escalier du sous-sol. La Clé Secrète est un objet ramassable de `data/maps/objects/PokemonMansionB1F.asm`.
3. Les quatre journaux documentent la découverte de Mew et les expériences sur Mewtwo. Leur lecture reste facultative. Repères anglais dans `text/PokemonMansion2F.asm` → [`_PokemonMansion2FDiary1Text`](cartes/PokemonMansion2F.md#pokemonmansion2fdiary1text) et [`_PokemonMansion2FDiary2Text`](cartes/PokemonMansion2F.md#pokemonmansion2fdiary2text), `text/PokemonMansion3F.asm` → [`_PokemonMansion3FDiaryText`](cartes/PokemonMansion3F.md#pokemonmansion3fdiarytext), `text/PokemonMansionB1F.asm` → [`_PokemonMansionB1FDiaryText`](cartes/PokemonMansionB1F.md#pokemonmansionb1fdiarytext).

## Arène

- Les six questions de `engine/events/hidden_events/cinnabar_gym_quiz.asm` commandent chacune une porte. Une bonne réponse permet d'éviter le combat. Une mauvaise réponse désigne le dresseur à affronter. Dans `scripts/CinnabarGym.asm`, suivre `CinnabarGymOpenGateScript` après la victoire.
- Dans `data/trainers/parties.asm`, `BlaineData` aligne Caninos 42, Ponyta 40, Galopa 42 et Arcanin 47. Distinguer `EVENT_BEAT_BLAINE` et `EVENT_GOT_TM38`. Voir `text/CinnabarGym.asm` → [`_CinnabarGymBlaineReceivedVolcanoBadgeText`](cartes/CinnabarGym.md#cinnabargymblainereceivedvolcanobadgetext).
- Retourner à [Jadielle](jadielle.md) avec les sept premiers badges. Dans `scripts/ViridianCity.asm`, `ViridianCityCheckGymOpenScript` vérifie tous les badges sauf le Badge Terre avant de poser `EVENT_VIRIDIAN_GYM_OPEN`.

## Laboratoire facultatif

- Dans `engine/events/cinnabar_lab.asm`, `GiveFossilToCinnabarLab` traite le Fossile Dôme, le Fossile Nautile ou le Vieil Ambre. Ils correspondent respectivement à Kabuto, Amonita et Ptéra. Le dépôt valide `EVENT_GAVE_FOSSIL_TO_LAB` et `EVENT_LAB_STILL_REVIVING_FOSSIL`.
- Repasser par la carte extérieure de Cramois'Île efface l'attente. Dans `scripts/CinnabarLabFossilRoom.asm`, le chercheur remet le Pokémon au niveau 30. Le cycle se termine après un don réussi. Voir `text/CinnabarLabFossilRoom.asm` → [`_CinnabarLabFossilRoomScientist1FossilIsBackToLifeText`](cartes/CinnabarLabFossilRoom.md#cinnabarlabfossilroomscientist1fossilisbacktolifetext).
- Les échanges du laboratoire figurent dans `scripts/CinnabarLabTradeRoom.asm` et `scripts/CinnabarLabFossilRoom.asm`. La CT35 est indépendante du dépôt dans `scripts/CinnabarLabMetronomeRoom.asm`.

## Vague 9 · Intégration dans Noir

- [Route 21](../maps/plans/route-21.json) et [île](../maps/plans/cramois-ile.json) partagent la matrice 255 avec Bourg Palette. Les origines sont respectivement (32,288), (32,384) et (32,256). La Route 20 ouest (747) commence en (64,384). Les cases 13 à 16 du bord est de l’île donnent sur la mer.
- Pour ouvrir l’eau, déclarer `"surfable": true` dans le plan Kenon et utiliser `water`. Les autres plans gardent leur eau bloquée. Kenon écrit le terrain natif 0x3D avec les indicateurs 0x56. Le moteur gère la monture, le déplacement et le débarquement. Dans les zones 428 à 747, [field_moves.lua](../mods/kanto/field_moves.lua) filtre `move.known` pour Surf (57). Il faut une capacité connue, la CS03 (422) et le badge Âme (index 4). Aucune inscription Lua par rive. À Bourg Palette, longer le canal vers le sud en colonne locale 14.
- Les quatre pêcheurs répondent à une interaction. Les cinq nageurs peuvent aussi repérer le joueur. Les équipes suivent `data/trainers/parties.asm` (Fisher, Swimmer, CueBall) et les portées suivent `scripts/Route21.asm`. Le moteur utilise la ligne 434 pour le groupe des six Magicarpe. Les neuf victoires sont indépendantes.
- Les portes de 726, dans l’ordre des indices 0 à 4, mènent au Centre 727 (bloc natif 489), à la boutique 728, au laboratoire 729, au Manoir 735 et à l’arène 739. Le Centre conserve son accueil et ses soins natifs. La boutique propose quatre articles. Les trois escaliers du laboratoire desservent les échanges 730, les techniques 731 et la restauration 732.
- [island.lua](../mods/kanto/island.lua) retire un seul échantillon après confirmation. `islandFossil` vaut 1 pour le Dôme, 2 pour le Nautile et 3 pour le Vieil Ambre (objet natif 103). Seule une entrée en 726 active `islandReady`. Le don de niveau 30 peut rejoindre le PC. Si le stockage échoue, la remise reste disponible. L’obtention du Vieil Ambre au musée dépend du scénario d’Argenta.
- Selon `data/events/trades.asm`, Raichu donne Électrode (DORIS), Mimitoss donne Saquedeneu (CRINKLES) et Ponyta donne Otaria (SAILOR). Chaque échange passe par `mon:Trade` et devient définitif après succès. La CT35 de Kanto (Métronome, capacité 118) utilise la machine interne TM118 et le nouvel objet 657, dupliqué depuis 354. Les 28 espèces compatibles suivent les données 1G. Le don reste disponible si le sac est plein.
- Les plans et dialogues anglais sont originaux. Les silhouettes de bâtiments et les escaliers utilisent le catalogue 5G. La côte, les îlots et le mobilier diffèrent des repères 3G. Le bord ouest et le sud de l’île utilisent des rochers espacés pour rester dans la capacité de chargement du bloc 1376.

## Contrôles 5G

- [Tests Lua](../mods/kanto/tests/island.lua) pour les prérequis, refus, reprises, stockage, échanges uniques, CT35 et neuf combats. Les tests Kenon vérifient les origines, la continuité des passages et le maintien des collisions par défaut.
- Eidos a confirmé le refus sans badge, les deux sens de la Route 21, l’arrivée à l’est en 747, le combat à vue sur la monture, les soins, les achats, les escaliers et la validation du dépôt au retour sur l’île. Les essais de restitution utilisent des états préparés. Les captures sont dans `build-atlas/vague9/ile/`.
- Pour les autres lots, comparer le sous-sol à `data/maps/PokemonMansion_B1F/map.json` côté 3G. Tester les chutes et les deux états de chaque porte, une sortie sans clé, un quiz réussi puis raté, la reprise de la CT avec le sac libéré et deux dépôts successifs. Distinguer le retour dans le couloir du laboratoire d'une véritable sortie sur l'île.

## Fiches de référence 1G

[CinnabarGym](cartes/CinnabarGym.md) · [CinnabarIsland](cartes/CinnabarIsland.md) · [CinnabarLab](cartes/CinnabarLab.md) · [CinnabarLabFossilRoom](cartes/CinnabarLabFossilRoom.md) · [CinnabarLabMetronomeRoom](cartes/CinnabarLabMetronomeRoom.md) · [CinnabarLabTradeRoom](cartes/CinnabarLabTradeRoom.md) · [CinnabarMart](cartes/CinnabarMart.md) · [CinnabarPokecenter](cartes/CinnabarPokecenter.md) · [PokemonMansion1F](cartes/PokemonMansion1F.md) · [PokemonMansion2F](cartes/PokemonMansion2F.md) · [PokemonMansion3F](cartes/PokemonMansion3F.md) · [PokemonMansionB1F](cartes/PokemonMansionB1F.md) · [Route21](cartes/Route21.md)
