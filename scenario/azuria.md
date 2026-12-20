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
- **5G** — La [maison cambriolée](../maps/plans/azuria-maison-cambriolee.json) est en zone 461. Vérifier la porte arrière, les deux approches, la défaite et le rechargement après chaque étape. Le [plan local](../maps/README.md#azuria) signale que l'arène et les cycles restent à programmer.

## Retours facultatifs

- Dans `scripts/BikeShop.asm`, `BikeShopClerkText` échange le bon du Fan Club de Carmin sur Mer contre la bicyclette. Le bon disparaît seulement après un don réussi. Vérifier le retour avec le sac plein et l'état `EVENT_GOT_BICYCLE`. Voir `text/BikeShop.asm` → [`_BikeShopExchangedVoucherText`](cartes/BikeShop.md#bikeshopexchangedvouchertext).
- Dans `scripts/CeruleanTradeHouse.asm`, un habitant propose Jynx contre Poliwhirl. Voir `data/events/trades.asm`. La Grotte Azurée relève de l'après-Ligue.

## Fiches de référence 1G

[BikeShop](cartes/BikeShop.md) · [CeruleanBadgeHouse](cartes/CeruleanBadgeHouse.md) · [CeruleanCity](cartes/CeruleanCity.md) · [CeruleanGym](cartes/CeruleanGym.md) · [CeruleanMart](cartes/CeruleanMart.md) · [CeruleanPokecenter](cartes/CeruleanPokecenter.md) · [CeruleanTradeHouse](cartes/CeruleanTradeHouse.md) · [CeruleanTrashedHouse](cartes/CeruleanTrashedHouse.md)
