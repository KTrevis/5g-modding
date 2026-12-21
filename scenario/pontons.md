# Routes 12 à 15 · Les pontons

Le [trajet est vers Parmanie](routes-12-18.md) ne demande ni bicyclette ni victoire sur le Ronflex de la Route 16. Le script de [Parmanie](../mods/kanto/fuchsia.lua) gère les deux Ronflex. Sur la Route 12, il libère le pont en (268, 258) et (269, 258). Le poste de la Route 11 lit le même état `clearedRoute12Snorlax`.

## Parcours et récompenses

| Zone | Où aller | Résultat |
| --- | --- | --- |
| [Route 12](cartes/Route12.md), 524 | Depuis Lavanville, traverser le poste 714. La Route 11 débouche juste au nord de Ronflex. | Sept duels. Hyper Potion cachée en (258, 255). CT16 Jackpot sur l’îlot en (272, 223). |
| [Belvédère](cartes/Route12Gate2F.md), 715 | Parler à la jeune femme près de la fenêtre. | CT39 Météores. Les fenêtres donnent sur les pêcheurs et la Tour Pokémon. |
| [Maison du pêcheur](cartes/Route12SuperRodHouse.md), 525 | Au sud de Ronflex, accepter la proposition du pêcheur. | Méga Canne. Un refus laisse la proposition ouverte. |
| Route 12 sud | Utiliser Coupe à l’ouest des pontons aux deux embranchements facultatifs. | Fer en (262, 286) et accès aux hautes herbes. |
| [Route 13](cartes/Route13.md), 527 | Suivre les clôtures vers l’ouest puis le sud. | Dix duels. Calcium caché à gauche du panneau en (210, 335), PP Plus en (201, 337). |
| [Route 14](cartes/Route14.md), 530 | Suivre le coude vers l’ouest. | Six spécialistes des oiseaux et quatre motards. |
| [Route 15](cartes/Route15.md), 533 | Rejoindre le poste 716 par le chemin inférieur. Le chemin supérieur mène à la CT20. | Dix duels. Couper un des deux arbres au bout de la corniche pour atteindre Frénésie en (141, 368). |
| [Poste de Parmanie](cartes/Route15Gate2F.md), 717 | Faire contrôler le Pokédex à l’étage. | L’assistant donne le Multi Exp à partir de 50 espèces de Kanto capturées. |

La remise dépend de l’ajout au sac. Le joueur peut réessayer après un refus, une lecture impossible du Pokédex ou un sac plein. Les espèces 1 à 151 comptent même après dépôt au PC. Le Multi Exp natif de Noir (216) fonctionne en objet tenu. Dans la référence 1G, l’effet concernait toute l’équipe.

## Références et adaptation

- Dans `pokered/scripts/Route12.asm` à `Route15.asm`, voir les équipes des quatre fiches et les dialogues de `text/Route12.asm` à `Route15.asm`. Les premiers labels sont `_Route12Fisher1BattleText`, `_Route13CooltrainerM1BattleText`, `_Route14CooltrainerM1BattleText` et `_Route15CooltrainerF1BattleText`. Les variantes portent les suffixes `EndBattleText` et `AfterBattleText`.
- Pour les remises, voir `text/Route12Gate2F.asm` → `_Route12Gate2FBrunetteGirlYouCanHaveThisText`, `text/Route12SuperRodHouse.asm` → `_Route12SuperRodHouseFishingGuruDoYouLikeToFishText` et `text/Route15Gate2F.asm` → `_Route15Gate2FOaksAideExpAllText`.
- Les placements adaptent `pokefirered/data/maps/Route12/map.json` à `Route15/map.json` aux plans Kenon. Le code utilise les origines de `maps/zones.json` pour les duels. Les coordonnées du tableau sont celles de la matrice. Les arbres bloquent uniquement des branches secondaires.
- Les [scènes Lua](../mods/kanto/bridges.lua) utilisent les espèces et niveaux des fiches, avec des capacités adaptées à Noir. Les répliques anglaises et les noms sont originaux. Les fenêtres remplacent les jumelles. La vue d’Artikodin passe par le texte, sans cri ni portrait. Le poste de la Route 15 utilise son hôtesse native.
- Chaque victoire, arbre et objet possède son propre [champ de sauvegarde](../mods/kanto/bridges_fields.lua). Une ancienne sauvegarde sans ce champ démarre avec la scène disponible.

## Vérification

Depuis la racine, lancer `lua mods/kanto/tests/bridges.lua` et `lua mods/kanto/tests/parcel.lua`. Le premier simule le jeu avec le SDK de quêtes. Il couvre les 37 équipes, les lignes de vue, la défaite et le nul, les rotations, les seuils 49 et 50, le refus, le sac plein, Coupe et le rechargement.

Les prises Eidos utilisent des copies temporaires de sauvegarde et des départs près des scènes. Les combats utilisent un Mewtwo niveau 90 avec Psyko. Les prises de Coupe disposent de la CS01, du Badge Cascade et d’un Pokémon connaissant Coupe. La CT16 est filmée depuis l’îlot, sans tester le trajet en Surf. La capture montre les remises, sans tester la pêche ni l’enseignement des CT. La traversée du pont part d’un état où le Ronflex de la Route 12 est déjà parti.

## Accès à l’îlot par Surf

Sur la Route 12, le chenal relie le ponton (268, 222) à la case libre (272, 222) au nord de la CT16. Les autres cases d’eau restent bloquées, y compris à hauteur de Ronflex.

[Traversée et ramassage en écran unique](../build-atlas/vague-dette/cartes/route12.mp4). Capture muette à vitesse réelle sur une copie de la démo, avec Tortank, la CS03 et le badge Âme préparés. Le compteur de visite du Safari est initialisé pour le test.
