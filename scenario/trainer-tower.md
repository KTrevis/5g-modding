# Tour Dresseurs de l’Île 7

La réception du hall (956) lance le défi. Le panneau en (7, 10) affiche les quatre parcours, les records, les objets de première victoire et les temps à battre pour le Super Bonbon. Chaque coche indique une récompense déjà obtenue. Rejouer permet de gagner un bonus encore disponible et d’améliorer son record.

| Parcours | Combats par étage | Lot de fin | Super Bonbon si le temps est inférieur à |
|---|---|---|---|
| Simple | Un adversaire avec deux Pokémon | Améliorator | 15:00.00 |
| Double | Un duo avec un Pokémon chacun | Écaille Draco | 12:00.00 |
| K.O. | Trois adversaires à la suite | Peau Métal | 35:00.00 |
| Mixte | Format fixé par étage | Roche Royale | 20:00.00 |

Après le choix du parcours, une fiche affiche les deux objets et leurs conditions. « Claimed » remplace le nom de chaque lot obtenu. Le titre passe de « One-time rewards » à « 1 reward left » si seul le lot de fin a été reçu. Une fois les deux lots obtenus, « All rewards claimed » indique que les tentatives suivantes servent uniquement à améliorer le record. Le joueur peut ensuite démarrer ou revenir en arrière.

Le départ soigne l’équipe. Le Double et le Mixte demandent deux Pokémon aptes au combat. Le niveau adverse suit le plus haut niveau de l’équipe, hors Œufs. Les combats ne donnent ni expérience ni argent.

Du 2F au 9F (zones 957 à 964), entrer sur le terrain par la gauche en (6, 11) déclenche le défi. Le joueur avance en (8, 11). L’arbitre au micro-casque garde le passage en (13, 11) et s’écarte après la dernière victoire de l’étage. L’escalier en (15, 7) mène à l’étage suivant. Le chrono remplace l’heure dans la barre du C-Gear pendant le défi. Le compteur à côté indique le nombre d’étages terminés sur huit.

Le chrono et le compteur restent visibles en combat. Le temps continue de défiler pendant les combats, les soins et les achats. La sauvegarde conserve les centièmes écoulés. Le chargement reprend à cette valeur. Les anciens records en secondes restent lisibles. Le temps plafonne à 59 min 59 s 99.

Parler au propriétaire sur le toit (965) arrête le chrono après huit victoires. Terminer le parcours suffit pour obtenir son lot. Battre le temps cible donne aussi un Super Bonbon (objet de base 50). À égalité exacte, seul le lot de fin est acquis. Les deux récompenses sont uniques par parcours et peuvent être obtenues sur des tentatives différentes. Si le Sac est plein, reparler au propriétaire ou à la réception pour récupérer ce qui manque. Une défaite, un abandon ou une sortie de la tour interrompt le défi et conserve les records.

## Référence et contrôles

- Voir la [révision de pokefirered](walkthrough.md) et les fichiers `src/trainer_tower_sets.c`, `src/trainer_tower.c` et les scripts des cartes TrainerTower. Les quatre parcours intégrés sont dans `mods/kanto/sevii_courses.lua`. Les cartes e-Reader ne sont pas prises en charge.
- Les objets et talents utilisent les identifiants de Noir. Le moteur applique les règles de combat de la génération V. Les dialogues, portraits et écrans sont adaptés au mod.
- Lancer `lua mods/kanto/tests/sevii_tower.lua` à la racine pour vérifier les 32 étages, les 52 combats et les nouvelles tentatives, les records, les interruptions et les lots.

## Captures Eidos

Les sessions utilisent un seul écran, des profils de test et des commandes automatisées.

Les prises du bonus de temps sont à 60 i/s et sans son.

- [Inscription en Simple](../build-atlas/tour-uniforme/recompenses/enter.mp4) avec la fiche des deux récompenses. Deux sauvegardes de test illustrent la [tentative après un premier lot](../build-atlas/tour-uniforme/recompenses/remaining.mp4) et la [tentative après les deux lots](../build-atlas/tour-uniforme/recompenses/claimed.mp4).
- [Tableau](../build-atlas/tour-uniforme/recompenses/board.mp4) avec deux records préparés.
- [Remise des deux récompenses](../build-atlas/tour-uniforme/recompenses/roof.mp4) avec huit étages validés et 13 min 20 s déjà écoulées au lancement du chrono de test.


- [Terrain du 2F](../build-atlas/refonte/prototype-2f/apercu.mp4) avec la nouvelle arbitre.
- [Étages 3F à 9F](../build-atlas/refonte/etages/ascension.mp4) en Simple. Le montage conserve la vitesse du jeu et raccourcit les combats. Chaque étage démarre avec les victoires précédentes déjà enregistrées.

Les captures suivantes précèdent la refonte du terrain et le bonus de temps. Les vidéos sont muettes. Le moteur tourne en mode MAX. Les vidéos restituent 60 images de jeu par seconde avant échantillonnage. Le chrono mesure le temps réel de la session.

- [Tableau](../build-atlas/refonte/tour/board.mp4) avec deux records simulés, dont un lot déjà reçu.
- [Départ](../build-atlas/refonte/tour/enter.mp4) au hall, inscription en Simple, victoire au premier combat et accès au 3F. La [capture intégrale](../build-atlas/refonte/tour/enter-full.mp4) inclut aussi le début de la rencontre suivante.
- [Dernier étage](../build-atlas/refonte/tour/final.mp4) avec sept victoires simulées et un chrono lancé sur place. Victoire, montée au toit, inscription du temps et remise de l’Améliorator.
- [Ascenseur](../build-atlas/refonte/lift-tower/lift-tower.mp4) du toit au hall.

Les vidéos ne couvrent pas les huit étages d’une traite. Les parcours Double, K.O. et Mixte et le rechargement sont vérifiés dans la suite Lua.
