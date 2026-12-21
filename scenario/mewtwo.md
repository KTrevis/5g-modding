# Mewtwo dans la Caverne Azurée

- Après le [Panthéon](pantheon.md), rejoindre le [sous-sol de la caverne](caverne-azuree.md) avec Surf. Débarquer en (19,20) et monter les marches. Mewtwo attend en (19,17), face au sud. La zone 765 a pour origine (0,0).
- Le [module](../mods/kanto/mewtwo.lua) utilise le sprite natif de Noir 4247, espèce 150. Le joueur peut refuser le combat. S’il accepte, le moteur lance une rencontre sauvage au niveau 70. Il gère la capture, le Pokédex et le rangement du Pokémon.
- Le titre permanent `leagueChampion` suffit. Le diplôme, le nombre d’espèces et la tentative de Ligue en cours n’interviennent pas. Le champ Q1 `beatMewtwo` est absent des anciennes parties. Une capture, une fuite ou un K.O. adverse le passent à vrai. Aucune récompense supplémentaire.
- Une défaite, une égalité ou un lancement refusé permettent de réessayer. Après défaite, Eidos renvoie directement au [dernier Centre visité](../mods/kanto/centers.txt). La première entrée suffit. Sans visite enregistrée, le joueur rentre [chez sa mère à Bourg Palette](bourg-palette.md). Les sauvegardes antérieures ne permettent pas de reconstituer cette information. La Ligue conserve son retour spécifique au hall.

## Références et choix 5G

- Rouge/Bleu, révision `1982c0c` — `data/maps/objects/CeruleanCaveB1F.asm`, position (27,13), niveau 70. Dans `scripts/CeruleanCaveB1F.asm`, `CeruleanCaveB1FMewtwoText` appelle `TalkToTrainer` avec `MewtwoTrainerHeader` et `EVENT_BEAT_MEWTWO`. Texte anglais dans `text/CeruleanCaveB1F.asm` → [`_MewtwoBattleText`](cartes/CeruleanCaveB1F.md#mewtwobattletext).
- En 1G, `home/trainers.asm` → `EndTrainerBattle` excepte la défaite avant de marquer le combat et de masquer le personnage. Le mod retire aussi la rencontre après une fuite, comme pour [Artikodin](iles-ecume.md). La question en anglais précède le combat pour éviter un déclenchement accidentel.
- Rouge Feu, révision `ce6406d` — `data/maps/CeruleanCave_B1F/map.json`, îlot en (7,12), face au sud. Position adaptée au [plan fourni](../maps/plans/grotte-azuree-ss1.json). Aucun sprite 3G.
- Le [SDK Eidos](../eidos/sdk/mod_event_battle.c) traduisait la fuite du joueur en capture et la capture en victoire. Les codes natifs de [BtlResult](../aletheia/src/game/arm9/btl_setup_types.h) sont 3 et 4 pour les deux sens de fuite, 5 pour la capture. Recompiler Eidos pour appliquer la correction à toutes les rencontres. Les constantes publiques Lua restent inchangées.

## Contrôles

- [Nouvel essai Eidos](../build-atlas/fidelite/mewtwo/mewtwo.mp4) — La fuite retire Mewtwo et active `beatMewtwo`. La reprise après sauvegarde de cette nouvelle règle a été testée en Lua.

- La [simulation Lua](../mods/kanto/tests/mewtwo.lua) teste le titre, la rotation de côté, le refus, le rejet du moteur, les cinq résultats, la sortie, le retour, la sauvegarde et la relecture Q1, la nouvelle partie.
- Avant la correction de la fuite, quatre copies distinctes du profil Black ont servi aux combats. Chaque copie a reçu le titre, huit badges et une Master Ball. L’approche depuis l’est déclenche la rotation. Après refus, Mewtwo reprend sa pose vers le sud.
- Après chaque combat, le test utilise deux téléportations vers le RDC puis le sous-sol, sauvegarde par le menu du jeu et relance Eidos sur la copie sans réinjecter l’état. Le parcours à pied et en Surf relève de la fiche de la caverne.

| Essai | Résultat SDK | Après retour puis redémarrage (ancienne version) |
| --- | --- | --- |
| Ptéra 100, Master Ball | Capture (3), événement de capture de l’espèce 150 | Absent |
| Tyranocif 100, Mâchouille | Victoire (0) | Absent |
| Ptéra 100, fuite | Fuite (2) | Présent, face sud |
| Magicarpe 2, défaite | Défaite (1) | Présent, face sud |

- [Retour après défaite](../build-atlas/vague12/retour/Retour.mp4) · [prise intégrale](../build-atlas/vague12/retour/Retour-integral.mp4). Dans Eidos recompilé, le test prépare les visites d’Azuria puis de Carmin par téléportation. La défaite contre Mewtwo ramène directement au comptoir de Carmin (547), puis Magicarpe retrouve ses 13 PV. La sortie à pied mène à Carmin (545). Aucun passage par la zone 390. Prises muettes à vitesse normale. L’extrait coupe le début du duel.
- Essais distincts avec la commande de défaite native sur copies de profil, hors vidéo. Entrée à pied au Centre de Carmin, sauvegarde dans la caverne puis redémarrage. Le [test des plans](../maps/test_centers.py) vérifie les onze Centres. Les anciennes captures de défaite précèdent ce correctif.
- Vidéos dans `build-atlas/vague12/mewtwo/`. Cinq prises intégrales et un extrait de capture de 45,33 s. Décodage complet vérifié. Vidéos muettes à vitesse normale, échantillonnées toutes les 5 à 10 images du jeu. L’extrait utilise des coupes. Les reprises suivent les sauvegardes sans le démarrage du programme.
