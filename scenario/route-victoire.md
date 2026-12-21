# Retour à Jadielle et Route Victoire

## Huitième badge

1. Dans `scripts/ViridianCity.asm`, `ViridianCityCheckGymOpenScript` compare le masque des badges à celui des sept premiers. Une fois `EVENT_VIRIDIAN_GYM_OPEN` posé, le contrôle ne referme plus la porte. Vérifier la case de sortie forcée sur le [plan 5G](../maps/plans/jadielle.json).
2. Dans [l'arène](../maps/plans/jadielle-arene.json), les flèches imposent des déplacements. Voir `scripts/ViridianGym.asm` → `ViridianGymArrowTilePlayerMovement`. Le dernier groupe de `GiovanniData` dans `data/trainers/parties.asm` correspond au combat de l'arène.
3. Une défaite quitte `ViridianGymGiovanniPostBattle` sans récompense. Après victoire, `ViridianGymReceiveTM27` valide le badge Terre, désactive les huit dresseurs et prépare le rival sur la Route 22, même si le sac est plein.
4. Si `EVENT_GOT_TM27` manque, reparler au champion relance le don. Une fois la CT obtenue, l'entretien suivant déclenche son départ. La routine de don réactive aussi le rival. Tester un retrait tardif de la CT après le duel pour repérer une répétition involontaire.

Anglais dans `text/ViridianGym.asm` — [`_ViridianGymGiovanniPreBattleText`](cartes/ViridianGym.md#viridiangymgiovanniprebattletext), [`_ViridianGymGiovanniTM27NoRoomText`](cartes/ViridianGym.md#viridiangymgiovannitm27noroomtext), [`_ViridianGymGiovanniPostBattleAdviceText`](cartes/ViridianGym.md#viridiangymgiovannipostbattleadvicetext).

## Route 22 et contrôles

Les fiches de la [Route 22 et du poste](route-22.md) et de la [Route 23](route-23.md) détaillent les coordonnées propres au mod et les vérifications en jeu.

- `scripts/Route22.asm` → `Route22DefaultScript`. Les deux cases (29, 4) et (29, 5) sont communes au [premier duel](route-22-debut.md) et au second. La seconde scène dépend de `EVENT_ROUTE22_RIVAL_WANTS_BATTLE` et de `EVENT_2ND_ROUTE22_RIVAL_BATTLE`, indépendamment de la victoire facultative.
- `Route22Rival2AfterBattleScript` revient à l'attente après une défaite. Une victoire pose `EVENT_BEAT_ROUTE22_RIVAL_2ND_BATTLE`. Après la sortie, le rival disparaît et les deux conditions de déclenchement sont effacées. Voir [les variantes](rival.md) et `text/Route22.asm` → [`_Route22RivalBeforeBattleText2`](cartes/Route22.md#route22rivalbeforebattletext2), [`_Route22RivalAfterBattleText2`](cartes/Route22.md#route22rivalafterbattletext2).
- `scripts/Route22Gate.asm` → `Route22GateGuardText` contrôle le badge Roche. Les gardes de `scripts/Route23.asm` contrôlent ensuite Cascade, Foudre, Prisme, Âme, Marais, Volcan et Terre. Les contrôles réussis ont leurs propres indicateurs. Le trajet inclut une traversée avec Surf.
- Anglais — `text/Route22Gate.asm` → [`_Route22GateGuardNoBoulderbadgeText`](cartes/Route22Gate.md#route22gateguardnoboulderbadgetext). Dans `text/Route23.asm`, [`_Route23YouDontHaveTheBadgeYetText`](cartes/Route23.md#route23youdonthavethebadgeyettext) et [`_Route23OhThatIsTheBadgeText`](cartes/Route23.md#route23ohthatisthebadgetext) utilisent le nom du badge en cours.

## Route Victoire

La [fiche des trois étages](victoire-etages.md) décrit les quatre dalles, la chute du rocher, les retours et les tests dans Eidos.

| Étage | Lecture 1G | État à observer |
| --- | --- | --- |
| RDC | `scripts/VictoryRoad1F.asm` | Force permet de pousser le rocher sur la dalle. Le passage change selon `EVENT_VICTORY_ROAD_1_BOULDER_ON_SWITCH`. |
| 1er | `scripts/VictoryRoad2F.asm` | Deux interrupteurs commandent les obstacles. `VictoryRoad2FResetBoulderEventScript` réinitialise celui du RDC. |
| 2e | `scripts/VictoryRoad3F.asm` | Le rocher tombé disparaît en haut et apparaît en dessous. Vérifier les deux étages avant de réinitialiser la salle. |

`Route23SetVictoryRoadBoulders` remet les étages supérieurs à zéro au chargement de la Route 23. Vérifier la sortie, la rentrée et le retour depuis le [Plateau Indigo](ligue.md). Ne pas traiter ces dalles comme des badges permanents.

**Détour facultatif** — Sulfura se trouve au 1er étage en 1G. Voir `data/maps/objects/VictoryRoad2F.asm` (niveau 50), `EVENT_BEAT_MOLTRES` et `text/VictoryRoad2F.asm` → [`_VictoryRoad2FMoltresBattleText`](cartes/VictoryRoad2F.md#victoryroad2fmoltresbattletext). Conserver cette distinction avec le placement 3G.

**Contrôles 5G** — tester les deux lignes du rival, le refus de chaque garde, le retour sur un contrôle validé et une sauvegarde après la chute du rocher. Les fiches de chaque zone indiquent les coordonnées propres au mod.

## Fiches de référence 1G

[Route22](cartes/Route22.md) · [Route22Gate](cartes/Route22Gate.md) · [Route23](cartes/Route23.md) · [VictoryRoad1F](cartes/VictoryRoad1F.md) · [VictoryRoad2F](cartes/VictoryRoad2F.md) · [VictoryRoad3F](cartes/VictoryRoad3F.md) · [ViridianGym](cartes/ViridianGym.md)
