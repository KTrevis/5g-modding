# Objets du jeu

- Ne jamais modifier un objet existant, y compris son nom, sa description, son icône ou ses propriétés.
- Si une adaptation est nécessaire, dupliquer l’objet sous un nouvel identifiant libre. Appliquer les changements uniquement au duplicata.
- Vérifier que l’objet d’origine reste intact et que les scripts utilisent le nouvel identifiant.

# Dialogues

- Laisser le moteur gérer les retours à la ligne dans les dialogues Lua. Utiliser `\n` uniquement pour une coupure intentionnelle, jamais pour ajuster le texte à la largeur de la fenêtre.
- Pour un dialogue direct avec un PNJ de Kanto, utiliser `actors.place` pour un personnage ajouté et `actors.onTalk` pour un PNJ natif. Ces fonctions orientent le personnage vers le joueur et rétablissent sa pose après le dialogue. Garder les déplacements et les orientations des scènes automatiques dans leur script.
- Vérifier le dialogue en abordant le PNJ de côté ou de dos. Réserver les interactions sans rotation aux décors et aux objets fixes.

# Sprites de Kanto

- Chercher d’abord les PNJ et les portraits dans la [bibliothèque HGSS fournie](scenario/sprites/hgss/README.md). Les numéros du catalogue de terrain sont propres à la planche. Vérifier le code de sprite disponible dans Noir avant l’intégration.
- Conserver les sprites natifs 5G du joueur contrôlé, y compris les animations de déplacement et les vues de combat. Ne pas les remplacer par Red ou par une création de fan.
- Pour les PNJ sur la carte et les portraits de combat, privilégier les ressources 4G et 5G. À défaut, chercher des créations de fans cohérentes avec la direction artistique DS.
- Comparer chaque candidat de terrain aux PNJ natifs de Noir avant de le retenir. Vérifier la perspective, le rapport tête/corps, les contours, les ombres et la taille à l’écran. Exclure les personnages pixel art génériques qui s’écartent du style DS.
- Réserver Rouge Feu et Vert Feuille au placement. Exclure les sprites 3G, même agrandis.
- Consulter [l’inventaire](scenario/sprites/README.md) et contrôler le rendu à l’échelle du jeu. Documenter l’auteur, la source et les conditions de réutilisation des créations de fans.

# Tests dans Eidos

- Effectuer tous les tests en jeu et toutes les captures en mode écran unique (`--window --layout one`). Appliquer aussi cette règle aux missions déléguées.
- Réserver le double écran aux demandes explicites de l’utilisateur.

# Vidéos des scénarios de Kanto

- Limiter le montage principal de chaque vague à 30 minutes. Privilégier les scènes qui font avancer l’histoire, les récompenses et les combats importants. Couper les duels répétitifs et les variantes de test avant d’accélérer les dialogues.
- Conserver les captures intégrales des missions à part pour les vérifications.
- Inclure cette consigne dans chaque mission déléguée qui crée ou corrige une scène. Chaque agent doit filmer son travail dans Eidos avant de terminer sa mission.
- Enregistrer la version finale de chaque scène, du déclenchement au résultat visible. Montrer les déplacements, les dialogues et, selon la scène, les combats et les récompenses.
- Enregistrer le MP4 dans `build-atlas/<vague>/<mission>/`, dans un dossier propre à la mission. Vérifier la lecture et fournir un lien vers la vidéo dans le compte rendu.
- Signaler les passages accélérés, les états de test utilisés et les scènes non filmées. Si la capture échoue, préciser le blocage.
