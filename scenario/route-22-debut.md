# Route 22 · Premier duel facultatif

## Fenêtre de disponibilité

- Dans `scripts/OaksLab.asm`, `OaksLabRivalLeavesWithPokedexScript` active `EVENT_1ST_ROUTE22_RIVAL_BATTLE` et `EVENT_ROUTE22_RIVAL_WANTS_BATTLE` après la [livraison](bourg-palette.md#livraison).
- Dans `scripts/Route22.asm`, `Route22DefaultScript` surveille (29, 4) et (29, 5). Le point d'entrée détermine la sortie du rival. L'équipe dépend du starter du laboratoire. Voir `data/trainers/parties.asm` → `Rival1Data`, Pidgey niveau 9 puis starter niveau 8.
- Une défaite réinitialise le script sans valider le duel. Une victoire pose `EVENT_BEAT_ROUTE22_RIVAL_1ST_BATTLE`. À la sortie, le rival disparaît et les deux états d'activation sont effacés.
- Même si le joueur ignore ce duel, [Pierre](argenta.md) ferme définitivement cette première fenêtre. Le duel de fin de jeu dépend de `EVENT_2ND_ROUTE22_RIVAL_BATTLE`.

## Conséquence au laboratoire

Dans `scripts/OaksLab.asm`, `OaksLabOak1Text` peut offrir cinq Poké Balls après cette victoire si le joueur a enregistré moins de deux espèces obtenues et ne porte aucune Poké Ball ordinaire. Le script teste et pose `EVENT_GOT_POKEBALLS_FROM_OAK` avant le don. Vérifier le sac plein et le retour ultérieur au laboratoire.

- **Anglais** — `text/Route22.asm` → [`_Route22RivalBeforeBattleText1`](cartes/Route22.md#route22rivalbeforebattletext1), [`_Route22RivalAfterBattleText1`](cartes/Route22.md#route22rivalafterbattletext1).
- **Mod 5G** — La [Route 22](route-22.md) est raccordée. Au retour au laboratoire, Chen offre cinq Poké Balls en une seule opération. Le champ `oakBalls` est enregistré après réussite afin de permettre un nouvel essai si le sac est plein. L’évaluation utilise les espèces obtenues, sans compteur des espèces vues.

## Fiches de référence 1G

[Route22](cartes/Route22.md)
