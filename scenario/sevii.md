# Les îles Sevii dans Kanto

[Parcours](walkthrough.md) · [Scénario fourni, scripts et placements](sevii-islands.md) · [Interactions](shared-interactions.md)

## Premier voyage

1. Battre Auguste à Cramois’Île. Léo propose de partir à la sortie de l’arène. Après un refus, le retrouver dans le Centre Pokémon.
2. Sur l’Île 1, Léo confie la Météorite au joueur. Ciléo remet le Tri-Passe et complète la Carte. Le ferry dessert les trois premières îles. Le stockage des trois Centres est coupé jusqu’à la première arrivée au port de l’Île 3.
3. Entrer dans la Salle de Jeu de l’Île 2. Le père de Lostelle demande de la retrouver. Sur l’Île 3, battre les quatre motards, puis chercher Lostelle au Bois Baies. Affronter Hypnomade.
4. De retour sur l’Île 2, reparler au père pour livrer la Météorite et recevoir la Pierre Lune. Rejoindre Léo au Centre Réseau de l’Île 1 pour rentrer à Cramois’Île. Pour revenir, prendre le ferry à Carmin sur Mer après le départ de l’Océane.

Léo fait le trajet à pied avec le joueur. À l’aller, il part de l’arène ou du Centre, traverse le quai jusqu’à la passerelle, embarque et débarque sur l’Île 1. Chaque quai fait partie de la carte de sa ville, on y marche sans chargement. Il ouvre la porte du Centre, entre le premier et rejoint Ciléo. Au retour, le parcours est inversé et il quitte le joueur à Cramois’Île. La [traversée](transports.md#traversée) est la seule transition entre Cramois’Île et l’Île 1.

- `seviiSailing` vaut 1 à l’aller et 2 au retour, du départ de Léo jusqu’au débarquement. `seviiArrival` et `seviiFarewell` couvrent la suite de chaque trajet. Après un chargement, la scène reprend sur la carte sauvegardée. Une partie enregistrée sur un ancien quai séparé reprend sur le quai de la ville.
- Un PNJ ajouté n’apparaît qu’après le fondu natif. L’écran reste noir jusqu’à la présence de Léo, puis s’éclaircit.
- Les téléportations de [`sevii_network.lua`](../mods/kanto/sevii_network.lua) servent uniquement de secours si le chemin est bloqué.
- [Aller](../build-atlas/frlg-fidelity/celio/aller-leo.mp4) · [Retour](../build-atlas/frlg-fidelity/celio/retour-leo.mp4) · [Embarquement à Carmin](../build-atlas/frlg-fidelity/celio/carmin/embarquement_carmin.mp4). Vitesse normale, profils de test.

## Relier Kanto à Hoenn

1. Terminer le voyage, entrer au Panthéon et présenter 60 espèces de Kanto capturées au Professeur Chen. Revenir avec le Pokédex National chez Ciléo.
2. Au Mont Braise, écouter le premier mot de passe, battre les deux sbires et utiliser Force. Remettre le Rubis à Ciléo pour échanger le Tri-Passe contre le Passe Prisme.
3. Sur l’Île 4, trouver Cascade et aider Olga dans la Grotte de Glace. Sur l’Île 6, utiliser Coupe au Trou Percé. Suivre les indications en braille. Le scientifique vole le Saphir et révèle le second mot de passe.
4. Sur l’Île 5, entrer dans l’Entrepôt Rocket, battre les administrateurs puis Gédéon. Rapporter le Saphir à Ciléo. Le garde libère la [Caverne Azurée](cerulean-cave.md). Olga quitte sa maison. Un légendaire itinérant peut apparaître dans les herbes de Kanto selon le premier partenaire. L’Île 7 reste facultative.

## Annexes

- **Île 1** — Éclate-Roc aux sources et Sulfura au sommet du Mont Braise. Une fuite permet une nouvelle rencontre en revenant. Un K.O. ou une capture retire Sulfura.
- **Îles 2 et 3** — capacités ultimes, rappel de capacités contre des champignons et Pépite du prospecteur après le Pokédex National.
- **Île 4** — deux pensionnaires et retrait d’Œuf. La pension utilise le registre natif partagé avec la Route 5. Choisir le pensionnaire à reprendre. Le couple indique la compatibilité des deux Pokémon. Récupérer l’Œuf ou confirmer son abandon avant un retrait.
- **Île 5** — Œuf de Togepi avec amitié maximale, Limonade au Mémorial, [Selphy](jeux-et-enigmes.md#selphy) dans la Grotte Perdue puis à sa résidence.
- **Île 6** — dresseurs et revanches à Forbuissons, record de taille de Scarhino.
- **Île 7** — [Tour Dresseurs](trainer-tower.md) et sept rochers de la [Clé Tanoby](jeux-et-enigmes.md#clé-tanoby). Les Zarbi apparaissent dans les chambres après la résolution du puzzle.

## Adaptations et sauvegardes

Les dialogues sont en anglais. Le voyage utilise les quais et les transitions des cartes de Noir. Le lien avec Hoenn est un événement du scénario sans échange réseau réel. Les sept Centres Pokémon conservent les services natifs de Noir. La Salle de Jeu de l’Île 2 accueille la quête de Lostelle et la livraison de la Météorite.

La poche Objets rares contient sept [objets de quête](../mods/kanto/sevii_items.lua). La Météorite (667) est remise au père de Lostelle. Ciléo reprend le Tri-Passe (668) et le Rubis (670) en échange du Passe Prisme (669). Il conserve le Saphir (671) après la réparation. La Carte reste la Carte de Kanto. Les pages des îles dépendent du scénario.

Les sept [icônes du Sac](../mods/kanto/eidos/tables/item_icons.txt) proviennent de l’archive `a/0/2/5` de Noir. Le Rubis et le Saphir partagent le dessin 464 avec les palettes 463 et 465. Le [test des icônes](../mods/kanto/tests/item_icons.lua) contrôle les correspondances des objets et des CT. La [capture du Sac](../build-atlas/refonte/bag-icons/bag-icons.mp4) utilise un profil de test réunissant les 19 objets hors CT, y compris ceux normalement échangés en cours de partie.

Après la connexion avec Hoenn, parler deux fois au [livreur](../mods/kanto/sevii_delivery.lua) à l’étage de l’un des sept Centres. Cette distribution locale donne le Ticketmystik (672) et le Ticketaurora (673). Présenter les billets au marin de la jetée est de Carmin sur Mer pour rejoindre le Roc Nombri et l’Île Aurore. Chaque billet est unique, même si on change de Centre.

Au premier chargement, les anciennes sauvegardes récupèrent les objets correspondant à l’étape atteinte. Si le sac est plein, libérer une place puis recharger. Les remises déjà effectuées ne sont pas annulées.

Avec le Badge Marais et Éclate-Roc, briser les rochers fissurés. Avec le Badge Prisme et Force, pousser les blocs. Les rochers ordinaires sont réinitialisés au changement de zone. La Clé Tanoby et le passage du Rubis ont leur propre progression.

Les étapes du [Centre Réseau](../mods/kanto/sevii_network.lua) sont séparées entre le voyage initial (seviiTrip) et la recherche des gemmes (seviiNetwork). Les anciens résultats de la patrouille conservent les bonus de revanche déjà gagnés. Ils ne valident pas le scénario des gemmes. Les anciennes quêtes de la patrouille, des paniers, des estampes et des relevés ne sont plus proposées.

Après la connexion, la Ligue propose des équipes renforcées. Les dresseurs de route atteignent le dernier palier de revanche. Voir le [Cherche VS et le légendaire itinérant](rematches.md).
