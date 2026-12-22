# From Lavender Town to Celadon City via Routes 8 and 7

[Progress](walkthrough.md) · [Saffron City Guards](passages.md) · [Celadon City](celadon.md) · [Script](../mods/kanto/west.lua)

## Trail verified in Eidos

The coordinates of the roads are local to the plans. Matrix 281 adds (160, 160) on Route 8 and (128, 160) to Route 7.

1. Leave Lavender Town to the west. On [Route 8](../maps/plans/route-8.json), bypass the trees south and then go east of the grove. Along the cliff north of the four trainers. Go west of the tall grasses and follow row 23 west. Go up in column 36. The underground house is in (36, 10), near the sign (38, 11).
2. In [vestibule is](../maps/plans/underground-path-7-8-route-8.json), a traveler indicates where to buy drinks. Place in (5, 3) and walk to the left to get off.
3. In [underground](../maps/plans/underground-path-7-8-b1f.json), from the landing (58, 3) and cross row 4 west. At the landing (4, 3), walk to the right. In [West entrance](../maps/plans/underground-path-7-8-route-7.json), a traveller evokes a sleeper west of Celdon City.
4. Exit on [Route 7](../maps/plans/route-7.json). The sign is in (1, 20). Turn the house east, go up in column 6 then follow row 16 west to Celedon City. To return, use the same vestibules. In the underground, climb from (58, 3) walking to the right.

The two descent stairs and the two climbs use native transitions. Crossing remains possible without Cut and without drink. The [guards](../mods/kanto/passages.lua) retain their controls and their shared condition.

## Interactions

- The [nine Route 8 teams](maps/Route8.md#teams)s occupy tiles adapted to the Gen V card. In order of the map, Vic, Cyril, Emil, Iris, Otis, Nell, Faye, Roy and Lily use fields `beatRoute8Trainer1` to `beatRoute8Trainer9`. A victory ends the challenges of this coach. After a defeat or a tie, he can revive a duel. Faye uses the native line 575 for his five partners. Vic's range is limited to three tiles to preserve access to the home.
- The openings of the fence in (69, 18) and (55, 21) welcome two native Black shrubs, sprite 108. The Cascade Badge and an off-the-shelf partner who knows Cut allow them to be removed separately. Fields `cutRoute8East` and `cutRoute8West` memorize each opening.
- The [hidden objects from the underground](maps/UndergroundPathWeastEast.md#hidden-interactions) are at the pillars in (44, 3) for the Élixir, object 40, and in (20, 3) for Peptic, object 92. The Bag keeps the object in full on site. Fields `westTunnelElixir` and `westTunnelNugget` prevent a second donation.
- The English dialogues are specific to the mod. The reference sheets are [Route8UndergroundSignText](maps/Route8.md#route8undergroundsigntext), [Route7UndergroundPathSignText](maps/Route7.md#route7undergroundpathsigntext), [UndergroundPathRoute8GirlText](maps/UndergroundPathRoute8.md#undergroundpathroute8girltext) and [UndergroundPathRoute7MiddleAgedManText](maps/UndergroundPathRoute7.md#undergroundpathroute7middleagedmantext).

## Verification

From the root, launch `lua mods/kanto/tests/west.lua` and `lua mods/kanto/tests/parcel.lua`. Tests simulate such things as full bag, Cut refusal, prerequisites, sightlines, defeat, equality and reloading.

The `build-atlas/vague5/ouest/Ouest.mp4` video assembles 24 Eidos shots on temporary copies of the profile. The fighting uses Alakazam level 75 with Psychic. Cut scenes use Charmander level 17 with the badge and HM01, except for the first attempt without CS. The isolated movements and interactions use the nine preloaded wins. The last chapter connects the seven areas on foot without repositioning, without cutting the shrubs and without opening Saffron City. The two senses of the underground are filmed. The montage shows the upper screen without sound. The fighting is accelerated about 4.2 times and the long crossings 2.3 times. The Bag full, defeat, equality and restoration of backup are covered by the simulations.
