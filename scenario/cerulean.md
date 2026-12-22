# Cerulean City · Cerulean City

## Two independent routes

- **Gym** — In `scripts/CeruleanGym.asm`, `CeruleanGymMistyPostBattleScript` validates the victory against Misty, grants the badge and disables the other two fights of the Gym. `MistyData` in `data/trainers/parties.asm` gives Staryu 18 and Starmie 21. If the Bag is full, `EVENT_BEAT_MISTY` remains acquired and `EVENT_GOT_TM11` waits for the distribution of BubbleBeam. The badge allows Cut out combat once the ability has been obtained.
- **North Bridge** — In `scripts/CeruleanCity.asm`, `CeruleanCityCoords2` monitors (20, 6) and (21, 6), regardless of the badge. The rival arrives in front of the player. `Rival1Data` gives Pidgeotto 18, Abra 15, Rattata 15 and his starter 17. A defeat leaves the match available. The victory sets `EVENT_BEAT_CERULEAN_RIVAL` before his departure to the south. Continue around [the heading](cerulean-cape.md).
- **English** — `text/CeruleanGym.asm` → [`_CeruleanGymMistyCascadeBadgeInfoText`](maps/CeruleanGym.md#ceruleangymmistycascadebadgeinfotext), [`_CeruleanGymMistyTM11NoRoomText`](maps/CeruleanGym.md#ceruleangymmistytm11noroomtext). `text/CeruleanCity.asm` → [`_CeruleanCityRivalPreBattleText`](maps/CeruleanCity.md#ceruleancityrivalprebattletext), [`_CeruleanCityRivalIWentToBillsText`](maps/CeruleanCity.md#ceruleancityrivaliwenttobillstext).

## House burglarized

1. The successful distribution of [Bill's ticket](cerulean-cape.md#house-of-bill) moves the guard. Cross the house through the hole of the north wall, described in `data/maps/objects/CeruleanTrashedHouse.asm`.
2. In `scripts/CeruleanCity.asm`, `CeruleanCityCoords1` covers the two approaches of the thief. His team is Machop and Crowzee level 17, fifth team of `RocketData`. A victory poses `EVENT_BEAT_CERULEAN_ROCKET_THIEF` before the donation of the TM28 (Dig, Tunnel).
3. If the Bag is full, talk to the thief again without repeating the fight. After reception, `CeruleanHideRocket` in `scripts/CeruleanCity_2.asm` the mask. In `scripts/CeruleanTrashedHouse.asm`, the owner tests the presence of `TM_DIG` in the Bag without taking it back.
4. The road leads south to Route 5 and east to Route 9. Test the detour before and after getting Cut.

- **English** — `text/CeruleanCity.asm` → [`_CeruleanCityRocketTM28NoRoomText`](maps/CeruleanCity.md#ceruleancityrockettm28noroomtext), [`_CeruleanCityRocketReceivedTM28Text`](maps/CeruleanCity.md#ceruleancityrocketreceivedtm28text). `text/CeruleanTrashedHouse.asm` → [`_CeruleanTrashedHouseFishingGuruWhatsLostIsLostText`](maps/CeruleanTrashedHouse.md#ceruleantrashedhousefishingguruwhatslostislosttext).
- **Gen V** — The [house burgled](../maps/plans/cerulean-house-burgled.json) is in zone 461. Check the rear door, both approaches, defeat and reloading after each step.

## Gen V adaptation

[Scenes](../mods/kanto/cerulean.lua) · [Saved fields](../mods/kanto/cerulean_fields.lua) · [Lua tests](../mods/kanto/tests/cerulean.lua)

- **Bridge** — Zone 458 is originally (128, 64) in matrix 281. The three tracks of [current plan](../maps/plans/cerulean.json) trigger the duel in x = 167 to 169, z = 67. The rival leaves (168, 64), joins the player's path and goes south after the victory. Only valid victory `beatCeruleanRival`. In the absence of [initial choice](rival.md#gen-v-backup-risk) in an old backup, the player indicates his first partner before the duel. This choice persists in `starterChoice1g`.
- **Gym** — In zone 464, the two trainers monitor the eastward gateways. The win against Misty valid `beatMisty` and their two indicators. The Cascade Badge uses index 1. The distribution resumes without any new duel in case of refusal of the badge or lack of space for the TM11. Indicator `gotTM11` prevents a second donation.
- **House** — The policeman went from (175, 75) to (176, 75) on his return to town after the ticket was distributed (`gotSSTicket`). In zone 461, the owner in (4, 5) consults the Bag and the inhabitant in (10, 8) indicates the north wall. Outside, the thief waits in (178, 69). Walking in (178, 68) or (178, 70) initiates the confrontation. After the victory, `beatCeruleanThief` allows to claim the TM28 by talking to the thief if the Bag was full. He disappears after the distribution (`gotTM28`).
- **Combats and graphics** — The [duel script](../mods/kanto/pewter_npcs.lua) selects a line of Black for regular trainers depending on the size of the team (26, 33, 34 or 42). The engine selects the headband before receiving the mod data. The old lines 56 and 57 displayed Cheren. The rival re-uses Blue. The [Misty board](../maps/plans/misty.png) provides the field sprite 194, the VS headband of line 12 and the combat portrait of class 11. The thief uses the sprite Rocket 109 and the portrait of class 39.
- **Controls** — In Eidos, with separate test starts, the rival has been beaten since (168, 68), Misty gave the badge and the TM11, then the thief handed over the TM28 after the south approach. The two guard positions and the two inhabitants were checked. Lua tests simulate the three starters and tracks of the bridge, the recovery of the initial choice, the defeats, the two approaches of the Rocket, the reloads after reloading and the unique gifts. The lateral tracks, the footbridges of the Gym and the continuous journey from the heading through the house remain to be covered.

## Optional returns

- In `scripts/BikeShop.asm`, `BikeShopClerkText` exchange the voucher of the Fan Club of Vermilion City for the bicycle. The voucher disappears only after a successful donation. Check the return with the Bag full and the state `EVENT_GOT_BICYCLE`. See `text/BikeShop.asm` → [`_BikeShopExchangedVoucherText`](maps/BikeShop.md#bikeshopexchangedvouchertext).
- In `scripts/CeruleanTradeHouse.asm`, a resident proposes Jynx versus Poliwhirl. See `data/events/trades.asm`. The Cerulean Cave is a post-Ligue member.

## Gen I reference sheets

[BikeShop](maps/BikeShop.md) · [CeruleanBadgeHouse](maps/CeruleanBadgeHouse.md) · [CeruleanCity](maps/CeruleanCity.md) · [CeruleanGym](maps/CeruleanGym.md) · [CeruleanMart](maps/CeruleanMart.md) · [CeruleanPokecenter](maps/CeruleanPokecenter.md) · [CeruleanTradeHouse](maps/CeruleanTradeHouse.md) · [CeruleanTrashedHouse](maps/CeruleanTrashedHouse.md)
