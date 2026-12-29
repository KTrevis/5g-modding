// Named terrain supplies behaviour and geometry. A texture is an independent
// override for the horizontal surface, resolved against the game's TEX0.
use serde::{Deserialize, Deserializer, Serialize};

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Terrain {
    Grass,
    Path,
    Flowers,
    TallGrass,
    Water,
    SeaRock,
    Deckhouse,
    BowNorth,
    BowSouth,
    Fence,
    LeagueWall,
    LeagueArch,
    StonePost,
    Bridge,
    BridgeEw,
    Blocked,
    Ledge,
    PathLedge,
    Cave,
    CaveWall,
    CaveRim,
    CaveRock,
    CaveFloor,
    CavePlateau,
    CaveLadderUp,
    CaveLadderDown,
    CaveSwitch,
    CavePit,
    LadderUp,
    LadderDown,
    Cliff,
    UpperCliff,
    /// A thin cliff between two levels. The compiler finds it in the relief.
    #[serde(skip_deserializing)]
    Terrace,
    Plateau,
    PlateauEdge,
    StairsNorth,
    Stairs,
    CliffEntrance,
    WestLedge,
    EastLedge,
    /// Water that falls one level over a single row.
    Waterfall,
    /// Fresh snow, which keeps footprints.
    Snow,
    /// Handholds on a slope. A script decides who may climb.
    Climb,
    Tree,
    ForestTree,
    Shrub,
    Hedge,
    /// The flowered hedge of the original game.
    FlowerHedge,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(untagged, deny_unknown_fields)]
pub enum Cell {
    Auto(Terrain),
    Texture(String),
    Pavement { pavement: String },
    Rounded { rounded: String },
    Painted { terrain: Terrain, texture: String },
    // A fence stands in the middle of its tile. The half facing the road
    // takes the road's ground, so the road ends at the foot of the fence.
    Verge { terrain: Terrain, verge: String, outer: Option<String> },
}

impl Cell {
    pub fn terrain(&self) -> Terrain {
        match self {
            Self::Pavement { .. } => Terrain::Path,
            Self::Auto(t)
            | Self::Painted { terrain: t, .. }
            | Self::Verge { terrain: t, .. } => *t,
            Self::Texture(_) | Self::Rounded { .. } => Terrain::Grass,
        }
    }

    pub fn texture(&self) -> Option<&str> {
        match self {
            Self::Auto(_) => None,
            Self::Verge { outer, .. } => outer.as_deref(),
            Self::Texture(id)
            | Self::Pavement { pavement: id }
            | Self::Rounded { rounded: id }
            | Self::Painted { texture: id, .. } => Some(id),
        }
    }

    pub fn verge(&self) -> Option<&str> {
        match self {
            Self::Verge { verge, .. } => Some(verge),
            _ => None,
        }
    }
}

pub type Row = Vec<Cell>;

pub fn legacy(row: &str) -> Result<Row, String> {
    use Terrain::*;
    row.chars()
        .map(|ch| {
            Ok(Cell::Auto(match ch {
                '.' => Grass,
                ':' => Path,
                'f' => Flowers,
                'g' => TallGrass,
                '~' => Water,
                '=' => Fence,
                '#' => Blocked,
                'v' => Ledge,
                'V' => PathLedge,
                'T' => Tree,
                _ => return Err(format!("Unknown legacy format symbol: {ch}")),
            }))
        })
        .collect()
}

pub fn rows<'de, D: Deserializer<'de>>(d: D) -> Result<Vec<Row>, D::Error> {
    #[derive(Deserialize)]
    #[serde(untagged)]
    enum Input {
        Named(Row),
        Legacy(String),
    }
    Vec::<Input>::deserialize(d)?
        .into_iter()
        .map(|row| match row {
            Input::Named(cells) => Ok(cells),
            Input::Legacy(text) => legacy(&text).map_err(serde::de::Error::custom),
        })
        .collect()
}
