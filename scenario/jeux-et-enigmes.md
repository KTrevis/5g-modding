# Carmin et les îles Sevii

## Arène de Carmin

Dans la zone 551, chercher le premier interrupteur dans les quinze poubelles. Essayer ensuite une poubelle voisine, sans diagonale. La caméra montre les deux barrières électriques du couloir. Chacun des deux interrupteurs désactive une barrière. Une erreur au deuxième choix remet les deux verrous sous tension et déclenche un nouveau tirage. Les mêmes positions peuvent ressortir.

Le premier tirage choisit une case parmi quinze. Le second choisit une des deux, trois ou quatre voisines. Les deux positions et le nombre de verrous ouverts restent dans la sauvegarde. Une ancienne partie arrêtée après le premier déclic conserve sa solution, centre puis droite. Le passage déjà ouvert reste accessible. Les modèles 199 et 200 de HeartGold et les collisions des trois cases de chaque rangée suivent l’état des verrous.

Références de Rouge Feu et Vert Feuille dans `src/field_specials.c`, fonction `SetVermilionTrashCans`, et `data/maps/VermilionCity_Gym/scripts.inc`, routine `VermilionCity_Gym_EventScript_InitTrashCans`.

## Clé Tanoby

Dans la zone 948, appuyer sur A devant un bloc. Activer Force une fois par visite avec le Badge Prisme et un Pokémon qui connaît la capacité. Chaque pression pousse le bloc d’une case dans la direction du joueur. Le joueur prend sa place. Une dalle occupée retient le bloc. La sortie reste libre.

Pour repartir de zéro, sortir sur l’Île 7 et rentrer. La sauvegarde dans la grotte conserve la position des sept blocs. Le séisme et le déblocage des rencontres de Zarbi dans les sept chambres nécessitent les sept dalles simultanément. Après le séisme, le puzzle reste résolu.

<details>
<summary>Solution vérifiée en 34 poussées</summary>

| Bloc initial (x, z) | Poussées |
| --- | --- |
| 15, 14 | 4 vers le haut |
| 14, 14 | 1 à droite, 2 en haut, 3 à droite |
| 16, 14 | 1 à gauche, 2 en haut, 3 à gauche |
| 16, 17 | 1 à gauche, 3 en haut, 2 à droite |
| 14, 17 | 1 à droite, 3 en haut, 2 à gauche |
| 14, 18 | 2 en haut, 1 à gauche |
| 16, 18 | 2 en haut, 1 à droite |

</details>

Les coordonnées reprennent celles de `data/maps/SevenIsland_SevaultCanyon_TanobyKey/map.json` avec un décalage de huit cases sur chaque axe. Voir aussi les routines `SwitchPressed` et `PuzzleSolvedShakeScreen` dans le fichier `scripts.inc` de la carte.

## Selphy

Après le sauvetage et le retour à sa résidence (855), Selphy demande une espèce déjà vue. Le script parcourt les espèces 1 à 649 dans un ordre aléatoire sans remise. Le service Lua `Mod.Game.SeenSpeciesName(id)` renvoie le nom localisé uniquement si le Pokédex contient déjà l’observation. Il ne modifie aucune donnée.

Présenter le Pokémon dans l’équipe avant l’expiration du délai de 250 pas. Un Œuf ne compte pas. La récompense est fixée au tirage de la demande. La Luxe Ball a 70 % de chances de sortir. Les six autres objets ont chacun 5 % de chances, Grande Perle, Perle, Poussière Étoile, Morceau d’Étoile, Pépite ou Super Bonbon. En cas de sac plein, le majordome garde le cadeau et le délai s’arrête. Les anciennes demandes conservent leur espèce et leur Luxe Ball.

Voir `src/field_specials.c`, fonctions `SampleResortGorgeousMon`, `SampleResortGorgeousReward` et `IncrementResortGorgeousStepCounter`. Le catalogue comprend aussi les espèces de quatrième et cinquième générations.

## Vérification

Depuis la racine, lancer séparément les tests avec `lua mods/kanto/tests/NOM.lua`. Les fichiers concernés sont `vermilion`, `sevii_ember`, `sevii_sapphire` et `sevii_lostelle`. Le test moteur `lua_objects` vérifie le passage du nom et l’absence de résultat pour une espèce inconnue.

### Captures Eidos

Les enregistrements proviennent de sessions cachées à un écran. Ils sont muets et à vitesse normale. Les profils de test démarrent sur place. Les déplacements et les commandes sont automatisés.

| Séquence | État de départ et résultat vérifié |
| --- | --- |
| [Carmin](../build-atlas/refonte/carmin/carmin.mp4) | Dresseurs battus, interrupteurs 8 et 9 imposés pour le test. Désactivation des deux barrières et ouverture du passage. |
| [Carmin, erreur](../build-atlas/refonte/carmin-reset/carmin-reset.mp4) | La solution de test est 8 puis 7. Le joueur choisit 8 puis 9. La première barrière se réactive. |
| [Tanoby](../build-atlas/refonte/tanoby/tanoby.mp4) | Badge et Force acquis. Le pilote de test marche jusqu’aux blocs et appelle leurs interactions. Les 34 poussées conduisent au séisme. |
| [Selphy](../build-atlas/refonte/selphy/selphy.mp4) | Sauvetage terminé. Le profil a vu Pikachu. Le test ajoute l’espèce demandée dans l’équipe puis vérifie la remise de la Luxe Ball. |
| [Salle de Jeu de l’Île 2](../build-atlas/refonte/corner/corner.mp4) | Retour après la livraison de la Météorite et la remise de la Pierre Lune. Le père de Lostelle répond quand on lui parle de côté. |
