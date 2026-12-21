# Piste Cyclable · Routes 16 à 18

Le [parcours vers Parmanie](routes-12-18.md) gère les deux Ronflex. [La piste](../mods/kanto/cycling.lua) ne lit aucun des deux états de Ronflex. Le joueur peut rejoindre la maison de Vol avant le réveil de celui de la Route 16. Les coordonnées ci-dessous sont locales aux plans. Les origines en Z des zones 536, 539 et 542 sont 160, 224 et 352.

## Deux accès depuis Céladopole

- Au nord, le [plan de la Route 16](../maps/plans/route-16.json) ferme la brèche en (63, 41). Un arbre de Coupe remplace le panneau en (55, 41). Il faut la CS01, le Badge Cascade et un partenaire qui connaît Coupe. L’arbre reste coupé après sauvegarde, comme les autres raccourcis du mod.
- Le passage nord du poste 538 reste ouvert sans vélo. La maison 537 se trouve à l’ouest en (32, 35). La résidente remet la CS02 une fois. Le sac plein permet un nouvel essai. Le Badge Foudre modifie son explication, sans conditionner le don. Le [menu de Vol](capacites-terrain.md) propose les villes de Kanto déjà visitées.
- Au sud, le passage par (53, 43) dépend du Ronflex de cette route. Les contrôles des postes 538 et 543 vérifient la bicyclette dans le sac. Ils barrent toute la largeur du couloir à l’ouest du garde. Un joueur qui arrive de la piste peut toujours sortir vers l’est. Le contrôle se réarme derrière lui. Le module ne force ni la montée à vélo ni la descente automatique de la pente. Il ne maintient aucun état de déplacement au-delà des postes.
- Les fenêtres des étages 718 et 720 donnent les quatre points de vue des jumelles. Le garçon en 720 propose une seule fois un Excelangue nommé MARC contre un Flagadoss. Une annulation ou un refus de l’échange conserve le partenaire initial.

## Du sommet au poste sud

Les six dresseurs du sommet, les dix de la [Route 17](../maps/plans/route-17.json) et les trois Oiseleurs de [la Route 18](../maps/route-18.md) ont chacun leur état de victoire. Le regard et le dialogue lancent le même combat. Les équipes gardent les espèces et niveaux de Rouge. Les noms, textes anglais, capacités de combat et portées de vue sont adaptés. Les Oiseleurs utilisent un Topdresseur de Noir. Le poste sud emploie le policier 72.

| Objet caché | X | Z local sur la Route 17 |
| --- | ---: | ---: |
| Super Bonbon | 37 | 14 |
| Guérison | 27 | 45 |
| PP Plus | 42 | 72 |
| Rappel Max | 25 | 91 |
| Élixir Max | 30 | 121 |

À la fin de la voie ouest, tourner vers l’est autour de Z 120. Rejoindre la Route 18 par X 31. Suivre la chaussée vers l’ouest, puis descendre en X 14. Traverser le poste vers l’est et suivre Z 19 pour arriver à Parmanie.

## Références et vérifications

- Les scripts et objets des cartes [Route16](cartes/Route16.md), [Route17](cartes/Route17.md) et [Route18](cartes/Route18.md) donnent les groupes de dresseurs. Dans pokered, consulter les labels anglais `_Route16Biker1BattleText`, `_Route17Biker1BattleText` et `_Route18CooltrainerM1BattleText` de leurs fichiers `text/Route*.asm`. Les équipes figurent dans `data/trainers/parties.asm`, les trouvailles dans `data/events/hidden_events.asm`.
- Pour la CS02, voir `text/Route16FlyHouse.asm`, labels `_Route16FlyHouseBrunetteGirlReceivedHM02Text` et `_Route16FlyHouseBrunetteGirlHM02NoRoomText`. Les contrôles viennent de `scripts/Route16Gate1F.asm` et `scripts/Route18Gate1F.asm`, avec `_Route16Gate1FGuardNoPedestriansAllowedText` et `_Route18Gate1FGuardYouNeedABicycleText` dans les textes correspondants. Voir aussi `data/events/trades.asm` pour MARC.
- Lancer `lua mods/kanto/tests/cycling.lua` et `lua mods/kanto/tests/parcel.lua`. Les simulations couvrent les conditions de Coupe, la rotation de la résidente, les refus et les reprises, la sauvegarde, les deux sens des postes et les 19 combats.
- Dans Eidos, les prises partent de copies de sauvegarde positionnées par scène. Elles montrent la branche nord sans bicyclette, les deux contrôles, les objets, les combats et les raccords jusqu’à Parmanie. La longue descente utilise les états de victoire pour éviter de répéter les duels.
