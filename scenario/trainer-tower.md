# Tour Dresseurs de l’Île 7

La réception du hall (956) lance le défi. Le panneau en (7, 10) affiche le meilleur temps et le lot de chaque parcours. La mention « Received » indique un lot déjà reçu. Le tableau utilise la fenêtre et les lignes du thème actif, avec les icônes du Sac.

| Parcours | Combats par étage | Lot |
|---|---|---|
| Simple | Un adversaire avec deux Pokémon | Améliorator |
| Double | Un duo avec un Pokémon chacun | Écaille Draco |
| K.O. | Trois adversaires à la suite | Peau Métal |
| Mixte | Format fixé par étage | Roche Royale |

Le départ soigne l’équipe. Le Double et le Mixte demandent deux Pokémon aptes au combat. Le niveau adverse suit le plus haut niveau de l’équipe, hors Œufs. Les combats ne donnent ni expérience ni argent.

Du 2F au 9F (zones 957 à 964), entrer sur le terrain par la gauche en (6, 11) déclenche le défi. Le joueur avance en (8, 11). L’arbitre au micro-casque garde le passage en (13, 11) et s’écarte après la dernière victoire de l’étage. L’escalier en (15, 7) mène à l’étage suivant. Le chrono remplace l’heure dans la barre du C-Gear pendant le défi. Le compteur à côté indique le nombre d’étages terminés sur huit.

Le chrono continue pendant les combats, les soins et les achats. La sauvegarde conserve les centièmes écoulés. Le chargement reprend à cette valeur. Les anciens records en secondes restent lisibles. Le temps plafonne à 59 min 59 s 99.

Parler au propriétaire sur le toit (965) arrête le chrono après huit victoires. Chaque parcours donne son lot une seule fois. Si le Sac est plein, reparler au propriétaire ou à la réception. Une défaite, un abandon ou une sortie de la tour interrompt le défi et conserve les records.

## Référence et contrôles

- Voir la [révision de pokefirered](walkthrough.md) et les fichiers `src/trainer_tower_sets.c`, `src/trainer_tower.c` et les scripts des cartes TrainerTower. Les quatre parcours intégrés sont dans `mods/kanto/sevii_courses.lua`. Les cartes e-Reader ne sont pas prises en charge.
- Les objets et talents utilisent les identifiants de Noir. Le moteur applique les règles de combat de la génération V. Les dialogues, portraits et écrans sont adaptés au mod.
- Lancer `lua mods/kanto/tests/sevii_tower.lua` à la racine pour vérifier les 32 étages, les 52 combats et les nouvelles tentatives, les records, les interruptions et les lots.

## Captures Eidos

Les sessions utilisent un seul écran, des profils de test et des commandes automatisées.

- [Terrain du 2F](../build-atlas/refonte/prototype-2f/apercu.mp4) avec la nouvelle arbitre.
- [Étages 3F à 9F](../build-atlas/refonte/etages/ascension.mp4) en Simple. Le montage conserve la vitesse du jeu et raccourcit les combats. Chaque étage démarre avec les victoires précédentes déjà enregistrées.

Les captures suivantes précèdent la refonte du terrain. Les vidéos sont muettes. Le moteur tourne en mode MAX. Les vidéos restituent 60 images de jeu par seconde avant échantillonnage. Le chrono mesure le temps réel de la session.

- [Tableau](../build-atlas/refonte/tour/board.mp4) avec deux records simulés, dont un lot déjà reçu.
- [Départ](../build-atlas/refonte/tour/enter.mp4) au hall, inscription en Simple, victoire au premier combat et accès au 3F. La [capture intégrale](../build-atlas/refonte/tour/enter-full.mp4) inclut aussi le début de la rencontre suivante.
- [Dernier étage](../build-atlas/refonte/tour/final.mp4) avec sept victoires simulées et un chrono lancé sur place. Victoire, montée au toit, inscription du temps et remise de l’Améliorator.
- [Ascenseur](../build-atlas/refonte/lift-tower/lift-tower.mp4) du toit au hall.

Les vidéos ne couvrent pas les huit étages d’une traite. Les parcours Double, K.O. et Mixte et le rechargement sont vérifiés dans la suite Lua.
