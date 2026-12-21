# Panthéon

Six lanternes dorées bordent le chemin vers la machine. Le médaillon turquoise reste centré sur la colonne 7. [Rouge Feu](../build-atlas/ligue/hall-of-fame/map.png) · [Plan compilé](../build-atlas/ligue/hall-of-fame/kenon.png) · [Vue Eidos](../build-atlas/ligue/hall-of-fame/eidos.png)

[Trajet filmé](../build-atlas/ligue/blue/blue.mp4) sur une copie de la sauvegarde de démonstration. La prise commence à l’étape 6 après le duel, devant l’entrée sud de la zone 760. Elle montre l’escorte, la porte et l’arrivée au Panthéon. Les prises de la vague 11 ci-dessous précèdent ce changement de décor.

## Références et adaptation

- [Ligue](ligue.md) et [texte de référence](cartes/HallOfFame.md). Révisions locales conformes à [progression](progression.md).
- Rouge/Bleu, `scripts/HallOfFame.asm` → `HallOfFameDefaultScript`, `HallOfFameOakCongratulationsScript`, `HallOfFameResetEventsAndSaveScript`. La marche et le dialogue de Chen précèdent la présentation, la remise à zéro de la Ligue et le retour à Bourg Palette. Voir aussi `data/maps/objects/HallOfFame.asm`, `text/HallOfFame.asm` → `_HallOfFameOakText` et `engine/movie/credits.asm` → `HallOfFamePC`.
- Rouge Feu, `data/maps/PokemonLeague_HallOfFame/map.json`, pour le rôle de la porte sud et la position du professeur près de l'axe central.
- [Plan original](../maps/plans/pantheon.json), zone 761, bloc 1565. Porte sud 0 en (7,13) vers 760 porte 1. Allée turquoise, six lanternes et machine d’enregistrement. Chen reprend le sprite 203 du laboratoire. Le joueur conserve ses animations 5G. Aucun objet du sac modifié.

## Transaction de fin

- [Scène](../mods/kanto/pantheon.lua). Seule l'étape 6 permet la cérémonie. Sinon, retour au hall 755. La sortie se bloque et le joueur rejoint Chen en (7,8). Le dialogue anglais original change lors d'une revanche.
- `StartGameClear()` demande l'événement natif en mode 1. `game.cleared` confirme son démarrage avec une équipe et prépare le marqueur Q1 `leagueReturn`. Le moteur présente l'équipe, sauvegarde puis joue le générique. Voir `eidos/sdk/mod_state.c`, `eidos/sdk/mod_event_session.c` et `aletheia/src/game/ov010/event_gameclear.c`.
- La sauvegarde Q1 prend son instantané à `save.begin`. Le marqueur enregistré permet donc de confirmer la victoire au rechargement. En mémoire, `save.done.ok == 1` confirme l'écriture. Un zéro peut encore indiquer une écriture en cours. Seule la confirmation pose `leagueChampion = true` et `leagueStage = 0`. La future Caverne Azurée pourra lire ce booléen permanent. Aucun changement de la caverne.
- Si le lancement échoue ou que le terrain revient sans confirmation, le joueur peut reparler à Chen. Le titre antérieur reste acquis. Une reprise avant la cérémonie en étape 6 rejoue l'entrée. Une sauvegarde de fin recharge la zone 761 ou 391 selon le parcours. La reprise dirige le joueur devant sa maison en (44,261), zone 428, puis consomme le marqueur. La prochaine sauvegarde ordinaire conserve le titre et la position courante.

## Vérification

- Si le retour à Bourg Palette reste indisponible pendant 60 tentatives, le jeu rend les commandes et garde le marqueur de retour. Une destination invalide arrête immédiatement les tentatives. Reparler à Chen dans la salle ou faire un pas dans la chambre native permet de reprendre. Le [test Lua](../mods/kanto/tests/pantheon.lua) couvre les deux lieux.
- [Reprise auprès de Chen](../build-atlas/vague-dette/scenes/retry.mp4) en écran unique à vitesse réelle, sans son. La copie de la démo démarre la scène avec le titre et le marqueur préparés. Le test refuse les 60 premières demandes de retour puis laisse passer la suivante. La cérémonie, le générique et l’écriture disque ne sont pas rejoués dans cette prise.

- `lua mods/kanto/tests/pantheon.lua` simule refus, création différée impossible, écriture incomplète, nouvel essai, reprise et revanche. `lua mods/kanto/tests/parcel.lua` contrôle les scènes existantes.
- Kenon, contrôle, synchronisation et compilation de tous les plans. Vues de dessus et caméra contrôlées. Eidos, passage réel de 760 à 761 après préparation de l'étape 6, marche, dialogue, équipe de trois, sauvegarde native réussie, générique puis redémarrage du processus sur la même copie. Position 428 (44,261), titre acquis, étape 0 et trois membres après lecture disque.
- Essai distinct sur une copie temporaire avec deux admissions successives en étape 6 et deux rechargements disque. Les combats sont hors de cet essai. Les erreurs d'écriture ont été simulées en Lua. Le test ne lit pas l'historique interne des équipes enregistrées.
- Captures sous `build-atlas/vague11/pantheon/`. Les vidéos muettes utilisent le rythme du jeu. L'extrait coupe le milieu du générique et l'attente finale. L'intégrale conserve le générique. La reprise provient d'un second lancement d'Eidos.
