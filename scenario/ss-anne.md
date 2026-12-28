# The S.S. Anne · From the ticket to Cut

[Vermilion City](vermilion.md) · [Lua Scenes](../mods/kanto/ship.lua) · [Backup](../mods/kanto/ship_fields.lua) · [Tests](../mods/kanto/tests/ship.lua)

## Embarkation

- [Vermilion](../maps/plans/vermilion.json) and [port](../maps/plans/ss-anne-harbor.json) share the matrix 281. The bridge connects the city (545) on foot to the port (650), the origin of which is (96, 288). The control is made southward in (137 to 139, 297) beyond the pergola. The uniformed agent 75 occupies the left. The other two tracks remain blocked without the 629 ticket before the ship leaves. After its departure, the dock remains open for the ferry from the Sevii Islands to the east.
- Control uses the ticket issued by [Bill](cerulean-cape.md). Presenting it does not consume it. Without a ticket, the player recedes. With the ticket, he can join [wharf](../maps/plans/ss-anne-harbor.json) and then [course 1F](../maps/plans/ss-anne-1f-corridor.json) by (138, 315). Returning to the dock before the Cut donation leaves the access free.
- References of the [VermilionCity](maps/VermilionCity.md) sheet in `scripts/VermilionCity.asm` and `text/VermilionCity.asm`, labels `_VermilionCitySailor1FlashedTicketText` and `_VermilionCitySailor1ShipSetSailText`. The dialogues of the mod are adapted in English.

## Extérieur du Royal Unys

Le [port](../maps/plans/ss-anne-harbor.json) et le [pont](../maps/plans/ss-anne-deck.json) utilisent deux copies du modèle de Noir `c03_ship_01` (Kenon 46879, archive `a/2/2/9`, membre 46, modèle local 205). Le ferry des îles Sevii garde le modèle 43680. Les deux copies conservent les textures du bateau d’origine. Seule celle du port garde son écume animée : depuis le pont, la coque la cache et la vue de combat la dessinait debout. Le matériau `h` anime la texture `C3Ship_wa`.

- Au port, le facteur 40/64 laisse le joueur visible au bout du quai. Le pivot local (44, 31.7) correspond à (140, 319.7) pour le départ dans `ship.lua`.
- Sur le pont, le facteur 108/64 place la proue à 3.375 cases au-dessus de la ligne de flottaison. La mer est à −3.4. Les cases du plan délimitent la marche. Le modèle fournit la surface visible. La caméra basse regarde vers le nord. La piste cyclable apparaît derrière la proue.
- La vue est un modèle à part (Kenon 53015), construit par [panorama.rs](../kenon/core/src/bin/kenon-map/panorama.rs) avec les vraies pièces de la Route 17 d’HeartGold : tablier, barrières, lampadaires et 26 arches. Carmin est à peu près aussi loin de la piste que la piste est longue : on la voit donc entière, basse sur l’horizon. Le nord est à droite, avec la Route 16 et les toits de Céladopole. Le sud est à gauche, avec la Route 18. La piste est surélevée d’environ trois cases par rapport à HeartGold, avec de hautes piles, une poutre continue et une large travée libre au milieu, pour qu’un paquebot semble pouvoir passer dessous.
- La mer animée du bloc va jusqu’à l’horizon, à l’échelle 256 au lieu de 64. Une seconde mer dans le panorama se voyait en combat. La rambarde repose sur les planches, à −0,14.
- Les ambiances `bow` d’[ambiances.lua](../mods/kanto/ambiances.lua) gardent le lointain net. Les étoiles, les fenêtres et les lampes de la piste brillent le soir et la nuit. Le modèle partage la mémoire du terrain avec 71 zones : le jeu plante quand l’archive `a/2/2/9/32` passe d’environ 440 à 456 Ko.
- La sortie du pont en (16, 26) donne sur la porte du troisième étage, dans le mur ouest du couloir en (3, 5). Le modèle 39847 y est tourné à 90° et le passage `door_east` garde l’animation d’ouverture. Red se tient à gauche de l’allée centrale en (15, 16). La caméra de combat est commune aux deux marins et à Red.

La [vidéo de la vue](../build-atlas/rivaux/oceane-panorama/piste-cyclable.mp4) montre la sortie sur le pont, la marche jusqu’à Red et le retour, le jour, le soir et la nuit.

## Optional combat

- [Crew and passengers](../mods/kanto/ship_crew.lua) — 4 battles in 1F, 4 in 2F, 6 in the basement and 2 on deck. The seventeenth opponent is either Red or Blue.
- The species and levels follow the groups of `data/trainers/parties.asm` and the objects of `SSAnne1FRooms`, `SSAnne2FRooms`, `SSAnneB1FRooms` and `SSAnneBow`. Names, abilities and dialogues are adapted. Mariners use the outfit of the Vermilion worker.
- Each victory activates an independent field from `shipTrainer1` to `shipTrainer16`. Defeat allows revenge. No cabin fight conditions Cut's gift.
- The Lua test checks the 16 teams, the sightlines and the persistence. Eidos confirmed the 16 placements by teleportation in the ten zones and the fight of the first cabin.

## Choix du rival

Le marin du hall en (25, 10) indique où trouver les deux rivaux. Red regarde la mer à la proue (675, 15, 16), en dehors des lignes de vue des deux marins de [SSAnneBow](maps/SSAnneBow.md). Cet ajout au mod ne modifie pas les combats de `SSAnneBow_Script` dans `scripts/SSAnneBow.asm`. On peut parler à Red même si on a manqué son [premier duel](pewter.md#red-devant-la-porte-nord).

- **Red en premier** — Red présente une Poké Ball en silence. Ni le marin ni la question du duel ne dévoilent la conséquence de ce choix. Un refus ne réserve aucun combat. Red utilise Roucoups 19, Papilusion 20, le starter restant évolué 21 et Pikachu 22. Après ce duel, `foughtShipRed` reste vrai même en cas de défaite. Blue raconte sa conversation avec Red, puis libère le passage. `spokeShipBlue` clôt cette scène sans attribuer de victoire contre Blue.
- **Blue en premier** — `challengedShipBlue` réserve le duel à Blue dès la première tentative. Il reste possible de le réaffronter après une défaite. Le drapeau historique `beatShipRival` conserve sa signification. Les anciennes sauvegardes où Blue a déjà perdu ou Coupe a été obtenu ne proposent pas Red.
- **Soins** — Red ne soigne jamais l’équipe. Le repos en cabine reste disponible. Après une défaite, le jeu applique le retour normal au dernier point de soin. Le billet et l’accès au capitaine restent inchangés.

Le [test de l’Océane](../mods/kanto/tests/ship.lua) vérifie les trois partenaires, le refus, la persistance du choix, la défaite, la réaction de Blue et la remise de Coupe.

La [capture Eidos de l’Océane](../build-atlas/rivaux/oceane/red-et-blue.mp4) montre le marin du hall, le duel contre Red et la réaction de Blue. La partie de test utilise un Rapasdepic niveau 33 avec Aéropique en première position. Les trajets entre scènes sont omis. Les scènes gardent leur vitesse et le son du jeu.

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
