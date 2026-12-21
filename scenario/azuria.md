# Azuria · Cerulean City

## Deux parcours indépendants

- **Arène** — Dans `scripts/CeruleanGym.asm`, `CeruleanGymMistyPostBattleScript` valide la victoire contre Ondine, accorde le badge et désactive les deux autres combats de l'arène. `MistyData` dans `data/trainers/parties.asm` donne Staryu 18 et Starmie 21. Si le sac est plein, `EVENT_BEAT_MISTY` reste acquis et `EVENT_GOT_TM11` attend la remise de BubbleBeam. Le badge autorise Coupe hors combat une fois la capacité obtenue.
- **Pont nord** — Dans `scripts/CeruleanCity.asm`, `CeruleanCityCoords2` surveille (20, 6) et (21, 6), indépendamment du badge. Le rival arrive en face du joueur. `Rival1Data` donne Pidgeotto 18, Abra 15, Rattata 15 et son starter 17. Une défaite laisse la rencontre disponible. La victoire pose `EVENT_BEAT_CERULEAN_RIVAL` avant son départ vers le sud. Continuer vers [le cap](cap-azuria.md).
- **Anglais** — `text/CeruleanGym.asm` → [`_CeruleanGymMistyCascadeBadgeInfoText`](cartes/CeruleanGym.md#ceruleangymmistycascadebadgeinfotext), [`_CeruleanGymMistyTM11NoRoomText`](cartes/CeruleanGym.md#ceruleangymmistytm11noroomtext). `text/CeruleanCity.asm` → [`_CeruleanCityRivalPreBattleText`](cartes/CeruleanCity.md#ceruleancityrivalprebattletext), [`_CeruleanCityRivalIWentToBillsText`](cartes/CeruleanCity.md#ceruleancityrivaliwenttobillstext).

## Maison cambriolée

1. La remise réussie du [billet de Léo](cap-azuria.md#maison-de-léo) déplace le garde. Traverser la maison par le trou du mur nord, décrit dans `data/maps/objects/CeruleanTrashedHouse.asm`.
2. Dans `scripts/CeruleanCity.asm`, `CeruleanCityCoords1` couvre les deux approches du voleur. Son équipe est Machop et Drowzee niveau 17, cinquième équipe de `RocketData`. Une victoire pose `EVENT_BEAT_CERULEAN_ROCKET_THIEF` avant le don de la CT28 (Dig, Tunnel).
3. Si le sac est plein, reparler au voleur sans refaire le combat. Après réception, `CeruleanHideRocket` dans `scripts/CeruleanCity_2.asm` le masque. Dans `scripts/CeruleanTrashedHouse.asm`, le propriétaire teste la présence de `TM_DIG` dans le sac sans la reprendre.
4. Le chemin dessert le sud vers la Route 5 et l'est vers la Route 9. Tester le détour avant et après l'obtention de Coupe.

- **Anglais** — `text/CeruleanCity.asm` → [`_CeruleanCityRocketTM28NoRoomText`](cartes/CeruleanCity.md#ceruleancityrockettm28noroomtext), [`_CeruleanCityRocketReceivedTM28Text`](cartes/CeruleanCity.md#ceruleancityrocketreceivedtm28text). `text/CeruleanTrashedHouse.asm` → [`_CeruleanTrashedHouseFishingGuruWhatsLostIsLostText`](cartes/CeruleanTrashedHouse.md#ceruleantrashedhousefishingguruwhatslostislosttext).
- **5G** — La [maison cambriolée](../maps/plans/azuria-maison-cambriolee.json) est en zone 461. Vérifier la porte arrière, les deux approches, la défaite et le rechargement après chaque étape.

## Adaptation 5G

[Scènes](../mods/kanto/cerulean.lua) · [Champs sauvegardés](../mods/kanto/cerulean_fields.lua) · [Tests Lua](../mods/kanto/tests/cerulean.lua)

- **Pont** — La zone 458 a pour origine (128, 64) dans la matrice 281. Les trois voies du [plan actuel](../maps/plans/azuria.json) déclenchent le duel en x = 167 à 169, z = 67. Le rival part de (168, 64), rejoint la voie du joueur et repart vers le sud après la victoire. Seule la victoire valide `beatCeruleanRival`. En l’absence du [choix initial](rival.md#risque-de-sauvegarde-5g) dans une ancienne sauvegarde, le joueur indique son premier partenaire avant le duel. Ce choix persiste dans `starterChoice1g`.
- **Arène** — En zone 464, les deux dresseurs surveillent les passerelles vers l’est. La victoire contre Ondine valide `beatMisty` et leurs deux indicateurs. Le badge Cascade utilise l’index 1. La remise reprend sans nouveau duel en cas de refus du badge ou de manque de place pour la CT11. L’indicateur `gotTM11` empêche un deuxième don.
- **Maison** — Le policier passe de (175, 75) à (176, 75) au retour en ville après la remise du billet (`gotSSTicket`). En zone 461, le propriétaire en (4, 5) consulte le sac et l’habitante en (10, 8) indique le mur nord. Dehors, le voleur attend en (178, 69). Marcher en (178, 68) ou (178, 70) lance la confrontation. Après la victoire, `beatCeruleanThief` permet de réclamer la CT28 en parlant au voleur si le sac était plein. Il disparaît après la remise (`gotTM28`).
- **Combats et graphismes** — Le [script de duel](../mods/kanto/pewter_npcs.lua) choisit pour les dresseurs ordinaires une ligne de Noir selon la taille de l’équipe (26, 33, 34 ou 42). Le moteur choisit le bandeau avant de recevoir les données du mod. Les anciennes lignes 56 et 57 affichaient Cheren. Le rival réutilise Blue. La [planche d’Ondine](../maps/plans/ondine.png) fournit le sprite de terrain 194, le bandeau VS de la ligne 12 et le portrait de combat de la classe 11. Le voleur utilise le sprite Rocket 109 et le portrait de la classe 39.
- **Contrôles** — Dans Eidos, avec des départs de test séparés, le rival a été battu depuis (168, 68), Ondine a donné le badge et la CT11, puis le voleur a remis la CT28 après l’approche sud. Les deux positions du garde et les deux habitants ont été contrôlés. Les tests Lua simulent les trois starters et voies du pont, la récupération du choix initial, les défaites, les deux approches du Rocket, les reprises après rechargement et les dons uniques. Restent à parcourir en jeu les voies latérales, les passerelles de l’arène et le trajet continu depuis le cap à travers la maison.

## Retours facultatifs

- Dans `scripts/BikeShop.asm`, `BikeShopClerkText` échange le bon du Fan Club de Carmin sur Mer contre la bicyclette. Le bon disparaît seulement après un don réussi. Vérifier le retour avec le sac plein et l'état `EVENT_GOT_BICYCLE`. Voir `text/BikeShop.asm` → [`_BikeShopExchangedVoucherText`](cartes/BikeShop.md#bikeshopexchangedvouchertext).
- Dans `scripts/CeruleanTradeHouse.asm`, un habitant propose Jynx contre Poliwhirl. Voir `data/events/trades.asm`. La Grotte Azurée relève de l'après-Ligue.

## Fiches de référence 1G

[BikeShop](cartes/BikeShop.md) · [CeruleanBadgeHouse](cartes/CeruleanBadgeHouse.md) · [CeruleanCity](cartes/CeruleanCity.md) · [CeruleanGym](cartes/CeruleanGym.md) · [CeruleanMart](cartes/CeruleanMart.md) · [CeruleanPokecenter](cartes/CeruleanPokecenter.md) · [CeruleanTradeHouse](cartes/CeruleanTradeHouse.md) · [CeruleanTrashedHouse](cartes/CeruleanTrashedHouse.md)
