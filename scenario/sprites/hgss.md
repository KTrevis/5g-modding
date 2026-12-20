# Équivalents de terrain dans HeartGold et SoulSilver

**Les huit champions de la 1G ont chacun une identité de terrain dans HGSS.** Le même constat vaut pour Red, Blue, Chen, Daisy, la mère de Red, Léo humain, Aldo et Peter. Je n’ai pas identifié de modèle individuel pour Olga ou Agatha.

Le [relevé par placement](hgss.csv) reprend les 918 lignes de [l’inventaire 1G](gen1.csv). La jointure utilise `map` et `object_id` à partir de 1. Les 223 cartes comprennent 208 cartes avec au moins un placement. Le joueur contrôlé et ses poses spéciales sortent de ce décompte.

| Statut | Placements | Ce que le rapprochement établit |
| --- | ---: | --- |
| `identite` | 30 | Même personne nommée, parfois plus âgée ou dans un autre rôle. |
| `classe` | 582 | Même métier, classe de dresseur ou catégorie de personnage. |
| `espece` | 33 | Même espèce. Les poses de suiveur et les poses statiques peuvent différer. |
| `objet` | 143 | Même fonction de terrain, Ball ou rocher. |
| `analogie` | 91 | Substitut proposé. Une vérification visuelle et narrative reste nécessaire. |
| `sans_candidat` | 39 | Aucune correspondance assez précise retenue. Les deux colonnes HGSS restent vides. |

