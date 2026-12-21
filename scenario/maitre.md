# Salle du Maître

La couronne marque la position de Blue. Quatre cristaux bleus encadrent le duel. L’allée sud et la porte nord gardent leur axe. [Rouge Feu](../build-atlas/ligue/champion/map.png) · [Plan compilé](../build-atlas/ligue/champion/kenon.png) · [Vue Eidos](../build-atlas/ligue/champion/eidos.png)

[Trajet filmé](../build-atlas/ligue/blue/blue.mp4) sur une copie de la sauvegarde de démonstration. La prise commence à l’étape 6 après le duel, devant l’entrée sud de la zone 760. Elle montre l’escorte, la porte et l’arrivée au Panthéon. Les prises de la vague 11 ci-dessous précèdent ce changement de décor.

[Retour à la Ligue](ligue.md) · [Plan original](../maps/plans/maitre.json) · [Scène](../mods/kanto/maitre.lua) · [Test](../mods/kanto/tests/maitre.lua)

## Références

Révisions de la [progression](progression.md). Dans pokered, voir `scripts/ChampionsRoom.asm` de `ChampionsRoomPlayerEntersScript` à `ChampionsRoomCleanupScript`, `data/maps/objects/ChampionsRoom.asm` et `data/trainers/parties.asm` sous `Rival3Data`. Les repères de texte dans `text/ChampionsRoom.asm` sont `_ChampionsRoomRivalIntroText`, `_RivalDefeatedText`, `_RivalVictoryText`, `_ChampionsRoomRivalAfterBattleText`, `_ChampionsRoomOakCongratulatesPlayerText`, `_ChampionsRoomOakDisappointedWithRivalText` et `_ChampionsRoomOakComeWithMeText`. Les dialogues anglais du mod sont originaux. La carte de pokefirered `data/maps/PokemonLeague_ChampionsRoom/map.json` sert uniquement à situer l'entrée de Chen derrière le joueur.

## Parcours en 5G

- La zone 760 utilise le bloc 1560. Le passage sud (8,19) rejoint 759:1. La porte nord (8,3) rejoint 761:0. Le pivot du modèle 40985 en X 8,97 centre le battant animé sur la colonne 8.
- À l'étape 5, le joueur marche vers (8,10) face au rival en (8,9). La scène automatique garde les commandes jusqu'au changement de zone. Une entrée hors étapes 5 et 6 renvoie au hall. L'étape 6 reprend directement l'escorte.
- Blue réutilise la planche 202, la classe 103 et le bandeau fourni, ligne 591 à six places. Un nom personnalisé utilise la ligne 434 pour éviter le nom fixe de Blue. Le joueur conserve ses graphismes 5G.
- Le rival commence avec Roucarnage 61, Alakazam 59 et Rhinoféros 61. Les trois derniers sont aux niveaux 61, 63 et 65. Les capacités et talents sont adaptés à Noir.

| Premier partenaire du joueur | 61 | 63 | 65 |
| --- | --- | --- | --- |
| Bulbizarre | Noadkoko | Léviator | Dracaufeu |
| Salamèche | Arcanin | Noadkoko | Tortank |
| Carapuce | Léviator | Arcanin | Florizarre |

- Une défaite ou une égalité appelle `plateau.defeat()`. Le joueur revient soigné en 755, étape 0. Le titre permanent reste intact.
- La victoire passe à l'étape 6. Chen, sprite 203, entre par le sud, s'adresse au joueur puis au rival et conduit le joueur par la gauche jusqu'à la porte. Chen et le joueur ouvrent la porte successivement. Seul le [Panthéon](pantheon.md) attribue le titre.

## Vérifications

- Lua avec le moteur de quêtes du dépôt et des services de jeu simulés. Les trois choix couvrent la défaite, l'égalité, la victoire, la reprise Q1 aux étapes 5 et 6, le nom personnalisé et le refus à l'étape 4. Tests `maitre.lua`, `route22.lua` et `parcel.lua` réussis.
- Kenon a contrôlé et publié les plans sous verrou. Les matrices et origines préexistantes restent identiques. La salle compte 148 cases libres. Les avertissements globaux sur des cases inaccessibles persistent.
- Eidos sur copies de profil. Départ préparé en 759 après Peter, huit badges, choix Bulbizarre, Mewtwo 100 avec Dracochoc. Passage 759 → 760, bandeau Blue, victoire, entrée de Chen, orientations, deux ouvertures et arrivée en 761 vérifiés. Sauvegarde native réussie puis retour en 428 (44,261), titre acquis et étape 0 au rechargement. Les deux autres choix ont été contrôlés jusqu'au lancement du duel et aux six entrées de l'équipe, avec le nom Rudy pour Salamèche.
- Deuxième parcours préparé en 760 à l'étape 5, huit badges, titre déjà acquis, Magicarpe 2 avec Explosion. Défaite, hall 755, nouvelle inscription et arrivée en 756 à l'étape 1 avec titre intact. L'égalité et le rechargement en pleine salle sont simulés en Lua.
- Captures dans `build-atlas/vague11/maitre/`. Les MP4 montrent l'écran supérieur sans son, à vitesse réelle. L'intégrale de 207 s va de la salle de Peter à l'arrivée auprès de Chen. L'extrait de 99 s coupe les tours intermédiaires du combat. La défaite et la reprise durent 62 s. Le générique, la sauvegarde et les variantes supplémentaires ne figurent pas dans ces vidéos.
