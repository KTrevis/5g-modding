# Arène de Céladopole

Le [parcours de Céladopole](celadopole.md) sépare l’arène du casino et du repaire. Le [script de l’arène](../mods/kanto/garden.lua) ne demande ni le Scope Sylphe ni la Clé Ascenseur.

## Accès

- Sur le [plan de Céladopole](../maps/plans/celadopole.json), la porte de l’arène est en (17, 50). L’arbuste placé juste devant, en (17, 51), correspond à (81, 211) sur la matrice 281 de la zone 575. Le sprite 108 de Noir est commun aux Routes 2 et 9 et à Carmin.
- Utiliser Coupe avec la CS01, le badge Cascade et un partenaire hors Œuf connaissant la capacité. Le refus laisse le passage fermé. Seule la disparition de l’arbuste valide `cutCeladonGym`.
- Dans [l’arène](../maps/plans/celadopole-arene.json), zone 576, remonter la colonne 8 depuis le seuil. Les allées ouest et est sont facultatives. Le massif de fleurs devant la championne est praticable.

## Rencontres

Une entrée dans la ligne de vue ou une interaction directe lance le combat. Chaque victoire valide un champ de `beatGarden1` à `beatGarden7`. Les équipes et leurs niveaux sont indiqués dans la [fiche des combats](cartes/CeladonGym.md#équipes). Le mod attribue les capacités et les talents, les noms et les dialogues anglais. Les positions et portées tiennent compte des haies de cette salle.

| Dresseuse | Case | Direction et portée | Sprite et classe de Noir |
| --- | --- | --- | --- |
| Fern | (6, 17) | Est, 2 | 15 / 3 |
| Viola | (10, 14) | Ouest, 2 | 17 / 42 |
| Dawn | (12, 8) | Sud, 4 | 37 / 25 |
| Rose | (4, 8) | Sud, 4 | 17 / 42 |
| Daisy | (10, 7) | Sud, 2 | 15 / 3 |
| Hazel | (6, 7) | Sud, 2 | 17 / 42 |
| Laurel | (9, 7) | Sud, 2 | 31 / 49 |
| Erika | (8, 7) | Interaction | 142 / 21 |

Erika utilise le bandeau HGSS fourni, sur la ligne 23. La [planche fournie](../maps/plans/erika.png) apparaît sur le terrain. Le portrait en pied vient du [lot HGSS](sprites/hgss/combat/kanto/erika-1.png). La classe 21 affiche le titre de championne. Le sprite du joueur reste celui de Noir.

## Badge et CT

Le [déroulement de référence](cartes/CeladonGym.md#celadongymerikaprebattletext) associe `CeladonGymErikaPostBattleScript` et `CeladonGymReceiveTM21` au combat. Le texte de référence est dans `text/CeladonGym.asm`, notamment `_CeladonGymErikaReceivedRainbowBadgeText` et `_TM21ExplanationText`.

1. Battre Erika valide `beatErika`. Les autres dresseuses passent à leur dialogue final. Une défaite ou une égalité laisse le combat disponible.
2. Recevoir le badge Prisme, index 3, qui autorise Force hors combat une fois la capacité apprise. Si l’attribution échoue, reparler à Erika.
3. Recevoir la CT21 Méga-Sangsue, objet 640. Un sac plein préserve le badge et laisse `gotTM21` inactif. Reparler à Erika pour reprendre la remise, sans nouveau duel.

## Contrôles

- Depuis la racine, lancer `lua mods/kanto/tests/garden.lua` et `lua mods/kanto/tests/parcel.lua`. Les essais simulés couvrent les conditions de passage, les sept lignes de vue, les équipes, les défaites, l’égalité, le badge, le sac plein et le rechargement.
- La vidéo Eidos `build-atlas/vague5/arene/Arene-Celadopole.mp4` assemble des prises distinctes sur des copies temporaires du profil. Salamèche connaît Coupe. Dracaufeu, niveau 70, utilise Lance-Flammes. Les prises dans l’arène préparent les victoires nécessaires aux déplacements. Les dialogues passent à 45 images de jeu par seconde et les combats à 250. Les scénarios d’échec et de reprise après sauvegarde sont contrôlés par les tests Lua.
