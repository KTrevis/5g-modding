# Cap of Cerulean City · Roads 24 and 25

## Pepite Bridge

- After the [duel of Cerulean City](cerulean.md), five trainers staking the bridge. In `scripts/Route24.asm`, `Route24DefaultScript` watches (10, 15) and `EVENT_GOT_NUGGET`. The game relies on the deck layout to impose the fights. Another coach is out of this series.
- In `Route24CooltrainerM1Text`, the recruiter offers a Pepite. If the Bag is full, `EVENT_NUGGET_REWARD_AVAILABLE` makes the player back from a tile. After success, the game sets `EVENT_GOT_NUGGET` and then launches the fight against Ekans and Zubat level 15, sixth team of `RocketData` in `data/trainers/parties.asm`.
- A defeat leaves the Pepite acquired. The trigger does not play the fight again. Only the victory sets `EVENT_BEAT_ROUTE24_ROCKET`. Avoid conditioning access to Bill to the latter state.
- **English** — `text/Route24.asm` → [`_Route24CooltrainerM1NoRoomText`](maps/Route24.md#route24cooltrainerm1noroomtext), [`_Route24CooltrainerM1JoinTeamRocketText`](maps/Route24.md#route24cooltrainerm1jointeamrockettext).
- **Gen V** — Check the sight lines on [bridge](../maps/plans/route-24.json), then the nine trainers of `scripts/Route25.asm` on [Route 25](../maps/plans/route-25.json). Seismic Toss TM is optional.

## House of Bill

1. In `scripts/BillsHouse.asm`, both answers lead to the machine. The refusal adds a line. Bill's first form disappears at the entrance to the cabin. `EVENT_BILL_SAID_USE_CELL_SEPARATOR` allows the PC.
2. In `engine/events/hidden_events/bills_house_pc.asm`, the player must look up in front of the PC. The activation poses `EVENT_USED_CELL_SEPARATOR_ON_BILL`. Bill reappears in human form. `BillsHouseCleanupScript` poses `EVENT_MET_BILL` and `EVENT_MET_BILL_2`.
3. Talk to Bill again. `BillsHouseBillSSTicketText` gives `S_S_TICKET` for the S.S. Anne. A full bag leaves Bill available and guard him in place. Success sets up `EVENT_GOT_SS_TICKET` and moves the guard from [house burgled](cerulean.md#house-burglarized).
4. By coming out, `Route25ToggleBillsScript` in `scripts/Route25.asm` restores the first form if the separation remains unfinished. After obtaining the ticket, he masks the bridge recruiter, changes Bill's position and sets up `EVENT_LEFT_BILLS_HOUSE_AFTER_HELPING`. The PC then allows to consult his collection.

- **English** — `text/BillsHouse.asm` → [`_BillsHouseBillNoYouGottaHelpText`](maps/BillsHouse.md#billshousebillnoyougottahelptext), [`_BillsHouseBillUseSeparationSystemText`](maps/BillsHouse.md#billshousebilluseseparationsystemtext), [`_SSTicketNoRoomText`](maps/BillsHouse.md#ssticketnoroomtext), [`_SSTicketReceivedText`](maps/BillsHouse.md#ssticketreceivedtext).
- **Gen V** — Compare `data/maps/Route25_SeaCottage/map.json` and [local house](../maps/plans/route-25-house.json). Test an output before the PC, after separation and after the ticket. Control each return the shape of Bill, access to the PC and the absence of a second ticket.

## Gen V adaptation

[heading script](../mods/kanto/cape.lua) and [backup fields](../mods/kanto/cape_fields.lua) use the coordinates of matrix 281 for both roads and matrix 297 for the house. English dialogues are adapted. The teams follow sheets [Route 24](maps/Route24.md) and [Route 25](maps/Route25.md), with the talents and capabilities of the Gen V engine. Duel lines 26, 33, 34 and 42 give respectively one, two, three and four places. The old lines 60 and 65 opened the bandeau of Bianca.

- On Route 24, the five trainers each watch the other two columns of the bridge. The sixth is in the grasses to the west. Each victory persists separately. The recruiter in (169, 38) puts the Pepite before the fight. The Bag is full and the player who has just walked in front of him is back. The ticket remains accessible in case of defeat. The TM45 is in (168, 27).
- On Route 25, the nine trainers occupy the appropriate tiles from FireRed's plan. Fixed direction and detection distances avoid crossing the bushes. The TM19 is in (207, 25). The sign in front of the house is in (229, 27).
- Bill starts at (12, 8) with sprite 4132. He walks into the right pod. Stand at (6, 8) and face north to activate the PC at (6, 7).
- The camera follows the overhead pipe from the right pod to the left. The native field light brightens at the exit. Native PC and Teleport sounds accompany the transfer. Bill appears at (5, 6) with his HGSS sprite on slot 118, walks around the desk and waits at (9, 8). If the exit is blocked, the PC lets the player retry.
- `billStage` starts unset and changes to `machine`, then `human`. Returning to Route 25 before separation cancels the first step. After separation, the player can return for the ticket. Only adding the ticket to the Bag sets `gotSSTicket`, which moves the [Cerulean guard](../mods/kanto/cerulean.lua).
- On returning to Route 25 with the ticket, `billStage` changes to `returned`. The recruiter disappears and Bill moves to (12, 8). His PC opens Pokédex entries and notes on Eevee and its three evolutions.

## Verification

- The [Lua simulation](../mods/kanto/tests/cape.lua) tests the sixteen teams, the two issues of the fight against the recruiter, the Bag full, the two answers to Bill, the exits and recaptures, the player's management at the PC, the single ticket distribution and the collection. Launch `lua mods/kanto/tests/cape.lua` from the root.
- In Eidos, separate trials confirmed the victory against the first coach and against the recruiter, the Nugget, the presence of the nine drivers on Route 25, the two forms of Bill, the passage through the cabins and the distribution of the ticket. The [single-screen recording](../build-atlas/refonte/light-bill/bill.mp4) starts beside Bill on a disposable save and covers both conversations, the PC, the transfer and the ticket. It uses the MAX setting and no audio. Blocked placement and a full Bag were tested in Lua.
- To check in, the continuous crossing of the bridge at home, the other teams, the recovery after defeat and the return from home to the guard. The scripts do not lay any additional locks between the rival, the bridge and Bill.

## Gen I reference sheets

[BillsHouse](maps/BillsHouse.md) · [Route24](maps/Route24.md) · [Route25](maps/Route25.md)
