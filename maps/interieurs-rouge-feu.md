# Intérieurs de Rouge Feu

Le relevé compare les groupes `gMapGroup_Indoor*` du [catalogue de Rouge Feu](https://github.com/pret/pokefirered/blob/master/data/maps/map_groups.json) aux [plans Kenon](plans). Une correspondance indique qu’une zone possède une entrée et une sortie dans les plans. Elle ne garantit ni le mobilier d’origine, ni les scripts, ni un essai en jeu.

| Secteur | Cartes utilisées dans Rouge Feu | Intérieurs correspondants | Boutiques adaptées | Manquants |
| --- | ---: | ---: | ---: | ---: |
| Villes de Kanto et Plateau Indigo | 92 | 84 | 8 | 0 |
| Routes de Kanto | 27 | 26 | 0 | 1 |
| Îles Sevii et leurs routes | 48 | 44 | 4 | 0 |
| Total | 167 | 154 | 12 | 1 |

## Poste est de la Route 2

La [Route 2 de Rouge Feu](https://github.com/pret/pokefirered/blob/master/data/maps/Route2/map.json) possède deux accès au [poste est](https://github.com/pret/pokefirered/blob/master/data/maps/Route2_EastBuilding/map.json). Le bâtiment relie les deux côtés du sentier. La [Route 2 de Kenon](plans/route-2.json) laisse le passage ouvert. La maison 441 et les portiques 793 et 794 de la Forêt de Jade sont distincts de ce poste.

## Adaptations et exclusions

- Les Centres Pokémon de la version 5G intègrent le comptoir de vente. Les anciennes boutiques séparées correspondent à des maisons à Jadielle, Argenta, Azuria, Lavanville, Carmin sur Mer, Parmanie et Safrania, ainsi que sur les îles 3, 4, 6 et 7. À Cramois’Île, la [maison](plans/cramois-ile-maison.json) et la [boutique du scénario](plans/cramois-boutique.json) coexistent. Le grand magasin de Céladopole reste indépendant.
- Les quatre cartes nommées `UnusedHouse` des Routes 6, 19, 23 et de l’Île 7 sont exclues.
- Les donjons, les zones spéciales et les salles multijoueurs appartiennent à d’autres groupes. Ils ne sont pas inclus dans ces totaux.
