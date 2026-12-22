# The S.S. Anne · From the ticket to Cut

[Vermilion City](vermilion.md) · [Lua Scenes](../mods/kanto/ship.lua) · [Backup](../mods/kanto/ship_fields.lua) · [Tests](../mods/kanto/tests/ship.lua)

## Embarkation

- [Vermilion](../maps/plans/vermilion.json) and [port](../maps/plans/ss-anne-harbor.json) share the matrix 281. The bridge connects the city (545) on foot to the port (650), the origin of which is (96, 288). The control is made southward in (137 to 139, 297) beyond the pergola. The uniformed agent 75 occupies the left. The other two tracks remain blocked without the 629 ticket before the ship leaves. After its departure, the dock remains open for the ferry from the Sevii Islands to the east.
- Control uses the ticket issued by [Bill](cerulean-cape.md). Presenting it does not consume it. Without a ticket, the player recedes. With the ticket, he can join [wharf](../maps/plans/ss-anne-harbor.json) and then [course 1F](../maps/plans/ss-anne-1f-corridor.json) by (138, 315). Returning to the dock before the Cut donation leaves the access free.
- References of the [VermilionCity](maps/VermilionCity.md) sheet in `scripts/VermilionCity.asm` and `text/VermilionCity.asm`, labels `_VermilionCitySailor1FlashedTicketText` and `_VermilionCitySailor1ShipSetSailText`. The dialogues of the mod are adapted in English.

## Optional combat

- [Crew and passengers](../mods/kanto/ship_crew.lua) — 4 battles in 1F, 4 in 2F, 6 in the basement and 2 on deck. Blue is the seventeenth opponent.
- The species and levels follow the groups of `data/trainers/parties.asm` and the objects of `SSAnne1FRooms`, `SSAnne2FRooms`, `SSAnneB1FRooms` and `SSAnneBow`. Names, abilities and dialogues are adapted. Mariners use the outfit of the Vermilion worker.
- Each victory activates an independent field from `shipTrainer1` to `shipTrainer16`. Defeat allows revenge. No cabin fight conditions Cut's gift.
- The Lua test checks the 16 teams, the sightlines and the persistence. Eidos confirmed the 16 placements by teleportation in the ten zones and the fight of the first cabin.

## Rival and Captain

- On the [course 2F](../maps/plans/ss-anne-2f-corridor.json) in zone 666, the three possible columns 32 to 34 trigger the rival in z = 9. He comes from (33, 5), sits against the player, then starts again by the course if the player wins. Only the player's victory records `beatShipRival`. In case of defeat, the duel remains available upon return.
- Routus 19, Rattatac 16 and Kadabra 18 precedes Reptincel, Carabaffe or Herbizarre 20 according to `starterChoice1g`. If the choice is missing on an old save, a question restores it. The rival retains his name and his graphics of the mod. See [SSAnne2F](maps/SSAnne2F.md), `SSAnne2FDefaultScript`, `_SSAnne2FRivalText` and `_SSAnne2FRivalCutMasterText`.
- In [Office](../maps/plans/ss-anne-captains-office.json), the master uses the sprite HGSS 119 in (6, 5). `helpedCaptain` memorizes the care. `gotHM01` is acquired only with the native HM01 420 in the Bag. In case of lack of space, talk to the master suffices. See [SSAnneCaptainsRoom](maps/SSAnneCaptainsRoom.md), `SSAnneCaptainsRoomCaptainText`, `_SSAnneCaptainsRoomCaptainHM01NoRoomText` and `_SSAnneCaptainsRoomCaptainReceivedHM01Text`.

## Departure and controls

- Leaving the 1F corridor (651) for the dock (650) with HM01 triggers the farewell. The sailor calls for passengers to stand clear. The player steps off the gangway and faces the ship.
- As in `scripts/VermilionDock.asm` at `VermilionDockSSAnneLeavesScript`, the surf theme plays as the ship sails away. This adaptation uses Black’s `SEQ_BGM_NAMINORI` (1013) and a crew announcement in place of the two horn blasts. The camera follows the stern before the ship clears the frame. The previous music fades back in as the camera returns to the player.
- The player walks north to (138, 296). If the walk fails, the player can still reach Vermilion on foot. On later visits, `shipLeft` keeps (138, 314) blocked and hides only the western ship. The Sevii ferry remains at the eastern pier.
- If the player cannot leave the gangway or it cannot close after 30 attempts, the ship stays moored. The player can board and try again. A missing soundtrack never blocks departure.
- [Departure in Eidos](../build-atlas/kanto-polish/ship/ship.mp4) starts inside the 1F corridor and ends when control returns on the pier. The recording uses a temporary save with the ticket and the rival, captain and HM01 flags set. It runs at normal speed in single-screen mode.
- `lua mods/kanto/tests/ship.lua` simulates the three tracks, the unconsumed ticket, the three partners, defeat and then revenge, the Bag full, the one-time gift, the two exits and the reloading after departure.
- In Eidos, the captures start from backup copies placed in front of each scene. They show the refusal, the crossing to the passage, the early landing, the central duel, the donation, the automatic return and then the closed access. The fight is accelerated with a Pikachu level 60. The two side tracks were controlled until the beginning of the duel. The continuous journey between the floors and the variants of defeat and full bag remain to be checked in play.
