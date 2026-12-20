# Jadielle · Viridian City

## Boutique

- **1G** — Dans `scripts/ViridianMart.asm`, `ViridianMartDefaultScript` interpelle le joueur et le déplace de deux cases vers le haut puis d'une vers la gauche. Le moteur lit la liste des directions en sens inverse (`home/overworld.asm`, lignes 1844–1855). `ViridianMartOaksParcelScript` attend la fin du mouvement, donne le colis et pose `EVENT_GOT_OAKS_PARCEL`. Le script passe ensuite à l'état inactif.
- **Dialogue anglais** — Voir `text/ViridianMart.asm`, labels [`_ViridianMartClerkYouCameFromPalletTownText`](cartes/ViridianMart.md#viridianmartclerkyoucamefrompallettowntext), [`_ViridianMartClerkParcelQuestText`](cartes/ViridianMart.md#viridianmartclerkparcelquesttext) et [`_ViridianMartClerkSayHiToOakText`](cartes/ViridianMart.md#viridianmartclerksayhitooaktext).
- **Après livraison** — `ViridianMartCheckParcelDeliveredScript` sélectionne la seconde table de dialogues selon `EVENT_OAK_GOT_PARCEL`. La réception du colis seule ne suffit pas. Voir [le laboratoire](bourg-palette.md#livraison).
- **Placement** — Comparer `data/maps/objects/ViridianMart.asm` et `data/maps/ViridianCity_Mart/map.json`. La [quête 5G](../mods/kanto/parcel.lua) exige le duel terminé et cible la zone 439, x = 9, z = 16 ou 17. Elle prévoit un message si le sac est plein. La routine 1G ne teste pas le retour de GiveItem ici.
- **À contrôler** — Passer sur les deux cases, revenir après sauvegarde, puis revenir après livraison. Vérifier que le vendeur ne redonne jamais le colis et que la boutique fonctionne.

## Passage nord

- **1G** — Dans `scripts/ViridianCity.asm`, `ViridianCityCheckGotPokedexScript` repousse le joueur en (19, 9) sans `EVENT_GOT_POKEDEX`. Ces coordonnées sont propres à la 1G. Le dialogue de la jeune fille change aussi.
- **Dialogue anglais** — `text/ViridianCity.asm` → [`_ViridianCityOldManSleepyPrivatePropertyText`](cartes/ViridianCity.md#viridiancityoldmansleepyprivatepropertytext).
- **À contrôler** — Comparer le passage et les deux états du vieil homme avant et après le Pokédex, même si le joueur ne possède pas la Carte.

## Démonstration et bifurcation

- Dans `scripts/ViridianCity.asm`, `ViridianCityOldManText` propose un choix. La seconde réponse lance une démonstration de capture face à Weedle niveau 5. La première conserve le contrôle du joueur. La démonstration reste facultative.
- Voir `text/ViridianCity.asm` → [`_ViridianCityOldManHadMyCoffeeNowText`](cartes/ViridianCity.md#viridiancityoldmanhadmycoffeenowtext). Après la scène, vérifier le retour au mode de combat normal.
- Après le Pokédex, le joueur peut chercher le [rival à l'ouest](route-22-debut.md) avant de poursuivre au nord vers [Argenta](argenta.md).

## Fiches de référence 1G

[ViridianCity](cartes/ViridianCity.md) · [ViridianMart](cartes/ViridianMart.md) · [ViridianNicknameHouse](cartes/ViridianNicknameHouse.md) · [ViridianPokecenter](cartes/ViridianPokecenter.md) · [ViridianSchoolHouse](cartes/ViridianSchoolHouse.md)
