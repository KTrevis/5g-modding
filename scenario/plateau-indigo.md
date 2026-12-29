# Plateau Indigo

Le hall 755 relie le Plateau à la salle d’Olga (756). Dans Rouge, le script
`scripts/IndigoPlateauLobby.asm` (`IndigoPlateauLobby_Script`) réinitialise le
Conseil 4 au retour. Pour la disposition, voir le passage vers
`MAP_POKEMON_LEAGUE_LORELEIS_ROOM` dans
`pokefirered/data/maps/IndigoPlateau_PokemonCenter_1F/map.json`.

## Red avant Olga

Cet ajout de Kanto se déroule dans le hall, avant le début de la série.
Le joueur en (11, 9) présente ses huit badges et accepte de participer avec
une équipe. Red sort de la porte en (11, 7) et s’arrête en (11, 8).
Sa défaite contre Blue est révélée plus tard par Blue dans la salle du Maître.

- Refus ou échec du lancement du combat → inscription disponible.
- Victoire → Red se retourne vers la porte, contourne le joueur et repart.
- Défaite ou match nul → retour normal après défaite.
- Les deux issues du combat enregistrent `foughtRedLeague`. Red ne soigne
  pas l’équipe. Le joueur peut rejoindre l’infirmière et doit confirmer à
  nouveau pour lancer la série. La porte reste fermée jusque-là.
- Les anciens Maîtres et les séries déjà commencées ne sont pas interrompus.

Le choix du starter est celui de Bourg Palette. Voir `mods/kanto/red_duel.lua`
pour les trois équipes et `mods/kanto/tests/plateau.lua` et
`mods/kanto/tests/champion.lua` pour les variantes simulées.
