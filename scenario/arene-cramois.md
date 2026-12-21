# Cramois’Île · Arène d’Auguste

## Accès et parcours

- Le [plan original 739](../maps/plans/cramois-arene.json) utilise le bloc 1440. La porte 4 de [l’île 726](../maps/plans/cramois-ile.json) mène à la sortie 0, de largeur trois. Le retour débouche en (55, 395) dans la matrice.
- [Le script](../mods/kanto/blaine.lua) vérifie la Clé Secrète 661 dans le sac sur le seuil. Sans elle, le joueur recule en (55, 396). La clé reste dans le sac.
- Le guide se tient en (18, 27). Les statues en (12, 28) et (18, 28) indiquent la spécialité et la victoire. Depuis l’entrée, avancer vers le nord sur la colonne 15.
- Chaque cloison a une ouverture. Un cône de chantier de Noir (181) matérialise la fermeture. Appuyer sur A devant le cône pour lire la question. Une bonne réponse retire la barrière et laisse le duel facultatif. Annuler ne change rien. Une erreur lance le duel du poste. Battre directement son dresseur libère aussi le passage.
- L’élève facultatif Avery ne commande aucune porte. Les sept défis cessent après la victoire sur Auguste.

| Porte (Z) | Réponse | Dresseur (X, Z) | Équipe |
|---|---|---|---|
| Libre | — | Avery (18, 26) | Goupix 36 × 2, Feunard 36 |
| 1 (25) | Oui | Quinn (12, 26) | Caninos 36, Goupix 36, Feunard 36 |
| 2 (21) | Non | Erik (18, 22) | Ponyta 34, Salamèche 34, Goupix 34, Caninos 34 |
| 3 (17) | Non | Ramon (12, 18) | Ponyta 41 |
| 4 (13) | Non | Derek (18, 14) | Galopa 41 |
| 5 (9) | Oui | Dusty (12, 10) | Goupix 37, Caninos 37 |
| 6 (5) | Non | Zac (18, 6) | Caninos 37, Goupix 37 |
| Champion | — | Auguste (15, 3) | Caninos 42, Ponyta 40, Galopa 42, Arcanin 47 |

## Progression

- Les [champs sauvegardés](../mods/kanto/blaine_fields.lua) séparent les six ouvertures `cinnabarGate1…6` des sept victoires `beatCinnabarTrainer0…6`. Une défaite conserve les ouvertures antérieures.
- `beatBlaine` valide le duel. L’attribution du Badge Volcan vérifie le bit 6 avant et après l’appel. Ce bit entre dans le contrôle de Jadielle.
- `gotTM38` suit la CT38 Déflagration native (365). Si le sac refuse l’objet, reparler au champion reprend la remise. Un exemplaire déjà présent suffit. Aucun objet modifié.

## Références et adaptation

- Voir les [révisions de référence](progression.md), la [fiche 1G](cartes/CinnabarGym.md) et [l’île](cramois-ile.md). Dans pokered, consulter `scripts/CinnabarIsland.asm` → `CinnabarIslandDefaultScript`, `engine/events/hidden_events/cinnabar_gym_quiz.asm` → `CinnabarGymQuiz_AskQuestion`, `scripts/CinnabarGym.asm` → `CinnabarGymOpenGateScript` et `CinnabarGymBlainePostBattleScript`. Les équipes viennent de `data/trainers/parties.asm`.
- Les questions reprennent les thèmes de `data/text/text_2.asm` → `_CinnabarQuizQuestionsText1…6`. Les dialogues anglais sont originaux. Les postes remplacent les machines séparées. Le dresseur engage le combat depuis son poste. Aucun plan externe importé.
- Auguste utilise la [planche terrain 49 de Dragoon](sprites/hgss/terrain/sprites/49-auguste.png), code 106 du mod. Le [portrait de MufasaKong](sprites/hgss/combat/kanto/auguste-1.png) utilise les membres 424, 425 et 431. La [ligne de duel 131](../mods/kanto/pewter_npcs.lua) reçoit quatre places, classe 54. Le bandeau provient de la cellule Blaine (98, 428, 96 × 64) de la planche 27185 fournie, membres 12 et 34, message 11. Voir les [conditions de la bibliothèque](sprites/hgss/README.md).
- Les élèves utilisent les couples natifs terrain et combat 61/57 et 73/52. Le joueur conserve ses ressources 5G.

## Contrôles

- [Tests Lua](../mods/kanto/tests/blaine.lua) avec le SDK de quête, le sac et les combats simulés. Ils couvrent le seuil, les six erreurs suivies de défaites, l’annulation, les réponses, les duels directs, la rotation, les rechargements, le nul, le badge refusé et le sac plein.
- Eidos avec profils temporaires. Vérifications du seuil avec et sans clé, de la sortie, des six réponses dans une traversée continue, du duel après erreur, des approches latérales, du bandeau, du portrait et des deux récompenses.
