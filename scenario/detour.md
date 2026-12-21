# Détour par les Routes 11 et 2

Cette adaptation de la [fiche de la Grotte](grotte.md) utilise les cartes et les objets natifs déjà disponibles. Les noms et les dialogues des dix dresseurs sont propres au mod. Les équipes et les portées suivent la [fiche Route 11](cartes/Route11.md). Les lignes de vue sont horizontales sur les chemins du plan 5G.

## Parcours

- Depuis Carmin, prendre la Route 11 vers l’est. Chaque victoire valide une seule rencontre. Une défaite laisse le dresseur disponible.
- Au poste, aborder l’escalier par la gauche. À l’étage, consulter les deux jumelles. La vue de la Route 12 dépend du booléen `clearedRoute12Snorlax`. Le scénario de la Route 12 devra le passer à vrai après la libération du passage.
- À cet étage, échanger Nidorino contre TERRY, une Nidorina. À 30 espèces obtenues, demander le Cherch’Objet à l’assistant. Une Corde Sortie est cachée à l’ouest du poste en (226, 271).
- Revenir à la Cave Taupiqueur. Prendre les échelles par la gauche et suivre la galerie vers le nord-ouest. Aucun duel scénarisé ne s’y déclenche.
- Depuis la grotte, contourner la maison par l’est. Utiliser Coupe sur l’arbuste devant la porte. Il utilise le sprite natif 108 de Noir, comme sur la Route 9. Cette carte ne possède pas de poste distinct pour la Route 2. La maison accueille donc l’assistant et le garçon qui échange Abra contre MARCEL, un M. Mime.
- Après 10 espèces obtenues, demander Flash. Pour rejoindre le sud, franchir la clôture en (53, 106). Récupérer le PV Plus et la Pierre Lune le long du chemin à l’est.

## Sauvegarde et vérification

Les assistants lisent les indicateurs permanents de capture des espèces 1 à 151. Ils acceptent les espèces sorties de l’équipe. Le refus, un Pokédex illisible et un échec d’ajout au sac permettent de réessayer. Un exemplaire déjà présent valide la récompense sans créer de doublon.

| Seuil | Objet natif | Identifiant | Champ |
| --- | --- | --- | --- |
| 10 | CT70 Flash | 397 | `gotFlash` |
| 30 | Cherch’Objet | 471 | `gotItemfinder` |

Lancer `lua mods/kanto/tests/detour.lua` depuis la racine. Le test utilise le SDK de quêtes et simule le jeu pour vérifier les seuils, le refus, le sac plein, les échanges, Coupe, les jumelles, les objets, les combats et la persistance après rechargement.

La vidéo Eidos est enregistrée dans `build-atlas/vague4/detour/Detour.mp4`. Elle assemble des essais séparés sur copies temporaires du profil et du mod. Les essais préparent le nombre d’espèces, les partenaires d’échange, les prérequis de Coupe et l’état du passage de la Route 12. Les combats utilisent un Mewtwo de niveau 65 avec Psyko. La vidéo montre l’écran supérieur sans son. Les combats sont accélérés environ 4,2 fois et la galerie 2,9 fois. Les dialogues sont ralentis. Les essais négatifs de sac plein, de défaite, de rechargement et d’échange refusé restent dans les tests automatisés.
