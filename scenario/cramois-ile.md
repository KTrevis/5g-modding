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

## Contrôles 5G

Aucun plan dédié identifié dans `maps/plans/`. Comparer le sous-sol à `data/maps/PokemonMansion_B1F/map.json` côté 3G. Tester les chutes et les deux états de chaque porte, une sortie sans clé, un quiz réussi puis raté, la reprise de la CT avec le sac libéré et deux dépôts successifs. Distinguer le retour dans le couloir du laboratoire d'une véritable sortie sur l'île.

## Fiches de référence 1G

[CinnabarGym](cartes/CinnabarGym.md) · [CinnabarIsland](cartes/CinnabarIsland.md) · [CinnabarLab](cartes/CinnabarLab.md) · [CinnabarLabFossilRoom](cartes/CinnabarLabFossilRoom.md) · [CinnabarLabMetronomeRoom](cartes/CinnabarLabMetronomeRoom.md) · [CinnabarLabTradeRoom](cartes/CinnabarLabTradeRoom.md) · [CinnabarMart](cartes/CinnabarMart.md) · [CinnabarPokecenter](cartes/CinnabarPokecenter.md) · [PokemonMansion1F](cartes/PokemonMansion1F.md) · [PokemonMansion2F](cartes/PokemonMansion2F.md) · [PokemonMansion3F](cartes/PokemonMansion3F.md) · [PokemonMansionB1F](cartes/PokemonMansionB1F.md) · [Route21](cartes/Route21.md)
