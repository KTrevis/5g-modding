# Red — VS portrait

- [MasterDVD007 published the VS screen](https://www.deviantart.com/masterdvd007/art/Pokemon-HG-SS-VS-Trainer-Red-138983042) and credited **Da-Suspect** for the eyecatch. The post does not specify reuse terms.
- All 3,341 visible pixels of `red-vs.png` match the source at (160, 49) in a 96 × 64 crop. The source cuts off the hand at the right edge.
- The [back poses](backs.png) match [mid117’s original sheet](https://www.deviantart.com/mid117/art/%5BRequested%5D-PKMN---Red-And-Blue-Backsprite-859939549) pixel for pixel. Credit **mid117** when using them.

## Integration into Kanto

The identifiers are in [rival_sprites.lua](../../../mods/kanto/data/rival_sprites.lua). The player retains both Black's back models. The old man retains model 6.

| Trainer | Field | Class | VS | Back |
| --- | --- | --- | --- | --- |
| Red | 0x3125 | 122 | 78 | 7 |
| Blue | 12548 | 117 | 68 | 8 |

- Red uses HGSS member 170 of `a/0/8/1` for walking. The launcher and
  `./scripts/assets/game-assets prepare` import the animated battle fronts from Black 2 or White 2
  (`a/0/7/1`, picture 187 for Red and 137 for Blue). Kanto stores them after
  Black’s original pictures in `a/0/7/2` at 896–903 and 856–863 respectively.
- Red's VS banner is added after Black's, and Bianca's VS banner remains intact. The campaign's 491 and 594 profiles create dedicated copies for Red's teams of four and six Pokémon. Battle lines are limited to "..." and "...!".
- The 812 × 326 sheet contains five poses per row at double scale. Red occupies the top row and Blue the bottom row.
- The board and VS banner converter retains a transparent colour and no more than fifteen visible colors. Run `build.py --check` with the HeartGold cache Python to control mod resources. Without option, it regenerates them.
- The capture demonstrations accept the `instructor` field with the back number. The poses are synchronized for `releaseFrame = 36`.
- The `./scripts/game/play-trio` prototype puts the player on the left, Red in the centre and Blue on the right. The first two Poké Balls cross to place Charizard in the center and Venusaur on the left. Blue sends Blastoise to the right. The player commands Charizard and the AI commands both partners.

## Back animation

Each drawing has four MCSS cells. One arm in the foreground, the head, bust and second arm each have a NANR track. Pivot coordinates are expressed in pixels in the 80 × 80 drawing. The 256 × 128 texture contains the twenty cropped cells. Two NMCR groups select the idle and throwing poses.

The engine triggers the effect at the 36th frame. The Ball appears about fourteen frames later in the demo. The hand remains raised until then. The last pose remains displayed during the follow-up of the Ball. The trainer retains his projection in perspective while the Ball passes in orthographic projection.
