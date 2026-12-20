# Objets du jeu

- Ne jamais modifier un objet existant, y compris son nom, sa description, son icône ou ses propriétés.
- Si une adaptation est nécessaire, dupliquer l’objet sous un nouvel identifiant libre. Appliquer les changements uniquement au duplicata.
- Vérifier que l’objet d’origine reste intact et que les scripts utilisent le nouvel identifiant.

# Dialogues

- Laisser le moteur gérer les retours à la ligne dans les dialogues Lua. Utiliser `\n` uniquement pour une coupure intentionnelle, jamais pour ajuster le texte à la largeur de la fenêtre.

# Sprites de Kanto

- Pour les personnages sur la carte et les portraits de combat, privilégier les ressources 4G et 5G. À défaut, chercher des créations de fans cohérentes avec la direction artistique DS.
- Réserver Rouge Feu et Vert Feuille au placement. Exclure les sprites 3G, même agrandis.
- Consulter [l’inventaire](scenario/sprites/README.md) et contrôler le rendu à l’échelle du jeu. Documenter l’auteur, la source et les conditions de réutilisation des créations de fans.
