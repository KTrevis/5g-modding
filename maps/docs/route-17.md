# Route 17 · Cycling Road

[Zone 539](../plans/route-17.json) uses chunks 884–891. Its 64 × 128 tiles start at (0, 224) in matrix 281. The [Cycling Road scenario](../../mods/kanto/zones/routes/cycling.lua) keeps the bicycle checks in the two gatehouses.

## HeartGold reference

The offline atlas uses 16 pixels per tile, with east and south limits excluded.

```sh
./scripts/maps/pokemaps-cli screenshot gen4-johto --bounds 17120,4544,18144,6592 --grid 16
```

HeartGold land members 176–179 supply the bridge footprint. Add 18 to their local X coordinates and stack their rows from north to south. Terrain codes 1648 and 1649 identify 1,800 traversable tiles on the bridge. The north approach keeps the connection to Route 16 and its tall grass. The south exit joins Route 18 across ten tiles.

| Local rows | Open columns, inclusive |
| --- | --- |
| 0–11 | Route 16 approach, narrowing from 28–43 |
| 12–31 | 29–43 |
| 32–38 | 24–43 |
| 39–116 | 24–33 and 39–43 |
| 117–124 | 24–43 |
| 125–127 | 29–38 |

The lanes split around a narrow gap with two steel supports and a pink railing on each side. The eastern lane passes under 26 arches. The western lane has a wide shoulder. Both remain level in Kenon. The original descent and automatic bicycle movement are not simulated. The original models include the road, arrows, shoulders, rails, lamp posts and rocky islets. Field models 302 and 303 supply the 14 light effects and 26 arches.

Run the following scripts from the checkout to regenerate the eight half-blocks and 30 textures from the supplied HeartGold archive.

~~~sh
python3 assets/models/hgss/cycling/extract.py
python3 assets/models/hgss/cycling/bridge.py
./scripts/maps/kenon-map sync
~~~

The converter keeps the material bindings and flattens the deck against the collision grid. It extends both water surfaces to the edges of the wider viewport. The plan supplies movement and encounters. The imported models supply the visible terrain.

Clay stands at (30, 18) on the north deck. The other nine trainers and five hidden items retain their positions. Five signs use HeartGold model 31 on the central railing at X 34 and Z 47, 62, 77, 92 and 111. Their interactions face the west lane.

Run `python3 -m unittest maps.tests.test_route17` for lane widths and arch placement. Run `lua mods/kanto/tests/cycling.lua` for trainer battles, hidden items, gates and rewards.
