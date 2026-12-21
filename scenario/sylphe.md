# Sylphe SARL · Les onze niveaux

Le [module de la Sylphe](../mods/kanto/silph.lua) gère les contrôles d’accès, les duels ordinaires, le personnel et les objets. Le [module du bureau](../mods/kanto/silph_office.lua) gère Blue, Lokhlass, Giovanni et le président. Le [scénario de Safrania](safrania.md) décrit les conditions de libération. Le rez-de-chaussée est le 1F et le dernier étage est le 11F.

## Traversée

- L’accueil se trouve en (8, 6) au 1F. Le plan de l’[ascenseur](../maps/plans/safrania-sylphe-ascenseur.json) utilise la numérotation française de 0 à 10. Les boutons 0 à 5 sont à gauche, de bas en haut. Les suivants sont à droite, de haut en bas. Les escaliers, les 17 paires de téléporteurs et les onze sorties de l’ascenseur reposent sur les passages natifs des plans.
- [5F](../maps/plans/safrania-sylphe-5.json) · Depuis la sortie de l’ascenseur (39, 3), descendre jusqu’à (39, 5), longer le couloir vers l’ouest jusqu’à (27, 5), puis descendre en (27, 21). La dalle (28, 20) reste sur la droite. Partir vers l’est, affronter le sbire en (32, 20) puis ramasser la Carte Magnétique en (40, 21). Aucune porte à ouvrir avant cette étape.
- [3F](../maps/plans/safrania-sylphe-3.json) · Depuis (38, 12), regarder vers l’ouest et utiliser la carte sur le contrôle (37, 12). Passer par (35, 14), puis marcher vers la gauche sur (30, 14). La dalle mène directement à l’aile ouest du 7F.
- [7F](../maps/plans/safrania-sylphe-7.json) · La salle du rival a deux dalles. La seconde, en (22, 8), mène au couloir ouest du 11F après la victoire sur Blue. Les trois portes de l’autre aile ne conduisent pas à cette salle.
- [11F](../maps/plans/safrania-sylphe-11.json) · Descendre dans le couloir ouest. Affronter le garde en (9, 17) puis passer à l’est sous la cloison. Présenter la carte en (12, 16) ou (13, 16) pour ouvrir le bureau. La victoire sur Giovanni appelle `liberate()` pour retirer les deux sbires de cet étage. Les autres ennemis restent absents aux entrées suivantes.

## Portes et sauvegarde

Les marqueurs de sécurité utilisent le cône de chantier fixe de Noir, code 181. Le moteur réserve les cases occupées par ces marqueurs. Ils remplacent visuellement les panneaux coulissants de la version de référence. Une seule interaction libère toute la largeur du contrôle. La carte ne se consomme pas. Le script vérifie l’objet 645 dans le sac, indépendamment du champ `gotCardKey`.

| Niveau | Contrôles dans l’ordre des champs | Personnel et objets |
| --- | --- | --- |
| 2F | (18–19, 8), (18–19, 15) | CT36 Destruction auprès de la technicienne |
| 3F | (26, 12), (37, 12) | Hyper Potion |
| 4F | (26–27, 16), (37–38, 11) | Total Soin, Rappel Max, Corde Sortie |
| 5F | (25, 9), (25, 18), (36, 13) | CT09 Bélier, Protéine, Carte Magnétique, Élixir caché en (30, 4) |
| 6F | (22, 15) | PV Plus, Précision + |
| 7F | (28–29, 8), (41–42, 7), (42–43, 13) | Calcium, CT03 Danse Lames, employé de l’aile ouest de retour après libération |
| 8F | (24, 10) | Renseignements sur les dalles et les soins |
| 9F | (14, 10), (24, 16), (33–34, 6), (33–34, 12) | Soins répétés en (16, 16), Potion Max cachée en (14, 15) |
| 10F | (19–20, 11) | CT26 Séisme, Super Bonbon, Carbone |
| 11F | (12–13, 16) | Bureau du président |

Les [champs du module](../mods/kanto/silph_fields.lua) conservent 20 ouvertures et 30 victoires indépendantes. Les objets ont chacun leur état, dont `gotCardKey` pour la septième capsule. Le sac plein permet de recommencer. Les sbires portent les uniformes HGSS fournis. Les scientifiques et le jongleur utilisent les couples sprite/classe de Noir 73/52 et 54/32. Le personnel emploie les sprites natifs 51, 52, 53 et 73.

## Sources et différences

- Révisions locales vérifiées dans la [progression](progression.md). Pour les niveaux de 1 à 11, voir `scripts/SilphCo<n>F.asm`, `text/SilphCo<n>F.asm` et `data/maps/objects/SilphCo<n>F.asm` de pokered. Les dialogues anglais du mod sont rédigés pour les scènes jouables. Les répliques de référence sont regroupées dans les [fiches de Safrania](safrania.md).
- [2F](cartes/SilphCo2F.md) · `SilphCo2TrainerHeaders`, `_SilphCo2FScientist1BattleText`, `_SilphCo2FRocket1BattleText` et `_SilphCo2FSilphWorkerFReceivedTM36Text`. [9F](cartes/SilphCo9F.md) · `SilphCo9FNurseText` et `_SilphCo9FNurseYouLookTiredText`. [11F](cartes/SilphCo11F.md) · `SilphCo11F_SetCardKeyDoorYScript`.
- Les équipes reprennent les espèces et niveaux de `data/trainers/parties.asm`, groupes Rocket 23 à 41, Scientist 2 à 11 et Juggler 1. Le mod choisit les capacités et talents. Les objets cachés reprennent les deux entrées de `data/events/hidden_events.asm`.
- Les emplacements viennent des plans du projet et de `data/maps/SilphCo_<n>F/map.json` dans pokefirered. Les cloisons, les meubles et les arrivées des téléporteurs imposent des décalages. La porte du 3F et celle du 11F sont nécessaires au parcours principal.

## Vérifications

- [Tests Lua](../mods/kanto/tests/silph.lua) · Défaite, reprise, 30 combats, retrait de la Team Rocket, 20 contrôles, persistance, sac plein, 14 capsules, deux objets cachés, don de la CT36 et soins répétés. Le test du colis passe aussi.
- Eidos · `build-atlas/vague7/sylphe/Sylphe.mp4` utilise une copie temporaire du profil avec Mewtwo niveau 90 et Psyko. La marche du 5F à la carte comprend le duel du couloir sans téléportation intermédiaire. Les autres séquences ont des points de départ séparés. Les contrôles sont filmés avec la carte préchargée, sauf le refus au 3F. Les scènes finales utilisent un état de libération. Les combats défilent à 250 images de jeu par seconde.
- Les essais vérifient l’ascenseur du 5F, le passage du 3F au 7F, chaque porte, le personnel, les duels et les objets. Le parcours continu des onze niveaux, chaque variante après libération, les défaites, les sacs pleins et les rechargements ne sont pas filmés.