Les 879 propositions utilisent 92 codes HGSS distincts. Pour 868 placements, le champ `zone_event` indique un exemple d’emploi du code dans un des 491 fichiers [d’événements HGSS](https://github.com/pret/pokeheartgold/tree/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/). Pour les 11 autres propositions, seule la constante est vérifiée. Le témoin confirme l’usage du code, sans garantir que la tenue convient à chaque scène. Aucun graphisme n’a été extrait ni testé en 5G.

## Personnages nommés

La colonne HGSS omet le préfixe `SPRITE_`. Le numéro décimal désigne un identifiant de terrain dans les [constantes HGSS](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/include/constants/sprites.h). Les numéros des classes de combat, les positions dans les archives graphiques et les codes 5G ont chacun leur propre numérotation.

| Personnage | Sprite 1G | HGSS | Exemple HGSS |
| --- | --- | --- | --- |
| Red | `RED` | 211 · `RED` | [419_D41R0108](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/419_D41R0108.json) |
| Blue | `BLUE` | 375 · `GSLEADER16` | [448_T02GYM0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/448_T02GYM0101.json) |
| Prof. Chen | `OAK` | 366 · `OOKIDO` | [457_T01R0301](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/457_T01R0301.json) |
| Daisy | `DAISY` | 392 · `NANAMI` | [456_T01R0201](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/456_T01R0201.json) |
| Mère de Red | `MOM` | 393 · `REDMAMA` | [455_T01R0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/455_T01R0101.json) |
| Léo humain | `SUPER_NERD` | 235 · `MASAKI` | [196_T25R0401](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/196_T25R0401.json) |
| Pierre | `SUPER_NERD` | 373 · `GSLEADER14` | [426_T03GYM0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/426_T03GYM0101.json) |
| Ondine | `BRUNETTE_GIRL` | 370 · `GSLEADER11` | [382_T04GYM0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/382_T04GYM0101.json) |
| Major Bob | `ROCKER` | 368 · `GSLEADER9` | [322_T06GYM0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/322_T06GYM0101.json) |
| Érika | `SILPH_WORKER_F` | 371 · `GSLEADER12` | [352_T07GYM0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/352_T07GYM0101.json) |
| Koga | `KOGA` | 361 · `GSBIGFOUR2` | [273_T10R0301](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/273_T10R0301.json) |
| Morgane | `GIRL` | 369 · `GSLEADER10` | [366_T11GYM0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/366_T11GYM0101.json) |
| Auguste | `MIDDLE_AGED_MAN` | 374 · `GSLEADER15` | [412_D11R0106](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/412_D11R0106.json) |
| Giovanni | `GIOVANNI` | 385 · `SAKAKI` | [269_D45R0102](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/269_D45R0102.json) |
| Aldo | `BRUNO` | 362 · `GSBIGFOUR3` | [274_T10R0401](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/274_T10R0401.json) |
| Peter | `LANCE` | 364 · `WATARU` | [276_T10R0601](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/276_T10R0601.json) |

- Red figure dans le CSV comme apparence des adversaires de liaison. Le modèle HGSS du mont Argenté ne documente pas les poses du joueur à vélo ou sur l’eau.
- Blue dirige l’arène de Jadielle dans HGSS. Le rival de Johto est un autre personnage. À Parmanie, [Jeannine](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/433_T08GYM0101.json) a remplacé Koga. L’[annuaire des cartes](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/include/constants/maps.h) distingue sa salle de celle de Koga à la Ligue.
- Giovanni apparaît notamment dans les événements de la [route 22](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/024_R22.json) et des [chutes Tohjo](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/269_D45R0102.json). Le sprite des [sbires](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/170_D26R0102.json) porte le code 222. Les 51 placements 1G en uniforme restent distincts du recruteur déguisé de la [route 24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/maps/objects/Route24.asm).
- La Copieuse, le spécialiste des noms et M. Psy ont des témoins dans les lieux correspondants. Ils emploient des silhouettes partagées. M. Fuji reste une analogie avec le vieil homme de la [Maison des Souvenirs](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/393_T05R0601.json).
- Dans la [maison de la Copieuse](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/scripts/CopycatsHouse2F.asm), trois poupées utilisent des silhouettes de Pokémon. À la [Centrale](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/maps/objects/PowerPlant.asm), l’apparence de Ball cache volontairement les rencontres. Le [Nidoran d’Argenta](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/scripts/PewterNidoranHouse.asm) est mâle.

## Index par sprite source

Cette table regroupe les lignes du CSV par [constante de terrain 1G](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/constants/sprite_constants.asm). Les six constantes inutilisées restent visibles. Le code nul `SPRITE_NONE` désigne l’absence de sprite. Pour chaque famille, les numéros HGSS rassemblent toutes les propositions, analogies comprises. Consulter le CSV pour choisir selon le rôle et la carte.

| ID 1G | Constante sans préfixe | Placements | Codes HGSS proposés | Sans candidat |
| ---: | --- | ---: | --- | ---: |
| 1 | `RED` | 2 | 211 | 0 |
| 2 | `BLUE` | 8 | 375 | 0 |
| 3 | `OAK` | 5 | 366 | 0 |
| 4 | `YOUNGSTER` | 51 | 317, 318, 351 | 0 |
| 5 | `MONSTER` | 15 | 533, 1000, 1001, 1002, 1008, 1010, 1011, 1013, 1014, 1015, 1016, 1022, 1029 | 2 |
| 6 | `COOLTRAINER_F` | 55 | 319, 327, 346 | 0 |
| 7 | `COOLTRAINER_M` | 44 | 323, 324, 342, 345 | 1 |
| 8 | `LITTLE_GIRL` | 11 | 316 | 0 |
| 9 | `BIRD` | 10 | 446, 513, 995, 997, 998, 1024, 1025, 1026 | 1 |
| 10 | `MIDDLE_AGED_MAN` | 12 | 328, 374 | 0 |
| 11 | `GAMBLER` | 20 | 330, 341 | 0 |
| 12 | `SUPER_NERD` | 50 | 40, 218, 235, 322, 323, 338, 373, 377, 378 | 0 |
| 13 | `GIRL` | 17 | 319, 369 | 0 |
| 14 | `HIKER` | 26 | 333, 344 | 0 |
| 15 | `BEAUTY` | 16 | 326 | 0 |
| 16 | `GENTLEMAN` | 24 | 341 | 0 |
| 17 | `DAISY` | 2 | 392 | 0 |
| 18 | `BIKER` | 23 | 229 | 0 |
| 19 | `SAILOR` | 16 | 348 | 0 |
| 20 | `COOK` | 8 | — | 8 |
| 21 | `BIKE_SHOP_CLERK` | 2 | 322, 328 | 0 |
| 22 | `MR_FUJI` | 2 | 330 | 0 |
| 23 | `GIOVANNI` | 3 | 385 | 0 |
| 24 | `ROCKET` | 51 | 222 | 0 |
| 25 | `CHANNELER` | 19 | 219 | 0 |
| 26 | `WAITER` | 2 | 59 | 0 |
| 27 | `SILPH_WORKER_F` | 9 | 371, 427 | 0 |
| 28 | `MIDDLE_AGED_WOMAN` | 6 | 329 | 0 |
| 29 | `BRUNETTE_GIRL` | 9 | 319, 370 | 0 |
| 30 | `LANCE` | 1 | 364 | 0 |
| 31 | `UNUSED_SCIENTIST` | 0 | — | 0 |
| 32 | `SCIENTIST` | 33 | 29 | 0 |
| 33 | `ROCKER` | 13 | 323, 368, 378 | 4 |
| 34 | `SWIMMER` | 25 | 342, 343 | 0 |
| 35 | `SAFARI_ZONE_WORKER` | 6 | 394 | 0 |
| 36 | `GYM_GUIDE` | 10 | 168 | 0 |
| 37 | `GRAMPS` | 8 | 330 | 0 |
| 38 | `CLERK` | 18 | 322, 334 | 0 |
| 39 | `FISHING_GURU` | 10 | 347 | 0 |
| 40 | `GRANNY` | 3 | 331 | 0 |
| 41 | `NURSE` | 13 | 335 | 0 |
| 42 | `LINK_RECEPTIONIST` | 16 | 336, 427 | 0 |
| 43 | `SILPH_PRESIDENT` | 2 | 330, 386 | 0 |
| 44 | `SILPH_WORKER_M` | 13 | 322, 386 | 0 |
| 45 | `WARDEN` | 1 | 330 | 0 |
| 46 | `CAPTAIN` | 1 | 236 | 0 |
| 47 | `FISHER` | 18 | 347 | 0 |
| 48 | `KOGA` | 1 | 361 | 0 |
| 49 | `GUARD` | 17 | 34 | 0 |
| 50 | `UNUSED_GUARD` | 0 | — | 0 |
| 51 | `MOM` | 1 | 393 | 0 |
| 52 | `BALDING_GUY` | 4 | 328 | 0 |
| 53 | `LITTLE_BOY` | 4 | 315 | 0 |
| 54 | `UNUSED_GAMEBOY_KID` | 0 | — | 0 |
| 55 | `GAMEBOY_KID` | 4 | 367 | 0 |
| 56 | `FAIRY` | 7 | 469, 999, 1003, 1004, 1021 | 1 |
| 57 | `AGATHA` | 1 | — | 1 |
| 58 | `BRUNO` | 1 | 362 | 0 |
| 59 | `LORELEI` | 1 | — | 1 |
| 60 | `SEEL` | 2 | 515, 1023 | 0 |
| 61 | `POKE_BALL` | 119 | 87, 529 | 0 |
| 62 | `FOSSIL` | 3 | — | 3 |
| 63 | `BOULDER` | 25 | 84 | 0 |
| 64 | `PAPER` | 2 | — | 2 |
| 65 | `POKEDEX` | 8 | — | 8 |
| 66 | `CLIPBOARD` | 5 | — | 5 |
| 67 | `SNORLAX` | 2 | 395 | 0 |
| 68 | `UNUSED_OLD_AMBER` | 0 | — | 0 |
| 69 | `OLD_AMBER` | 1 | — | 1 |
| 70 | `UNUSED_GAMBLER_ASLEEP_1` | 0 | — | 0 |
| 71 | `UNUSED_GAMBLER_ASLEEP_2` | 0 | — | 0 |
| 72 | `GAMBLER_ASLEEP` | 1 | — | 1 |
