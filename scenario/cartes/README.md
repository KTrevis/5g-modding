# Cartes et dialogues anglais

[Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Les 223 cartes sont classées par étape. Chaque fiche associe les acteurs aux identifiants du script, puis donne les répliques en anglais. La recherche d'un identifiant dans la page permet de passer du tableau au texte. Les labels de combat distinguent notamment l'approche, la fin du combat et la conversation suivante.

Les 2 444 entrées proviennent de `text/*.asm` et de `data/text/text_1.asm` à `text_7.asm` de Rouge/Bleu sur Game Boy. Trois sont vides dans les sources. Les variantes inutilisées restent consultables. Les références en ligne pointent vers la révision indiquée dans le parcours.

Les paragraphes et les lignes du jeu sont conservés pour la lecture. `#` devient `POKé`. Les marqueurs de fin sont retirés. Les noms et les valeurs calculées restent entre chevrons, par exemple `<PLAYER>`, `<RIVAL>` ou `<wNameBuffer>`. Pour le Lua, laisser le moteur gérer les retours à la ligne. Le bloc `_ContCharText` contient uniquement la commande de défilement `<_CONT>`.

Pour suivre une scène, partir du tableau des acteurs, puis chercher le nom de la routine dans les conditions. Le lien d'une routine à variantes mène à une première réplique. Les autres choix figurent dans les lignes de cette routine. Exemple avec la [boutique de Jadielle](ViridianMart.md) et le [colis](ViridianMart.md#viridianmartclerkparcelquesttext).

Les tableaux reposent sur la lecture statique des sources. Les repères suivent l'ordre du fichier. Deux actions sur la même ligne peuvent appartenir à des branches différentes. Ils ne prouvent pas qu'une branche est accessible. Les scripts partagés et les échanges sont regroupés ci-dessous. Le catalogue ne couvre pas toutes les chaînes d'interface ni les notices du Pokédex.

## Textes communs

- [Gardes de Safrania](SaffronGates.md) · 4 entrées
- [Évaluations du Pokédex](pokedex_ratings.md) · 17 entrées
- [Assistants, objets et pêche](text_1.md) · 20 entrées
- [Prologue, décors, PC, combats et casino](text_2.md) · 281 entrées
- [Sauvegarde, évolutions et altérations](text_3.md) · 63 entrées
- [Boutiques, soins, capacités et câble](text_4.md) · 34 entrées
- [Terrain, badges et boîtes](text_5.md) · 17 entrées
- [Objets, capture et terrain](text_6.md) · 38 entrées
- [Échanges, bicyclette et Coupe](text_7.md) · 29 entrées
- [Choix et menus de dialogue](choix.md)

## Bourg Palette

[Fiche de progression](../bourg-palette.md)

[BluesHouse](BluesHouse.md) · [OaksLab](OaksLab.md) · [PalletTown](PalletTown.md) · [RedsHouse1F](RedsHouse1F.md) · [RedsHouse2F](RedsHouse2F.md)

## Jadielle

[Fiche de progression](../jadielle.md)

[ViridianCity](ViridianCity.md) · [ViridianMart](ViridianMart.md) · [ViridianNicknameHouse](ViridianNicknameHouse.md) · [ViridianPokecenter](ViridianPokecenter.md) · [ViridianSchoolHouse](ViridianSchoolHouse.md)

## Route 1

[Fiche de progression](../route-1.md)

[Route1](Route1.md)

## Route 2, Forêt de Jade et Argenta

[Fiche de progression](../argenta.md)

[Museum1F](Museum1F.md) · [Museum2F](Museum2F.md) · [PewterCity](PewterCity.md) · [PewterGym](PewterGym.md) · [PewterMart](PewterMart.md) · [PewterNidoranHouse](PewterNidoranHouse.md) · [PewterPokecenter](PewterPokecenter.md) · [PewterSpeechHouse](PewterSpeechHouse.md) · [Route2](Route2.md) · [Route2Gate](Route2Gate.md) · [Route2TradeHouse](Route2TradeHouse.md) · [ViridianForest](ViridianForest.md) · [ViridianForestNorthGate](ViridianForestNorthGate.md) · [ViridianForestSouthGate](ViridianForestSouthGate.md)

## Routes 3 et 4

[Fiche de progression](../mont-selenite.md)

[MtMoon1F](MtMoon1F.md) · [MtMoonB1F](MtMoonB1F.md) · [MtMoonB2F](MtMoonB2F.md) · [MtMoonPokecenter](MtMoonPokecenter.md) · [Route3](Route3.md) · [Route4](Route4.md)

## Azuria

[Fiche de progression](../azuria.md)

[BikeShop](BikeShop.md) · [CeruleanBadgeHouse](CeruleanBadgeHouse.md) · [CeruleanCity](CeruleanCity.md) · [CeruleanGym](CeruleanGym.md) · [CeruleanMart](CeruleanMart.md) · [CeruleanPokecenter](CeruleanPokecenter.md) · [CeruleanTradeHouse](CeruleanTradeHouse.md) · [CeruleanTrashedHouse](CeruleanTrashedHouse.md)

## Cap d'Azuria

[Fiche de progression](../cap-azuria.md)

[BillsHouse](BillsHouse.md) · [Route24](Route24.md) · [Route25](Route25.md)

## Routes 5 à 8

[Fiche de progression](../passages.md)

[Daycare](Daycare.md) · [Route5](Route5.md) · [Route5Gate](Route5Gate.md) · [Route6](Route6.md) · [Route6Gate](Route6Gate.md) · [Route7](Route7.md) · [Route7Gate](Route7Gate.md) · [Route8](Route8.md) · [Route8Gate](Route8Gate.md) · [UndergroundPathNorthSouth](UndergroundPathNorthSouth.md) · [UndergroundPathRoute5](UndergroundPathRoute5.md) · [UndergroundPathRoute6](UndergroundPathRoute6.md) · [UndergroundPathRoute7](UndergroundPathRoute7.md) · [UndergroundPathRoute7Copy](UndergroundPathRoute7Copy.md) · [UndergroundPathRoute8](UndergroundPathRoute8.md) · [UndergroundPathWestEast](UndergroundPathWestEast.md)

## Carmin sur Mer

[Fiche de progression](../carmin.md)

[PokemonFanClub](PokemonFanClub.md) · [SSAnne1F](SSAnne1F.md) · [SSAnne1FRooms](SSAnne1FRooms.md) · [SSAnne2F](SSAnne2F.md) · [SSAnne2FRooms](SSAnne2FRooms.md) · [SSAnne3F](SSAnne3F.md) · [SSAnneB1F](SSAnneB1F.md) · [SSAnneB1FRooms](SSAnneB1FRooms.md) · [SSAnneBow](SSAnneBow.md) · [SSAnneCaptainsRoom](SSAnneCaptainsRoom.md) · [SSAnneKitchen](SSAnneKitchen.md) · [VermilionCity](VermilionCity.md) · [VermilionDock](VermilionDock.md) · [VermilionGym](VermilionGym.md) · [VermilionMart](VermilionMart.md) · [VermilionOldRodHouse](VermilionOldRodHouse.md) · [VermilionPidgeyHouse](VermilionPidgeyHouse.md) · [VermilionPokecenter](VermilionPokecenter.md) · [VermilionTradeHouse](VermilionTradeHouse.md)

## Route 11, Cave Taupiqueur et traversée de la Grotte

[Fiche de progression](../grotte.md)

[DiglettsCave](DiglettsCave.md) · [DiglettsCaveRoute2](DiglettsCaveRoute2.md) · [DiglettsCaveRoute11](DiglettsCaveRoute11.md) · [PowerPlant](PowerPlant.md) · [RockTunnel1F](RockTunnel1F.md) · [RockTunnelB1F](RockTunnelB1F.md) · [RockTunnelPokecenter](RockTunnelPokecenter.md) · [Route9](Route9.md) · [Route10](Route10.md) · [Route11](Route11.md) · [Route11Gate1F](Route11Gate1F.md) · [Route11Gate2F](Route11Gate2F.md)

## Céladopole

[Fiche de progression](../celadopole.md)

[CeladonChiefHouse](CeladonChiefHouse.md) · [CeladonCity](CeladonCity.md) · [CeladonDiner](CeladonDiner.md) · [CeladonGym](CeladonGym.md) · [CeladonHotel](CeladonHotel.md) · [CeladonMansion1F](CeladonMansion1F.md) · [CeladonMansion2F](CeladonMansion2F.md) · [CeladonMansion3F](CeladonMansion3F.md) · [CeladonMansionRoof](CeladonMansionRoof.md) · [CeladonMansionRoofHouse](CeladonMansionRoofHouse.md) · [CeladonMart1F](CeladonMart1F.md) · [CeladonMart2F](CeladonMart2F.md) · [CeladonMart3F](CeladonMart3F.md) · [CeladonMart4F](CeladonMart4F.md) · [CeladonMart5F](CeladonMart5F.md) · [CeladonMartElevator](CeladonMartElevator.md) · [CeladonMartRoof](CeladonMartRoof.md) · [CeladonPokecenter](CeladonPokecenter.md) · [GameCorner](GameCorner.md) · [GameCornerPrizeRoom](GameCornerPrizeRoom.md) · [RocketHideoutB1F](RocketHideoutB1F.md) · [RocketHideoutB2F](RocketHideoutB2F.md) · [RocketHideoutB3F](RocketHideoutB3F.md) · [RocketHideoutB4F](RocketHideoutB4F.md) · [RocketHideoutElevator](RocketHideoutElevator.md)

## Lavanville

[Fiche de progression](../lavanville.md)

[LavenderCuboneHouse](LavenderCuboneHouse.md) · [LavenderMart](LavenderMart.md) · [LavenderPokecenter](LavenderPokecenter.md) · [LavenderTown](LavenderTown.md) · [MrFujisHouse](MrFujisHouse.md) · [NameRatersHouse](NameRatersHouse.md) · [PokemonTower1F](PokemonTower1F.md) · [PokemonTower2F](PokemonTower2F.md) · [PokemonTower3F](PokemonTower3F.md) · [PokemonTower4F](PokemonTower4F.md) · [PokemonTower5F](PokemonTower5F.md) · [PokemonTower6F](PokemonTower6F.md) · [PokemonTower7F](PokemonTower7F.md)

## Safrania

[Fiche de progression](../safrania.md)

[CopycatsHouse1F](CopycatsHouse1F.md) · [CopycatsHouse2F](CopycatsHouse2F.md) · [FightingDojo](FightingDojo.md) · [MrPsychicsHouse](MrPsychicsHouse.md) · [SaffronCity](SaffronCity.md) · [SaffronGym](SaffronGym.md) · [SaffronMart](SaffronMart.md) · [SaffronPidgeyHouse](SaffronPidgeyHouse.md) · [SaffronPokecenter](SaffronPokecenter.md) · [SilphCo1F](SilphCo1F.md) · [SilphCo2F](SilphCo2F.md) · [SilphCo3F](SilphCo3F.md) · [SilphCo4F](SilphCo4F.md) · [SilphCo5F](SilphCo5F.md) · [SilphCo6F](SilphCo6F.md) · [SilphCo7F](SilphCo7F.md) · [SilphCo8F](SilphCo8F.md) · [SilphCo9F](SilphCo9F.md) · [SilphCo10F](SilphCo10F.md) · [SilphCo11F](SilphCo11F.md) · [SilphCoElevator](SilphCoElevator.md)

## Vers Parmanie

[Fiche de progression](../routes-12-18.md)

[Route12](Route12.md) · [Route12Gate1F](Route12Gate1F.md) · [Route12Gate2F](Route12Gate2F.md) · [Route12SuperRodHouse](Route12SuperRodHouse.md) · [Route13](Route13.md) · [Route14](Route14.md) · [Route15](Route15.md) · [Route15Gate1F](Route15Gate1F.md) · [Route15Gate2F](Route15Gate2F.md) · [Route16](Route16.md) · [Route16FlyHouse](Route16FlyHouse.md) · [Route16Gate1F](Route16Gate1F.md) · [Route16Gate2F](Route16Gate2F.md) · [Route17](Route17.md) · [Route18](Route18.md) · [Route18Gate1F](Route18Gate1F.md) · [Route18Gate2F](Route18Gate2F.md)

## Parmanie

[Fiche de progression](../parmanie.md)

[FuchsiaBillsGrandpasHouse](FuchsiaBillsGrandpasHouse.md) · [FuchsiaCity](FuchsiaCity.md) · [FuchsiaGoodRodHouse](FuchsiaGoodRodHouse.md) · [FuchsiaGym](FuchsiaGym.md) · [FuchsiaMart](FuchsiaMart.md) · [FuchsiaMeetingRoom](FuchsiaMeetingRoom.md) · [FuchsiaPokecenter](FuchsiaPokecenter.md) · [SafariZoneCenter](SafariZoneCenter.md) · [SafariZoneCenterRestHouse](SafariZoneCenterRestHouse.md) · [SafariZoneEast](SafariZoneEast.md) · [SafariZoneEastRestHouse](SafariZoneEastRestHouse.md) · [SafariZoneGate](SafariZoneGate.md) · [SafariZoneNorth](SafariZoneNorth.md) · [SafariZoneNorthRestHouse](SafariZoneNorthRestHouse.md) · [SafariZoneSecretHouse](SafariZoneSecretHouse.md) · [SafariZoneWest](SafariZoneWest.md) · [SafariZoneWestRestHouse](SafariZoneWestRestHouse.md) · [WardensHouse](WardensHouse.md)

## Îles Écume

[Fiche de progression](../iles-ecume.md)

[Route19](Route19.md) · [Route20](Route20.md) · [SeafoamIslands1F](SeafoamIslands1F.md) · [SeafoamIslandsB1F](SeafoamIslandsB1F.md) · [SeafoamIslandsB2F](SeafoamIslandsB2F.md) · [SeafoamIslandsB3F](SeafoamIslandsB3F.md) · [SeafoamIslandsB4F](SeafoamIslandsB4F.md)

## Cramois'Île

[Fiche de progression](../cramois-ile.md)

[CinnabarGym](CinnabarGym.md) · [CinnabarIsland](CinnabarIsland.md) · [CinnabarLab](CinnabarLab.md) · [CinnabarLabFossilRoom](CinnabarLabFossilRoom.md) · [CinnabarLabMetronomeRoom](CinnabarLabMetronomeRoom.md) · [CinnabarLabTradeRoom](CinnabarLabTradeRoom.md) · [CinnabarMart](CinnabarMart.md) · [CinnabarPokecenter](CinnabarPokecenter.md) · [PokemonMansion1F](PokemonMansion1F.md) · [PokemonMansion2F](PokemonMansion2F.md) · [PokemonMansion3F](PokemonMansion3F.md) · [PokemonMansionB1F](PokemonMansionB1F.md) · [Route21](Route21.md)

## Retour à Jadielle et Route Victoire

[Fiche de progression](../route-victoire.md)

[Route22](Route22.md) · [Route22Gate](Route22Gate.md) · [Route23](Route23.md) · [VictoryRoad1F](VictoryRoad1F.md) · [VictoryRoad2F](VictoryRoad2F.md) · [VictoryRoad3F](VictoryRoad3F.md) · [ViridianGym](ViridianGym.md)

## Plateau Indigo et Panthéon

[Fiche de progression](../ligue.md)

[AgathasRoom](AgathasRoom.md) · [BrunosRoom](BrunosRoom.md) · [ChampionsRoom](ChampionsRoom.md) · [HallOfFame](HallOfFame.md) · [IndigoPlateau](IndigoPlateau.md) · [IndigoPlateauLobby](IndigoPlateauLobby.md) · [LancesRoom](LancesRoom.md) · [LoreleisRoom](LoreleisRoom.md)

## Après la Ligue et objectifs facultatifs

[Fiche de progression](../apres-ligue.md)

[CeruleanCave1F](CeruleanCave1F.md) · [CeruleanCave2F](CeruleanCave2F.md) · [CeruleanCaveB1F](CeruleanCaveB1F.md)

## Interactions partagées entre les cartes

[Fiche de progression](../interactions-partagees.md)

[Colosseum](Colosseum.md) · [TradeCenter](TradeCenter.md)
