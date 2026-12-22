# Cyclable Track · Roads 16 to 18

The [route to Fuchsia City](routes-12-18.md) manages both Snorlax. [The track](../mods/kanto/cycling.lua) does not read either of the two states of SnorlaX. The player can reach Fly's house before the wake-up of Route 16. The coordinates below are local to the plans. The Z origins of zones 536, 539 and 542 are 160, 224 and 352.

## Two accesses from Celadon City

- To the north, the [Plan of Route 16](../maps/plans/route-16.json) closes the breach in (63, 41). A Cut tree replaces the panel in (55, 41). It takes the Badge Cascade and a partner who knows Cut. The tree remains cut after backup, like the other shortcuts of the mod.
- The north passage of post 538 remains open without bicycles. House 537 is located to the west in (32, 35). The resident gives the HM02 once. The full bag allows a new test. The Lightning Badge changes its explanation, without conditioning the donation. [Fly menu](field-moves.md) offers the cities of Kanto already visited.
- To the south, the passage through (53, 43) depends on the Snorlax of this road. Controls at stations 538 and 543 check the bicycle in the Bag. They bar the entire width of the corridor to the west of the guard. A player arriving from the track can always exit eastward. The control is re-armed behind him. The module does not force either the bike climb or the automatic descent of the slope. It does not maintain any condition of movement beyond the posts.
- Each upper floor (718 and 720) has two pairs of binoculars. Face a stand and press A to look through it. The boy in 720 offers once a single Excelangue named MARC for a Flagadoss. A cancellation or refusal of exchange retains the original partner.

## From the top to the south post

The six top trainers, the ten of the [Route 17](../maps/plans/route-17.json) and the three [Route 18](../maps/docs/route-18.md) Birders each have their own state of victory. The eye and dialogue launch the same fight. The teams keep Red's species and levels. The names, English texts, combat capabilities and sight detection distances are adapted. The Birders use a Black Top-Dressor. The South Post employs the policeman 72.

| Hidden item | X | Local Z on Route 17 |
| --- | ---: | ---: |
| Super candy | 37 | 14 |
| Healing | 27 | 45 |
| PP Plus | 42 | 72 |
| Reminder Max | 25 | 91 |
| Elixir Max | 30 | 121 |

The [bridge](../maps/docs/route-17.md) splits into two lanes at Z 39. The west lane occupies X 24–33. The east lane passes below the arches at X 39–43. Both lanes merge at Z 117. Join Route 18 by X 31. Follow the road west, then descend to X 14. Cross the post east and follow Z 19 to arrive at Fuchsia City.

## References and verifications

- The scripts and objects of maps [Route16](maps/Route16.md), [Route17](maps/Route17.md) and [Route18](maps/Route18.md) give the groups of trainers. In pokered, consult the English labels `_Route16Biker1BattleText`, `_Route17Biker1BattleText` and `_Route18CooltrainerM1BattleText` of their files `text/Route*.asm`. The teams appear in `data/trainers/parties.asm`, the finds in `data/events/hidden_events.asm`.
- For HM02, see `text/Route16FlyHouse.asm`, labels `_Route16FlyHouseBrunetteGirlReceivedHM02Text` and `_Route16FlyHouseBrunetteGirlHM02NoRoomText`. Controls come from `scripts/Route16Gate1F.asm` and `scripts/Route18Gate1F.asm`, `_Route16Gate1FGuardNoPedestriansAllowedText` and `_Route18Gate1FGuardYouNeedABicycleText` in the corresponding texts. See also `data/events/trades.asm` for MARC.
- Launch `lua mods/kanto/tests/cycling.lua` and `lua mods/kanto/tests/parcel.lua`. Simulations cover the conditions of Cut, the rotation of the resident, refusals and retakes, the save, the two senses of the posts and the 19 fights.
- In Eidos, the shots start from backup copies positioned by stage. They show the north branch without bicycle, the two controls, objects, fighting and connections to Fuchsia City. The long descent uses victory states to avoid repeating duels.
