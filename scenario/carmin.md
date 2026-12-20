# Carmin sur Mer · Vermilion City

## Port et Océane

- **Accès** — Depuis la [Route 6](passages.md), rejoindre le port. Dans `scripts/VermilionCity.asm`, le marin vérifie `EVENT_SS_ANNE_LEFT` et la présence du `S_S_TICKET` remis par [Bill](cap-azuria.md). Sans billet, le joueur recule. Présenter le billet ne le consomme pas.
- **Rival** — Dans `scripts/SSAnne2F.asm`, `SSAnne2FDefaultScript` surveille (36, 8) et (37, 8) en 1G. Le rival approche selon la case. Les trois premières équipes de `Rival2Data` dans `data/trainers/parties.asm` partagent Pidgeotto 19, Raticate 16 et Kadabra 18. Le dernier Pokémon est le starter du rival évolué au niveau 20. Une défaite réinitialise la rencontre. Une victoire déclenche sa sortie.
- **Capitaine** — `scripts/SSAnneCaptainsRoom.asm` distingue `EVENT_RUBBED_CAPTAINS_BACK` et `EVENT_GOT_HM01`. Le capitaine remet Coupe. Si le sac est plein, le joueur peut revenir chercher la CS.
- **Départ** — Dans `scripts/VermilionDock.asm`, le retour sur le quai depuis le navire avec la CS déclenche `VermilionDockSSAnneLeavesScript`. La scène pose `EVENT_SS_ANNE_LEFT`, puis le joueur quitte automatiquement le quai. Les cabines, leurs objets et leurs combats deviennent inaccessibles. Débarquer avant le don laisse le bateau à quai.

| Texte anglais | Label |
| --- | --- |
| `text/VermilionCity.asm` | [`_VermilionCitySailor1FlashedTicketText`](cartes/VermilionCity.md#vermilioncitysailor1flashedtickettext), [`_VermilionCitySailor1ShipSetSailText`](cartes/VermilionCity.md#vermilioncitysailor1shipsetsailtext) |
| `text/SSAnne2F.asm` | [`_SSAnne2FRivalText`](cartes/SSAnne2F.md#ssanne2frivaltext), [`_SSAnne2FRivalCutMasterText`](cartes/SSAnne2F.md#ssanne2frivalcutmastertext) |
| `text/SSAnneCaptainsRoom.asm` | [`_SSAnneCaptainsRoomCaptainHM01NoRoomText`](cartes/SSAnneCaptainsRoom.md#ssannecaptainsroomcaptainhm01noroomtext), [`_SSAnneCaptainsRoomCaptainReceivedHM01Text`](cartes/SSAnneCaptainsRoom.md#ssannecaptainsroomcaptainreceivedhm01text) |

## Arène et détours

- Coupe exige le badge d’Azuria hors combat. Les poubelles de l’arène commandent deux verrous. Une erreur au second réinitialise le premier. Voir `engine/events/hidden_events/vermilion_gym_trash.asm` et `EVENT_2ND_LOCK_OPENED`.
- `scripts/VermilionGym.asm` sépare `EVENT_BEAT_LT_SURGE` du don `EVENT_GOT_TM24`. Après la victoire, le badge permet Vol hors combat. Si le sac est plein, reparler au champion pour récupérer la CT. Équipe `LtSurgeData` — Voltorb 21, Pikachu 18, Raichu 24. Anglais dans `text/VermilionGym.asm` → [`_VermilionGymLTSurgePreBattleText`](cartes/VermilionGym.md#vermiliongymltsurgeprebattletext).
- Au Fan Club, écouter le président donne le bon à échanger à Azuria. Voir `scripts/PokemonFanClub.asm` → `EVENT_GOT_BIKE_VOUCHER` et `scripts/BikeShop.asm` → `EVENT_GOT_BICYCLE`. Anglais dans `text/PokemonFanClub.asm` → [`_PokemonFanClubReceivedBikeVoucherText`](cartes/PokemonFanClub.md#pokemonfanclubreceivedbikevouchertext).
- Le pêcheur propose la première canne dans `scripts/VermilionOldRodHouse.asm`. La [Route 11](grotte.md) reste accessible sans le badge de Carmin.

**Contrôles 5G** — Vérifier les deux voies du [couloir](../maps/plans/oceane-2f-corridor.json), la [cabine du capitaine](../maps/plans/oceane-captains-office.json) et le [quai](../maps/plans/oceane-harbor.json). Tester une sortie avant et après le don, une défaite du joueur, les trois starters et un rechargement après le départ. Dans [l’arène](../maps/plans/carmin-arene.json), vérifier la porte après chaque verrou puis après la victoire.

## Fiches de référence 1G

[PokemonFanClub](cartes/PokemonFanClub.md) · [SSAnne1F](cartes/SSAnne1F.md) · [SSAnne1FRooms](cartes/SSAnne1FRooms.md) · [SSAnne2F](cartes/SSAnne2F.md) · [SSAnne2FRooms](cartes/SSAnne2FRooms.md) · [SSAnne3F](cartes/SSAnne3F.md) · [SSAnneB1F](cartes/SSAnneB1F.md) · [SSAnneB1FRooms](cartes/SSAnneB1FRooms.md) · [SSAnneBow](cartes/SSAnneBow.md) · [SSAnneCaptainsRoom](cartes/SSAnneCaptainsRoom.md) · [SSAnneKitchen](cartes/SSAnneKitchen.md) · [VermilionCity](cartes/VermilionCity.md) · [VermilionDock](cartes/VermilionDock.md) · [VermilionGym](cartes/VermilionGym.md) · [VermilionMart](cartes/VermilionMart.md) · [VermilionOldRodHouse](cartes/VermilionOldRodHouse.md) · [VermilionPidgeyHouse](cartes/VermilionPidgeyHouse.md) · [VermilionPokecenter](cartes/VermilionPokecenter.md) · [VermilionTradeHouse](cartes/VermilionTradeHouse.md)
