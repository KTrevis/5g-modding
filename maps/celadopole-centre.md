# Centre Pokémon de Céladopole

- La porte [54, 31] de la ville 575 mène à la zone 596. Le passage 0 conserve la sortie de trois cases en [6, 19], les soins et la boutique de Noir et Blanc.
- Depuis [2, 12], monter quatre cases par l’escalier ouest jusqu’au palier [2, 8]. Tourner à droite vers [3, 8]. Le passage 1 se trouve à 48 unités de hauteur. Le bloc 489 reste partagé et intact.
- Dans la [salle de communication](plans/celadopole-centre-1.json), zone 723, bloc 1368, aller à gauche depuis [4, 12] pour redescendre. Le déclencheur du palier est invisible sur le rendu de dessus.
- Le plan local Rouge Feu et Vert Feuille (`gen3-kanto`) montre la façade entre [3584, 2048] et [3840, 2240]. Aucun intérieur du Centre ne figure dans l’atlas. Le choix du palier, les quatre terminaux, le globe, les deux tables, les sièges et le rangement sont déduits. La salle est accessible et les équipements sont décoratifs.
- Pour rejouer le trajet dans Eidos, démarrer avec `EIDOS_DEBUG_WARP="596 40 0 200 0"`. La séquence de test après chargement est `--press UP@1120:74 --press RIGHT@1230:24 --press LEFT@1440:26 --press DOWN@1590:70` avec la sauvegarde de démonstration.
