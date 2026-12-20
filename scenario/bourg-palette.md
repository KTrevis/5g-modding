# Bourg Palette · Pallet Town

## Départ

| Repère 1G | Point d'entrée 5G |
| --- | --- |
| `scripts/PalletTown.asm` → `PalletTownOakWalksToPlayerScript` | [intro](../mods/kanto/intro.lua), zone 429, z = 244 |
| `scripts/OaksLab.asm` → `OaksLabChoseStarterScript` et `OaksLabRivalChoosesStarterScript` | [starter](../mods/kanto/starter.lua), zone 433 |
| `scripts/OaksLab.asm` → `OaksLabRivalStartBattleScript` et `OaksLabRivalEndBattleScript` | [blue](../mods/kanto/blue.lua), zone 433 |

- **Maison** — Dans `scripts/RedsHouse1F.asm`, `RedsHouse1FMomText` teste `BIT_GOT_STARTER`. La mère soigne l'équipe après le choix. Avant, elle utilise [`_RedsHouse1FMomWakeUpText`](cartes/RedsHouse1F.md#redshouse1fmomwakeuptext) dans `text/RedsHouse1F.asm`.
- **Escorte** — `PalletTownDefaultScript` surveille la ligne y = 1 tant que `EVENT_FOLLOWED_OAK_INTO_LAB` est absent. Le professeur apparaît, rejoint le joueur et le mène au laboratoire. Voir `text/PalletTown.asm` → [`_PalletTownOakHeyWaitDontGoOutText`](cartes/PalletTown.md#pallettownoakheywaitdontgoouttext).
- **Choix** — `OaksLabPlayerForcedToWalkBackScript` empêche le départ prématuré. Dans `OaksLabMonChoiceMenu`, un refus laisse les trois choix ouverts. Après confirmation, le rival prend le starter avantagé. Les deux commencent au niveau 5. Voir `text/OaksLab.asm` → [`_OaksLabReceivedMonText`](cartes/OaksLab.md#oakslabreceivedmontext).
- **Duel** — Dans `engine/battle/core.asm`, `HandlePlayerBlackOut` exempte le laboratoire du retour au Centre en cas de défaite. Dans les deux issues, le professeur soigne l'équipe et le jeu pose `EVENT_BATTLED_RIVAL_IN_OAKS_LAB`.

À contrôler pour chaque starter, avec victoire puis défaite sur des sauvegardes distinctes. Vérifier la sortie du rival et l'accès à la [boutique](jadielle.md#boutique).

## Livraison

- **Condition** — Dans `scripts/OaksLab.asm`, `.check_got_parcel` teste la présence de `OAKS_PARCEL` dans le sac. La branche de livraison retire le colis et lance l'arrivée du rival.
- **Séquence** — `OaksLabOakGivesPokedexScript` masque les deux Pokédex, pose `EVENT_GOT_POKEDEX` et `EVENT_OAK_GOT_PARCEL`, puis remplace le vieil homme couché par sa variante debout à [Jadielle](jadielle.md#passage-nord).
- **Anglais** — `text/OaksLab.asm` → [`_OaksLabOak1DeliverParcelText`](cartes/OaksLab.md#oakslaboak1deliverparceltext), [`_OaksLabOakMyInventionPokedexText`](cartes/OaksLab.md#oakslaboakmyinventionpokedextext), [`_OaksLabOakGotPokedexText`](cartes/OaksLab.md#oakslaboakgotpokedextext).
- **5G** — [parcel.lua](../mods/kanto/parcel.lua) lit `chenParcel` avec les états `carrying` et `delivered`. [main.lua](../mods/kanto/main.lua) les conserve dans la sauvegarde. La quête ne met pas en scène le retour du rival lors de la livraison.
- **À contrôler** — Parler au professeur sans colis, puis avec le colis. Vérifier la reprise après échec de la récompense et l'absence de seconde remise après rechargement.

## Carte

- Dans `scripts/BluesHouse.asm`, `BluesHouseDaisySittingText` vérifie d'abord `EVENT_GOT_TOWN_MAP`, puis `EVENT_GOT_POKEDEX`. La sœur du rival propose la Carte après le Pokédex.
- Voir `text/BluesHouse.asm` → [`_BluesHouseDaisyOfferMapText`](cartes/BluesHouse.md#blueshousedaisyoffermaptext).
- À contrôler avec un sac plein puis une place libre. Seul un don réussi doit masquer la Carte et valider sa réception.

## Fiches de référence 1G

[BluesHouse](cartes/BluesHouse.md) · [OaksLab](cartes/OaksLab.md) · [PalletTown](cartes/PalletTown.md) · [RedsHouse1F](cartes/RedsHouse1F.md) · [RedsHouse2F](cartes/RedsHouse2F.md)
