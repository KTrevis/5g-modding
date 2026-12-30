# Route 16

- [road](../plans/route-16.json) is located in Zone 536 and Blocks 872 to 875. [house](../plans/route-16-house.json) is located in Area 537 and Block 876. [post](../plans/route-16-gate.json) is located in Field 538 and Block 877.
- The local atlas FireRed and LeafGreen gives the rectangle [1824, 1664, 2848, 2688[ at 16 pixels per tile. Use `./scripts/maps/pokemaps-cli screenshot gen3-kanto --bounds 1824,1664,2848,2688 --with-interiors`. Useful framing begins in [2144, 2112]. The sea fills the off-map margin to the north and west.
- The house takes over plan `route-16-house/area`. The door [32, 35] returns in [32, 36]. The exit mat covers [5, 10] to [7, 10].
- The atlas does not provide any interiors of the post. The two independent passages take the exterior openings, in X 43 and 48, at lines 35 to 37 and 42 to 44. In the post, the carpets are in X 3 and 14 at lines 4 to 6 and 10 to 12. The north passage joins the house. The south passage joins to the runway. A staircase serves the stage created in Kenon (718). Bicycle controls and scenario events are not simulated.

## Fittings

- The road is reached Celedon City at lines 42 to 44.
- The paved approach and tall grass continue south into [Route 17](route-17.md), between the fences at X 23 and 44.

## Place and carpet rendering

- `double_gate: [43, 34]` places the north-west corner of the post on a 6 × 11 tiles blocked rectangle in the same block. The mesh has four awnings and two roof panels. The passages remain defined in `warps`.
- `room.tiled_carpet: true` repeats the pattern at 16 texels per tile. The home carpet measures 6 × 4 tiles. It uses three 32 × 32 texal patterns in width and two in depth. The other pieces retain their default rendering.
