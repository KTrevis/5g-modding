# Cherche VS et légendaires itinérants

[Parcours](walkthrough.md) · [Îles Sevii](sevii.md)

## Obtenir et utiliser le Cherche VS

1. Au Centre Pokémon de Carmin sur Mer, parler à la dresseuse à gauche de l’entrée. Accepter le Cherche VS. Une ancienne sauvegarde qui a déjà reçu le cadeau récupère l’objet rare 674 au chargement si le Sac a de la place.
2. Sur une route, ouvrir le Sac, choisir **Key Items → VS Seeker → Use**, puis revenir sur le terrain. Le signal porte à sept cases sur chaque côté et cinq cases devant et derrière.
3. Chaque dresseur déjà battu dans ce périmètre a 70 % de chances de répondre. Les volontaires se tournent vers le joueur et affichent le point d’exclamation du jeu. Le message indique leurs noms. Parler à chacun avant de quitter la zone ou de faire 100 pas. Une victoire consomme cette invitation. Elle ne donne pas une seconde fois les cadeaux uniques.
4. Si le signal atteint au moins un dresseur, marcher 100 pas pour recharger l’objet, même en cas de refus. Sans cible, le Cherche VS conserve sa charge.

Le Cherche VS de la campagne conserve son identifiant 674. Il utilise les ressources 441 et 442 de Pokémon Noir, celles de l’objet 443. La [table de HeartGold](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/src/item.c#L578-L582) répertorie aussi cette icône. Dans [HeartGold et SoulSilver](https://bulbapedia.bulbagarden.net/wiki/Rematch), les revanches se demandent par téléphone avec le Pokématos.

Les [équipes](../mods/kanto/rematch_teams.lua) suivent les dresseurs de cette campagne. Les niveaux minimaux sont 20 à Carmin, 28 après la visite de Céladopole, 36 après celle de Parmanie, 50 après la Ligue et 60 après la connexion avec Hoenn. Les Pokémon peuvent évoluer, apprendre de nouvelles attaques et recevoir un équipier supplémentaire.

## Trouver les trois légendaires

Rapporter le Saphir à Ciléo. Raikou, Entei et Suicune parcourent alors Kanto au niveau 50, quel que soit le premier partenaire. Leurs icônes indiquent leur route actuelle sur la carte de Kanto. Le trait blanc relie chaque icône à sa route. Une capture ou un K.O. retire cette icône.

Chaque [légendaire](../mods/kanto/sevii_roamer.lua) se déplace indépendamment entre les routes 1 à 25 aux changements de zone extérieure. Une fois sur seize, il change de secteur. Dans les hautes herbes ou en utilisant Surf sur une route occupée, une rencontre simple sur quatre fait apparaître un légendaire. Si plusieurs partagent la route, chacun a la même chance d’être choisi.

Après une fuite, seul le légendaire rencontré change de route. Il conserve son identité, sa nature, ses IV, ses PV et son statut après sauvegarde. Une capture ou un K.O. termine sa traque. Les anciennes sauvegardes conservent la progression du premier légendaire et débloquent les deux autres.

## Vérification

Depuis la racine, exécuter `lua mods/kanto/tests/rematches.lua` et `lua mods/kanto/tests/sevii_roamer.lua`. Les références de comportement sont `src/vs_seeker.c` et `src/roamer.c` de la [révision de référence](walkthrough.md).


[Remise du Cherche VS](../build-atlas/refonte/vs-gift/vs-gift.mp4) et [utilisation sur la Route 6](../build-atlas/refonte/vs-rematch/vs-rematch.mp4) dans Eidos. La capture de la revanche utilise un profil avec les badges, le Cherche VS chargé et Finn déjà battu. Le test force sa réponse positive et automatise le combat. Les captures sont muettes et à vitesse normale.
