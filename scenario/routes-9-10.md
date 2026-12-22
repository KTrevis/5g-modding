# Roads 9 and 10 · From Cerulean City to Lavender Town

## Walkthrough

1. Exit from Cervean City eastward. The closing of [Route 9](../maps/plans/route-9.json) requires to pass through the shrub in (3,17). It is necessary to the Badge Cascade and a Pokémon out of Egg who knows Cut. Refuse leaves the passage closed. Confirm removes the shrub and records `cutRoute9`, including on return.
2. The TM30 is down to the west. Follow the runway east on line 22. Go up column 53, move from a tile to the left line 15, then go up line 11. The sign in (30.16) recalls the direction of the river.
3. On [Route 10](../maps/plans/route-10.json), go down to line 18, follow the herbs and then bypass the Centre east. Its entrance is (22.29). The sign (16.30) explains that Flash is optional. The north entrance of [Rock Tunnel](rock-tunnel.md) is (17.28).
4. The south exit is in (6.79). Read the sign in (13.81). To the east, descend in column 16, then join column 11. To the west, follow the edges to the corner of Wren. Both paths join [Lavender Town](lavender.md) by columns 9 to 11. The bank of the Power Plante remains optional.

The coordinates are local to the plans. Add (192.64) for field 514 and (256.64) for field 509 in matrix 281.

## Objects

| Road | Box | Interaction | Backup |
| --- | --- | --- | --- |
| 9 | (14,26) | Ball visible, TM30 Teleport | `route9Teleport` |
| 9 | (23,14) | Wall west of the edge, Oil | `route9Ether` |
| 10 | (13,30) | Fence west of the north panel, Super Potion | `route10SuperPotion` |
| 10 | (10,83) | Paroi east of Glen, Max Oil | `route10MaxEther` |

Interact against the tile. A full bag preserves the object. A successful distribution disables the collection after backup and reloading.

## Trainers

- Sheets [Route 9](maps/Route9.md) and [Route 10](maps/Route10.md) give teams and reference events `EVENT_BEAT_ROUTE_9_TRAINER_0` to `_8` and `EVENT_BEAT_ROUTE_10_TRAINER_0` to `_5`. English dialogues and target lines are specific to the design of the mod.
- Route 9 brings together Ivy, Ashby, Dale, Cleo, Flint, Bert, Wes, Doug and Pip. Their victories use `beatRoute9Trainer1` to `beatRoute9Trainer9`.
- Route 10 brings together Watts on the Power Plante, Glen and Reed shore to the south, Luz and Gran to the north and Wren near Lavender Town. Their victories use `beatRoute10Trainer1` to `beatRoute10Trainer6`.
- Entering the field of vision or talking to the trainer triggers the fight. A defeat or tie allows a new try. After the victory, speaking to the trainer allows you to reread his final reply.
- The states are independent of the battles of the Rock Tunnel, the Power Plant and the Tower.

## Verification

From the root, launch `lua mods/kanto/tests/east.lua` and `lua mods/kanto/tests/parcel.lua`. The first test the conditions of Cut, the indicator panels, the four objects, the sightlines, the fifteen teams, defeat, equality and reloading. The second controls the integration of Kanto's quests.
