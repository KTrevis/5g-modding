# Route 18

- [Outside](../plans/route-18.json) in zone 542, blocks 896 and 897. Departure in [40, 19].
- [Post](../plans/route-18-gate.json) in zone 543, Block 898. The 40961 has two side accesses and a roof wider than in the atlas.
- The PokéMaps plan of FireRed and LeafGreen starts in [2144, 4864]. A tile measures 16 pixels. The rectangle of 64 × 32 tiles excludes the right and lower edges.
- The atlas does not provide any interiors for this post. The ground floor takes over the furniture of Kenon. The [first floor](../plans/route-18-gate-upper-floor.json) is an original creation in zone 720, Block 1360.

```sh
./scripts/maps/pokemaps-cli screenshot gen3-kanto --bounds 2144,4864,3168,5376 --grid 16 --with-interiors
```

## Route 18 Post

- The six side passages keep their indices from 0 to 5. The three lines of the carpet remain free.
- On 1F, start from [10], 10] to the right. The staircase in [11, 10] connects passage 6 of 1F to passage 0 of the floor. To go down, from [12], 10] left.
- The position of the staircase and the layout of the floor are deduced. The reading room takes up the dimensions of the 1F, its materials and its two windows. Two libraries occupy the southwest corner. A clear passage surrounds the table and the two chairs.

## Fittings

- To the north, the road arrives from [Route 17](route-17.md) in X 29 to 38 and turns west to find the track in X 10 to 18.
- To the east, lines 18 to 20 join lines 50 to 52 of Fuchsia City.
- The two Z 8 edges leave the X 14 passage to go back to Route 17.
- The western and eastern thresholds of the post are X 42 and 50, Z 18 to 20. They correspond to tiles X 1 and 15, Z 6 to 8 of the post.
- From the eastern exit, descend in [51, 22] then turn left to reach the tall grasses in X 42 to 47 and Z 23 to 26.
- The reefs use the transparent texture `km154_074` on the water. Placed them all as 3D objects caused a crash of Eidos when unloading the west block.
