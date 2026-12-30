# HGSS sprite references

Run `./scripts/assets/game-assets catalog` from the repository root. Open the
local gallery (`extract/heartgold/catalog/index.html`) or use
`./scripts/assets/game-assets catalog --find erika`. Check the archive and member in
`sources`. The catalog is generated locally from the Japanese HeartGold ROM.

The original supplied archive was `hgss-terrain-combat.zip`. Only its historical
indexes and credits are maintained here. The old PNG paths are archival names.

| Historical index | Contents | Credit |
| --- | --- | --- |
| [Overworld](overworld/index.csv) | 80 sheets, 12 poses each | [Dragoon](overworld/README.txt) |
| [Battle](battle/index.csv) | 193 portraits, including variants | [MufasaKong](battle/README.txt) |

Dragoon appreciates credit. Further redistribution terms were unspecified.
Sheet numbers are independent of ROM members and Kenon character codes.
For example, Erika was sheet 46, uses member 165 of `a/0/8/1` and has code 142.

Use the [walking recipes](../../heartgold/sprites.tsv) and
[portrait recipes](../../heartgold/portraits.tsv) to add a character.
See the [overworld guide](../compat-overworld.md) and [battle guide](../compat-battle.md).
