# Diplôme du Pokédex

[Objectifs facultatifs](apres-ligue.md) · [Céladopole](celadopole.md) · [Dialogues de référence](cartes/CeladonMansion3F.md)

## Trouver le concepteur

Entrer par la façade de la résidence de Céladopole. Monter deux étages par les escaliers de droite, puis rejoindre les bureaux à gauche. Le [plan du deuxième étage](../maps/plans/celadopole-residence-3.json) correspond à la zone 593, bloc 992, origine (0, 0). Le concepteur se tient en (4, 12), face au sud. La case (5, 12) permet de l'aborder de côté.

Le [module du diplôme](../mods/kanto/diploma.lua) utilise `actors.place` et le sprite 52 de Noir, employé de bureau. L’[inventaire HGSS](sprites/hgss.csv) propose `SPRITE_GSMAN1` par analogie. Le [catalogue de Noir](sprites/bw.csv) associe directement le code 52 à `SPRITE_SILPH_WORKER_M`. Le rendu en jeu conserve les proportions, les contours et l’ombre des PNJ natifs.

## Règle et récompense

- À chaque visite, le [compteur commun aux assistants et au concepteur](../mods/kanto/kanto_caught.lua) additionne les 151 indicateurs `DexCaught` de 1 à 151 inclus. Une valeur autre que 0 ou 1 suspend la présentation et invite à réessayer.
- Jusqu’à 149 espèces obtenues, le concepteur rappelle le total et l’objectif. Les espèces seulement vues et les espèces hors région ne comptent pas.
- À 150 ou 151, il félicite le joueur. Mew peut remplacer toute autre espèce. Aucun badge ni titre de Maître n’est requis.
- Le diplôme est la récompense. Le mode à écran unique affiche un parchemin original avec un sceau. Les deux modes affichent le texte signé et le total. Si Eidos ne transmet aucun nom, le diplôme indique « Trainer ».
- Parler de nouveau au concepteur pour revoir le diplôme. Les données natives du Pokédex persistent après sauvegarde. Aucun champ Q1, objet, déblocage de la caverne ni effet sur la Ligue.

## Sources

Révisions vérifiées selon la [progression](progression.md). Dans pokered, `data/maps/objects/CeladonMansion3F.asm` place le concepteur en (2, 3). Dans `scripts/CeladonMansion3F.asm`, `CeladonMansion3FGameDesignerText` compare le nombre de bits de `wPokedexOwned` à `NUM_POKEMON - 1`. Le succès appelle `DisplayDiploma` dans `engine/events/diploma.asm`. Les textes anglais de `text/CeladonMansion3F.asm` portent les labels `_CeladonMansion3FGameDesignerText` et `_CeladonMansion3FGameDesignerCompletedDexText`. Les répliques 5G sont originales.

Dans pokefirered, `data/maps/CeladonCity_Condominiums_3F/map.json` place `CeladonCity_Condominiums_3F_EventScript_Designer` en (3, 8), face au sud. Le placement 5G tient compte des bureaux et des cloisons.

## Vérification

- [Simulation Lua](../mods/kanto/tests/diploma.lua) avec 0, 149, 150 sans Mew, 150 sans Mewtwo, 151, données invalides, visites répétées et espèces 152 et 649. La Ligue ne compense pas une espèce manquante.
- Eidos sur copies de profil, Pokédex national activé et espèces ajoutées par `GivePokemon`, dont la 152. Téléportation en (7, 12), marche vers l’ouest et conversation en (5, 12). Refus à 149, remise à 150 et 151. Le concepteur se tourne à l’est puis reprend sa pose.
- À 150, sauvegarde par le menu avec zéro badge. Nouvelle exécution sans ajout d’espèce ni téléportation. Le joueur retrouve le concepteur et consulte de nouveau le diplôme.
- Captures dans `build-atlas/vague12/diplome/`, sans son ni accélération. Le trajet depuis la rue, les échanges et la possibilité de réunir 150 espèces en solo restent à vérifier. Les données illisibles et la substitution de Mew à Mewtwo sont simulées uniquement.
