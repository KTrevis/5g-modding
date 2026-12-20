# Parmanie · Fuchsia City

Les [deux itinéraires](routes-12-18.md) convergent ici. L'arène et le Parc Safari peuvent être visités dans les deux ordres.

## Parc Safari

1. Dans `scripts/SafariZoneGate.asm`, le gardien propose l'entrée pour 500. Un refus ou un solde insuffisant renvoie le joueur vers la sortie. Après paiement, le script arme `EVENT_IN_SAFARI_ZONE`, attribue 30 Safari Balls et initialise `wSafariSteps` à 502. Mesurer les pas forcés au portique avant de transposer ce compteur.
2. Pour rejoindre l'ouest à pied, parcourir le centre, l'est puis le nord. Dans `data/maps/objects/SafariZoneWest.asm`, la Dent d'Or (`GOLD_TEETH`) est au sol et la Maison Secrète est un passage distinct.
3. Dans `scripts/SafariZoneSecretHouse.asm`, la remise de Surf valide `EVENT_GOT_HM03`. Voir `text/SafariZoneSecretHouse.asm` → [`_SafariZoneSecretHouseFishingGuruReceivedHM03Text`](cartes/SafariZoneSecretHouse.md#safarizonesecrethousefishinggurureceivedhm03text). Un sac plein permet de revenir.
4. Distinguer une tentative de sortie volontaire de la fin de partie signalée par `EVENT_SAFARI_GAME_OVER`. Les trouvailles et les récompenses déjà obtenues restent acquises.

## Gardien et arène

- Rendre la Dent d'Or dans `scripts/WardensHouse.asm`. `EVENT_GAVE_GOLD_TEETH` mémorise le retrait de l'objet. `EVENT_GOT_HM04` indique que Force a été remise. Le gardien peut reprendre à la seconde étape. Voir `text/WardensHouse.asm` → [`_WardensHouseWardenReceivedHM04Text`](cartes/WardensHouse.md#wardenshousewardenreceivedhm04text).
- Traverser les murs invisibles de l'arène. Dans `data/trainers/parties.asm`, `KogaData` contient Smogo 37, Grotadmorv 39, Smogo 37 et Smogogo 43. `scripts/FuchsiaGym.asm` distingue la victoire (`EVENT_BEAT_KOGA`) de la remise de la CT06 (`EVENT_GOT_TM06`). Voir `text/FuchsiaGym.asm` → [`_FuchsiaGymKogaReceivedSoulBadgeText`](cartes/FuchsiaGym.md#fuchsiagymkogareceivedsoulbadgetext).
- Dans `engine/menus/start_sub_menus.asm`, Surf requiert le Badge Âme et Force le Badge Prisme. Posséder une CS ne suffit pas. Avec Surf, la [Route 21](cramois-ile.md) permet d'éviter les [îles Écume](iles-ecume.md).
- Détour facultatif chez le pêcheur pour la Super Canne dans `scripts/FuchsiaGoodRodHouse.asm`.

## Contrôles 5G

Vérifier le [portique](../maps/plans/parmanie-portique.json), le [secteur ouest](../maps/plans/safari-ouest.json) et la [maison du gardien](../maps/plans/parmanie-gardien.json). Tester 499 puis 500, la dernière Ball, le dernier pas et une seconde entrée. Récupérer Surf et la Dent d'Or sur deux visites différentes. Contrôler chaque capacité avant et après son badge.

## Fiches de référence 1G

[FuchsiaBillsGrandpasHouse](cartes/FuchsiaBillsGrandpasHouse.md) · [FuchsiaCity](cartes/FuchsiaCity.md) · [FuchsiaGoodRodHouse](cartes/FuchsiaGoodRodHouse.md) · [FuchsiaGym](cartes/FuchsiaGym.md) · [FuchsiaMart](cartes/FuchsiaMart.md) · [FuchsiaMeetingRoom](cartes/FuchsiaMeetingRoom.md) · [FuchsiaPokecenter](cartes/FuchsiaPokecenter.md) · [SafariZoneCenter](cartes/SafariZoneCenter.md) · [SafariZoneCenterRestHouse](cartes/SafariZoneCenterRestHouse.md) · [SafariZoneEast](cartes/SafariZoneEast.md) · [SafariZoneEastRestHouse](cartes/SafariZoneEastRestHouse.md) · [SafariZoneGate](cartes/SafariZoneGate.md) · [SafariZoneNorth](cartes/SafariZoneNorth.md) · [SafariZoneNorthRestHouse](cartes/SafariZoneNorthRestHouse.md) · [SafariZoneSecretHouse](cartes/SafariZoneSecretHouse.md) · [SafariZoneWest](cartes/SafariZoneWest.md) · [SafariZoneWestRestHouse](cartes/SafariZoneWestRestHouse.md) · [WardensHouse](cartes/WardensHouse.md)
