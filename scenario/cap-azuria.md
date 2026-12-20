# Cap d'Azuria · Routes 24 et 25

## Pont Pépite

- Après le [duel d'Azuria](azuria.md), cinq dresseurs jalonnent le pont. Dans `scripts/Route24.asm`, `Route24DefaultScript` surveille (10, 15) et `EVENT_GOT_NUGGET`. Le jeu compte sur la disposition du pont pour imposer les combats. Un autre dresseur se trouve hors de cette série.
- Dans `Route24CooltrainerM1Text`, le recruteur offre une Pépite. Si le sac est plein, `EVENT_NUGGET_REWARD_AVAILABLE` fait reculer le joueur d'une case. Après réussite, le jeu pose `EVENT_GOT_NUGGET` puis lance le combat contre Ekans et Zubat niveau 15, sixième équipe de `RocketData` dans `data/trainers/parties.asm`.
- Une défaite laisse la Pépite acquise. Le déclencheur ne rejoue pas le combat. Seule la victoire pose `EVENT_BEAT_ROUTE24_ROCKET`. Éviter de conditionner l'accès à Léo à ce dernier état.
- **Anglais** — `text/Route24.asm` → [`_Route24CooltrainerM1NoRoomText`](cartes/Route24.md#route24cooltrainerm1noroomtext), [`_Route24CooltrainerM1JoinTeamRocketText`](cartes/Route24.md#route24cooltrainerm1jointeamrockettext).
- **5G** — Vérifier les lignes de vue sur le [pont](../maps/plans/route-24.json), puis les neuf dresseurs de `scripts/Route25.asm` sur la [Route 25](../maps/plans/route-25.json). La CT de Seismic Toss est facultative.

## Maison de Léo

1. Dans `scripts/BillsHouse.asm`, les deux réponses mènent à la machine. Le refus ajoute une réplique. La première forme de Léo disparaît à l'entrée de la cabine. `EVENT_BILL_SAID_USE_CELL_SEPARATOR` autorise le PC.
2. Dans `engine/events/hidden_events/bills_house_pc.asm`, le joueur doit regarder vers le haut devant le PC. L'activation pose `EVENT_USED_CELL_SEPARATOR_ON_BILL`. Léo réapparaît sous forme humaine. `BillsHouseCleanupScript` pose `EVENT_MET_BILL` et `EVENT_MET_BILL_2`.
3. Reparler à Léo. `BillsHouseBillSSTicketText` remet `S_S_TICKET` pour l'Océane. Un sac plein laisse Léo disponible et le garde en place. Le succès pose `EVENT_GOT_SS_TICKET` et déplace le garde de la [maison cambriolée](azuria.md#maison-cambriolée).
4. En ressortant, `Route25ToggleBillsScript` dans `scripts/Route25.asm` rétablit la première forme si la séparation reste inachevée. Après obtention du billet, il masque le recruteur du pont, change la position de Léo et pose `EVENT_LEFT_BILLS_HOUSE_AFTER_HELPING`. Le PC permet alors de consulter sa collection.

- **Anglais** — `text/BillsHouse.asm` → [`_BillsHouseBillNoYouGottaHelpText`](cartes/BillsHouse.md#billshousebillnoyougottahelptext), [`_BillsHouseBillUseSeparationSystemText`](cartes/BillsHouse.md#billshousebilluseseparationsystemtext), [`_SSTicketNoRoomText`](cartes/BillsHouse.md#ssticketnoroomtext), [`_SSTicketReceivedText`](cartes/BillsHouse.md#ssticketreceivedtext).
- **5G** — Comparer `data/maps/Route25_SeaCottage/map.json` et la [maison locale](../maps/plans/route-25-maison.json). Tester une sortie avant le PC, après la séparation et après le billet. Contrôler à chaque retour la forme de Léo, l'accès au PC et l'absence de second billet.

## Fiches de référence 1G

[BillsHouse](cartes/BillsHouse.md) · [Route24](cartes/Route24.md) · [Route25](cartes/Route25.md)
