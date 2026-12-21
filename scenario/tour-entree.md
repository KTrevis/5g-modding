# Lavanville · Accueil de la Tour et duel de Blue

Le [module Lua](../mods/kanto/tower_entry.lua) couvre les deux premiers niveaux de la [Tour Pokémon](lavanville.md). Les révisions locales de pokered et pokefirered correspondent aux [révisions de référence](progression.md). Les dialogues anglais sont adaptés au mod.

## Rez-de-chaussée et indice

- [Zone 502](../maps/plans/lavanville-tour-1.json) · L’hôtesse, les trois visiteurs et la médium ont chacun leur dialogue. Les cinq rôles viennent de `scripts/PokemonTower1F.asm`, `data/maps/objects/PokemonTower1F.asm` et [text/PokemonTower1F.asm](cartes/PokemonTower1F.md), labels `_PokemonTower1FReceptionistText`, `_PokemonTower1FMiddleAgedWomanText`, `_PokemonTower1FBaldingGuyText`, `_PokemonTower1FGirlText` et `_PokemonTower1FChannelerText`.
- [Zone 503](../maps/plans/lavanville-tour-2.json) · À proximité de l’escalier ouest, la médium explique l’utilité du Scope Sylphe. Voir [text/PokemonTower2F.asm](cartes/PokemonTower2F.md), label `_PokemonTower2FChannelerText`.
- Les placements adaptent `data/maps/PokemonTower_1F/map.json` et `data/maps/PokemonTower_2F/map.json` à la géométrie des plans. L’hôtesse se tient du côté accessible de la cloison. Les visiteurs restent sur place. Les codes natifs de Noir sont 80, 26, 25, 14 et 184. Blue conserve sa planche 202.

## Duel et sortie

- Voir `scripts/PokemonTower2F.asm`, labels `PokemonTower2FDefaultScript`, `PokemonTower2FDefeatedRivalScript`, `PokemonTower2FRivalExitsScript`, et `data/maps/objects/PokemonTower2F.asm`. Les échanges suivent les labels `_PokemonTower2FRivalWhatBringsYouHereText`, `_PokemonTower2FRivalDefeatedText` et `_PokemonTower2FRivalHowsYourDexText`. La défaite du joueur utilise la reprise native de Noir sans le texte `_PokemonTower2FRivalVictoryText`.
- Blue attend en (19, 9). Le joueur arrive de l’est en (20, 9) ou du sud en (19, 10). Il peut aussi engager la conversation. Le duel ne dépend ni du Scope ni d’un autre combat du rival.
- Les équipes suivent `data/trainers/parties.asm`, `Rival2Data`, groupes 4 à 6. Les capacités et talents sont choisis pour le mod. Les membres fixes sont Roucoups 25 et Kadabra 20, en première et quatrième positions.

| Choix du joueur | Deuxième · 23 | Troisième · 22 | Cinquième · 25 |
| --- | --- | --- | --- |
| Bulbizarre | Nœunœuf | Léviator | Reptincel |
| Salamèche | Caninos | Nœunœuf | Carabaffe |
| Carapuce | Léviator | Caninos | Herbizarre |

- Si le choix manque, le joueur le précise avant le combat. Le [module de duel](../mods/kanto/pewter_npcs.lua) utilise la classe 103 et la ligne 91 pour le bandeau de Blue. Le nom personnalisé conserve la ligne ordinaire 575.
- Une défaite permet une revanche. Seule la victoire enregistre `beatTowerRival`. Blue contourne le joueur en commençant par descendre si le joueur occupe la case est, ou par aller à droite si le joueur occupe la case sud. Il disparaît à l’entrée de l’escalier en (22, 12). Aucun objet remis.

## Vérification

- [Tests Lua](../mods/kanto/tests/tower_entry.lua) · Six dialogues, trois équipes, nom personnalisé, ancien état sans starter, défaite, revanche, deux sorties, sauvegarde et rechargement.
- Eidos · Les captures de `build-atlas/vague6/entree/Tour-entree.mp4` utilisent des copies temporaires du profil Noir et des téléportations de test. Elles montrent les visiteurs, l’indice, le bandeau et les cinq Pokémon de Blue, deux victoires avec Mewtwo 90, une défaite avec Magicarpe 1 et une visite avec le drapeau de victoire initialisé. Les combats sont accélérés. Le point de reprise natif de cette sauvegarde est la maison de Noir (390). La vidéo montre ensuite le transfert de secours au Centre de Lavanville (497). La traversée continue depuis Lavanville reste à vérifier.
