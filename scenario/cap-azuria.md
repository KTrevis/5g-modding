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

## Adaptation 5G

Le [script du cap](../mods/kanto/cape.lua) et ses [champs de sauvegarde](../mods/kanto/cape_fields.lua) utilisent les coordonnées de la matrice 281 pour les deux routes et de la matrice 297 pour la maison. Les dialogues anglais sont adaptés. Les équipes suivent les fiches [Route 24](cartes/Route24.md) et [Route 25](cartes/Route25.md), avec les talents et capacités du moteur 5G. Les lignes de duel 26, 33, 34 et 42 donnent respectivement une, deux, trois et quatre places. Les anciennes lignes 60 et 65 déclenchaient le bandeau de Bianca.

- Sur la Route 24, les cinq dresseurs surveillent chacun les deux autres colonnes du pont. Le sixième se tient dans les herbes à l’ouest. Chaque victoire persiste séparément. Le recruteur en (169, 38) remet la Pépite avant le combat. Le sac plein fait reculer le joueur qui vient de marcher devant lui. Le billet reste accessible en cas de défaite. La CT45 se trouve en (168, 27).
- Sur la Route 25, les neuf dresseurs occupent les cases adaptées du plan de Rouge Feu. Les directions et portées fixes évitent de traverser les buissons. La CT19 se trouve en (207, 25). Le panneau devant la maison est en (229, 27).
- Dans la maison, Léo commence en (12, 8). Le script utilise le Mélofée natif 4132 pour sa forme transformée et le sprite HGSS 118 pour sa forme humaine. Léo entre dans la cabine de droite. Le joueur se place en (6, 8), face au nord, et active le PC en (6, 7). Léo ressort par la gauche, contourne la table et attend en (9, 8). Les cabines restent fixes.
- Le champ `billStage` passe de la valeur absente à `machine`, puis `human`. Revenir sur la Route 25 avant la séparation annule la première étape. Après la séparation, le joueur peut revenir chercher le billet. Seul un ajout réussi au sac valide `gotSSTicket`, lu par le [garde d’Azuria](../mods/kanto/cerulean.lua).
- Au retour sur la Route 25 avec le billet, `billStage` passe à `returned`. Le recruteur disparaît et Léo reprend sa place en (12, 8). Son PC propose quatre fiches textuelles sur Évoli et ses évolutions. La consultation directe du Pokédex reste indisponible.

## Vérification

- La [simulation Lua](../mods/kanto/tests/cape.lua) teste les seize équipes, les deux issues du combat contre le recruteur, le sac plein, les deux réponses à Léo, les sorties et reprises, la direction du joueur au PC, la remise unique du billet et la collection. Lancer `lua mods/kanto/tests/cape.lua` depuis la racine.
- Dans Eidos, des essais séparés ont confirmé la victoire contre le premier dresseur et contre le recruteur, la Pépite, la présence des neuf dresseurs de la Route 25, les deux formes de Léo, le passage par les cabines et la remise du billet. Les essais de la maison ont démarré à chaque étape sur une copie de sauvegarde.
- À vérifier en jeu, la traversée continue du pont à la maison, les autres équipes, les reprises après défaite et le retour depuis la maison jusqu’au garde. Les scripts ne posent aucun verrou supplémentaire entre le rival, le pont et Léo.

## Fiches de référence 1G

[BillsHouse](cartes/BillsHouse.md) · [Route24](cartes/Route24.md) · [Route25](cartes/Route25.md)
