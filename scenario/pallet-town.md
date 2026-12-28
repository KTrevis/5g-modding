# Pallet Town · Pallet Town

## Start

| Gen I Benchmark | Gen V port of entry |
| --- | --- |
| `scripts/PalletTown.asm` → `PalletTownOakWalksToPlayerScript` | [Introduction](../mods/kanto/intro.lua), zone 429, z = 244 |
| `scripts/OaksLab.asm` → `OaksLabChoseStarterScript` and `OaksLabRivalChoosesStarterScript` | [starter](../mods/kanto/starter.lua), area 433 |
| `scripts/OaksLab.asm` → `OaksLabRivalStartBattleScript` and `OaksLabRivalEndBattleScript` | [blue](../mods/kanto/blue.lua), area 433 |

- **House** — In `scripts/RedsHouse1F.asm`, `RedsHouse1FMomText` tests `BIT_GOT_STARTER`. The mother treats the team after choice. Before, she uses [`_RedsHouse1FMomWakeUpText`](maps/RedsHouse1F.md#redshouse1fmomwakeuptext) in `text/RedsHouse1F.asm`.
- **Return after defeat** — Without registered Kanto Center, the player returns to his mother in zone 430, tile (10, 6). She automatically treats her team. This relief also applies to the old saves without known Center. A visit to the home keeps the last registered Center. [Eidos video on Route 1](../build-atlas/vague12/retour/Bourg-Palette.mp4) with a Bulbasaur at 1 PV and a match triggered by the test.
- **Escort** — `PalletTownDefaultScript` monitor the line y = 1 as long as `EVENT_FOLLOWED_OAK_INTO_LAB` The teacher appears, joins the player and leads him to the lab. `text/PalletTown.asm` → [`_PalletTownOakHeyWaitDontGoOutText`](maps/PalletTown.md#pallettownoakheywaitdontgoouttext).
- **Oak's warning** — At z = 244 on Route 1, the first warning starts Professor Oak’s HeartGold theme (HGSS 1067, sequence 2093). Oak displays an exclamation mark and approaches the player. The town theme resumes at the boundary. The original `scripts/PalletTown.asm` puts the alert above the player. [Eidos recording](../build-atlas/route-1/oak/oak.mp4).
- **Escort in Gen V** — From the two starting tiles (x = 48 or 49), Oak keeps the same sprite in motion from Route 1 at Pallet Town. In (54, 269), he turns north, opens the door and enters in (54, 268). The player waits on his left before following him. The [test in Eidos](../eidos/tests/kanto_pilot.py) checks both routes.
- **Choice** — `OaksLabPlayerForcedToWalkBackScript` prevents premature departure. `OaksLabMonChoiceMenu`, a refusal leaves the three choices open. After confirmation, the rival takes the advantaged starter. Both start at level 5. `text/OaksLab.asm` → [`_OaksLabReceivedMonText`](maps/OaksLab.md#oakslabreceivedmontext).
- **First partner** — After adding the chosen Pokémon and saving the choice in quest state, the game displays its icon and level with the Pokémon receipt jingle (1304). Refusing the choice or failing to add a party member skips the reward. [Eidos recording with Charmander](../build-atlas/rivaux/starter/starter.mp4).
- **Les deux rivaux** — Dans le mod, le joueur prend la Poké Ball de gauche. Blue rejoint la table et prend celle du milieu. Red entre, prend la dernière, répond « ... » et repart. Blue remarque alors que Red est peu bavard. Cet ordre reste fixe. Le choix sauvegardé dans `starterChoice1g` donne à Blue le Pokémon avantagé et à Red le troisième, y compris sur les anciennes sauvegardes. La table reste vide lors des visites suivantes.
- **Défi de Blue** — Dans `scripts/OaksLab.asm`, `MUSIC_MEET_RIVAL` précède `TEXT_OAKSLAB_RIVAL_ILL_TAKE_YOU_ON`. Dans [blue.lua](../mods/kanto/blue.lua), le thème de rencontre de Pokémon Noir (`SEQ_BGM_E_RIVAL`, 1087) commence dès la première réplique de Blue. Le duel garde sa musique native. Au retour, le script rétablit la musique précédente après le fondu du moteur. [Capture Eidos](../build-atlas/rival/blue-labo/blue.mp4).
- **Duel** — In `engine/battle/core.asm`, `HandlePlayerBlackOut` exempts the laboratory from returning to the Centre in the event of defeat. In both cases, the teacher treats the team and the game sets `EVENT_BATTLED_RIVAL_IN_OAKS_LAB`.

Le [soin commun](../mods/kanto/heal_party.lua) attend la réussite du soin, puis joue une fois la séquence 2110. [Capture Eidos du duel](../build-atlas/soins/chen/chen.mp4) sur une copie de la sauvegarde de démonstration avec Salamèche à 1 PV. Après la défaite, le son démarre à 00:40 et Salamèche retrouve ses 20 PV.

To be controlled for each starter, with victory and then defeat on separate saves. Check the exit of the rival and access to [shop](viridian.md#shop).

## Delivery

- **Condition** — In `scripts/OaksLab.asm`, `.check_got_parcel` tests the presence of `OAKS_PARCEL` in the Bag. The delivery branch removes the parcel and launches the arrival of the rival.
- **Sequence** — `OaksLabOakGivesPokedexScript` masks both Pokédex, poses `EVENT_GOT_POKEDEX` and `EVENT_OAK_GOT_PARCEL`, then replaces the old man lying by his variant standing at [Viridian City](viridian.md#north-passage).
- **English** — `text/OaksLab.asm` → [`_OaksLabOak1DeliverParcelText`](maps/OaksLab.md#oakslaboak1deliverparceltext), [`_OaksLabOakMyInventionPokedexText`](maps/OaksLab.md#oakslaboakmyinventionpokedextext), [`_OaksLabOakGotPokedexText`](maps/OaksLab.md#oakslaboakgotpokedextext).
- **Gen V** — [parcel.lua](../mods/kanto/parcel.lua) reads `chenParcel` with states `carrying` and `delivered`. [main.lua](../mods/kanto/main.lua) keeps them in the save. Blue returns for the handover. Both devices leave the desk after “Take these with you!” and stay hidden on lab entry when the state is `delivered`.
- **To be checked** — Talk to the teacher without parcels, then with the parcel. Check the recovery after failure of the reward and the absence of second distribution after reloading.

## NavDex

Cette scène est propre au mod. Si le [NavDex](../mods/navdex/README.md) est actif,
la remise du Pokédex enregistre `navdexPending`. Dans le [laboratoire](../maps/plans/oaks-lab.json),
l’assistant 3 rejoint le joueur sur la rangée 11, devant les sorties 6 à 8.
Il remet l’objet 676, explique la recherche et retourne à sa place.
Si le sac est plein, le joueur recule et peut réessayer.

Le mod publie son identifiant d’objet sur `navdex.item`. Kanto réserve la remise
dans la zone 433 via `navdex.handover`. Les anciennes sauvegardes sans remise
en attente conservent le don automatique.
Les tests [du colis](../mods/kanto/tests/parcel.lua) et [du NavDex](../mods/navdex/tests/search.lua)
couvrent les trois sorties, la reprise après sauvegarde et le don unique.

## Map

- In `scripts/BluesHouse.asm`, `BluesHouseDaisySittingText` first checks `EVENT_GOT_TOWN_MAP`, then `EVENT_GOT_POKEDEX`. The rival's sister proposes the Card after the Pokédex.
- See `text/BluesHouse.asm` → [`_BluesHouseDaisyOfferMapText`](maps/BluesHouse.md#blueshousedaisyoffermaptext).
- To be checked with a full bag and then a free place. Only a successful donation must mask the map and validate its reception.

## Gen I reference sheets

[BluesHouse](maps/BluesHouse.md) · [OaksLab](maps/OaksLab.md) · [PalletTown](maps/PalletTown.md) · [RedsHouse1F](maps/RedsHouse1F.md) · [RedsHouse2F](maps/RedsHouse2F.md)
