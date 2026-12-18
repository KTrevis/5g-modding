# Céladopole

- La [ville](plans/celadopole.json) occupe la zone 575 et les blocs 968 à 971. Le départ est en [54, 33]. Consulte le départ actuel dans [zones.json](zones.json).
- Le plan suit l’atlas local Rouge Feu et Vert Feuille, région `gen3-kanto`. Une case mesure 16 pixels. Le coin [0, 0] correspond à [2848, 1664]. Le cadrage de comparaison va de [2848, 1920] à [3872, 2624], soit les lignes 16 à 59 incluses.
- À l’ouest, les cases [0, 42] à [0, 44] ouvrent sur la Route 16. Les pixels de départ sont [2848, 2336] à [2848, 2368].
- À l’est, la route tourne vers le nord et rejoint la Route 7 aux lignes 16 à 18.

| Accès en ville [X, Z] | Destination | Zones |
| --- | --- | --- |
| [17, 50] | Arène | 576 |
| [17, 34] et [21, 34] | Grand magasin, du RDC au toit | 582 à 577 |
| Depuis le RDC et les quatre étages | Ascenseur du grand magasin | 583 |
| [40, 41] | Casino | 584 |
| [45, 40] | Comptoir des lots | 585 |
| Escalier nord-est du casino | Repaire Rocket du SS1 au SS4 | 586 à 589 |
| Depuis les SS1, SS2 et SS4 | Ascenseur Rocket | 590 |
| [36, 31] et [36, 25] | Résidence, du RDC au toit et à sa chambre | 595 à 591 |
| [54, 31] | Centre Pokémon avec boutique, bloc partagé 489 | 596 |
| [43, 49], [47, 49] et [55, 49] | Restaurant, maison et hôtel | 597 à 599 |

- Les deux accès de la résidence restent séparés. Depuis le nord, descendre vers la porte arrière. Monter par l’aile ouest pour atteindre la chambre du toit.
- Les ascenseurs utilisent les dalles numérotées de la Sylphe. Le chiffre 0 désigne le RDC du magasin. Dans le repaire, les chiffres 1, 2 et 4 indiquent les sous-sols. Les escaliers et les ascenseurs s’abordent latéralement.
- Le SS2 dessert les deux parties du SS1. L’escalier du SS3 mène à l’aile ouest du SS4. L’ascenseur donne accès à l’aile est.
- Les allées en terre de l’arène et les paliers du grand magasin utilisent `room.floor_regions`. Le moteur répète le motif sur chaque case sans modifier les collisions.
- Les coordonnées de `room.shrubs` placent un buisson bloquant par case dans le maillage de la pièce. L’arène et le SS4 utilisent cette liste pour limiter les objets que le jeu doit charger.
- L’atlas ne fournit pas les intérieurs du Centre et des trois portes sud. Leurs plans reprennent les modèles de Jadielle, de Safrania, d’Azuria et de Lavanville. L’affectation des trois portes sud est une hypothèse.
- Les bâtiments et les meubles emploient les modèles 5G. Les machines du casino sont représentées par des terminaux. Les flèches du repaire restent décoratives. Les passages de Coupe et les portes de scénario sont ouverts. Les jeux, combats, achats spécialisés et événements ne sont pas scriptés.
- La berge nord de l’étang reste isolée sans Surf. Des espaces derrière les comptoirs et entre des machines restent fermés.
