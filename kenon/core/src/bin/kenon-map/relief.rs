//! Real ground levels for outdoor maps and caves. Each `stairs` cell climbs one
//! level northward. The solver floods the walkable ground from flight to flight,
//! seats buildings and trees on the level around them and lets cliffs, which
//! nobody walks on, join the levels on both sides.
use super::*;

/// Planes of the game's distance table (overlay 21), by half tile of height.
/// A block is 32 tiles wide and centred, hence the negative intercepts.
const FLAT: ([usize; 25], i32) = (
    [
        114, 1, 4, 24, 0, 120, 14, 111, 35, 565, 463, 175, 102, 577, 406, 226, 101, 346, 586, 280,
        278, 54, 98, 366, 260,
    ],
    -4,
);
const FULL: ([usize; 87], i32) = (
    [
        514, 515, 11, 479, 504, 569, 3, 496, 122, 590, 60, 412, 63, 570, 103, 497, 56, 594, 59,
        499, 115, 566, 75, 481, 104, 522, 71, 483, 12, 46, 47, 564, 96, 568, 0, 498, 9, 563, 2,
        571, 73, 482, 69, 521, 7, 501, 6, 503, 76, 502, 72, 292, 68, 477, 10, 561, 118, 562, 54,
        110, 119, 480, 58, 426, 57, 197, 53, 513, 290, 531, 377, 388, 579, 599, 578, 336, 299, 492,
        365, 418, 205, 181, 330, 244, 423, 389, 357,
    ],
    -34,
);
const HALF: ([usize; 57], i32) = (
    [
        231, 415, 589, 542, 478, 66, 49, 65, 62, 61, 19, 23, 52, 44, 112, 13, 46, 18, 38, 472, 0,
        17, 16, 113, 15, 40, 30, 48, 116, 45, 50, 383, 379, 382, 540, 477, 285, 266, 434, 54, 375,
        209, 294, 426, 572, 282, 431, 290, 429, 305, 288, 599, 283, 354, 492, 557, 205,
    ],
    -20,
);
const HIGHEST: f32 = 10.;

#[derive(Clone, Copy, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Side {
    North,
    South,
    East,
    West,
}

#[derive(Serialize, Deserialize, Default)]
#[serde(deny_unknown_fields)]
pub struct Spec {
    /// Total climb of a flight, by any of its cells. By default each row climbs half a tile.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub flights: Vec<Flight>,
    /// Plain ground that slopes, where a level also rejoins another on foot.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub slopes: Vec<Slope>,
    /// Height of a stretch of ground that no walk joins to the rest of the map,
    /// such as the far side of a cave. Its other parts follow.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub levels: Vec<Level>,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Level {
    pub at: [usize; 2],
    pub height: f32,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Flight {
    pub at: [usize; 2],
    pub rise: f32,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Slope {
    pub bounds: [usize; 4],
    pub up: Side,
    pub rise: f32,
}

/// Corner heights in tiles, in the order SW, SE, NE, NW.
pub type Corners = [f32; 4];

#[derive(Clone, Copy, PartialEq)]
enum Kind {
    Walk,
    Stairs,
    Water,
    /// Jumped one way. As in the original games, both sides lie level.
    Ledge,
    Block,
    Rock,
}

/// Ground of one zone, read from the map it shares with its neighbours.
pub struct Relief {
    field: Arc<Field>,
    origin: [usize; 2],
    size: [usize; 2],
}

pub struct Field {
    width: usize,
    cells: Vec<Corners>,
    kinds: Vec<Kind>,
    corners: Vec<f32>,
    cave: bool,
}

fn climb(up: Side, rise: f32) -> Corners {
    match up {
        Side::North => [0., 0., rise, rise],
        Side::South => [rise, rise, 0., 0.],
        Side::East => [0., rise, rise, 0.],
        Side::West => [rise, 0., 0., rise],
    }
}

/// The two corners shared with a neighbour, west to east or south to north.
fn edge(c: &Corners, side: Side) -> [f32; 2] {
    match side {
        Side::North => [c[3], c[2]],
        Side::South => [c[0], c[1]],
        Side::East => [c[1], c[2]],
        Side::West => [c[0], c[3]],
    }
}

const SIDES: [(i32, i32, Side, Side); 4] = [
    (0, -1, Side::North, Side::South),
    (0, 1, Side::South, Side::North),
    (1, 0, Side::East, Side::West),
    (-1, 0, Side::West, Side::East),
];

/// Terrain with its own fixed heights cannot follow the solved ground.
pub fn validate(plan: &Plan) -> Result<()> {
    if plan.room.is_some()
        || !plan.north_flights.is_empty()
        || plan.forest_edges
        || plan.pass_margin.is_some()
        || plan.rows.iter().flatten().any(|c| {
            matches!(
                c.terrain(),
                Plateau | PlateauEdge | CavePlateau | StairsNorth | CaveLadderUp | CaveLadderDown
            )
        })
    {
        return Err(format!("Zone {}: relief needs a map without plateaus", plan.zone).into());
    }
    Ok(())
}

/// One zone and its first tile on the map.
pub type Part<'a> = (&'a Plan, &'a [bool], [usize; 2]);

/// Solve a zone on its own, as if its neighbours did not exist.
pub fn solve(plan: &Plan, blocked: &[bool]) -> Result<Option<Relief>> {
    let map = solve_map(&plan.rows, &[(plan, blocked, [0, 0])])?;
    Ok(map.and_then(|field| field.zone(plan, [0, 0])))
}

/// Solve every zone of a map at once, so that levels continue across borders.
pub fn solve_map(rows: &[Row], parts: &[Part]) -> Result<Option<Arc<Field>>> {
    let zone = parts.iter().map(|(p, ..)| p.zone).min().ok_or("Empty map")?;
    for (plan, ..) in parts {
        let flights = plan.relief.as_ref().is_some_and(|r| !r.flights.is_empty());
        if flights && !plan.rows.iter().flatten().any(|c| c.terrain() == Stairs) {
            return Err(format!("Zone {}: relief without stairs", plan.zone).into());
        }
    }
    let wanted = parts.iter().any(|(p, ..)| p.relief.is_some())
        || rows.iter().flatten().any(|c| c.terrain() == Stairs);
    if !wanted {
        return Ok(None);
    }
    let (w, h) = (rows[0].len(), rows.len());
    let at = |x: i32, z: i32| {
        (x >= 0 && z >= 0 && x < w as i32 && z < h as i32).then(|| z as usize * w + x as usize)
    };
    // Tiles outside every zone are mountain, as far as heights are concerned.
    let mut blocked: Vec<Option<bool>> = vec![None; w * h];
    for (plan, solid, [ox, oz]) in parts {
        for (i, &solid) in solid.iter().enumerate() {
            let (x, z) = (i % plan.width(), i / plan.width());
            if plan.chunks[z / 32 * (plan.width() / 32) + x / 32] != 0 {
                blocked[(oz + z) * w + ox + x] = Some(solid);
            }
        }
    }
    let mut kinds: Vec<Kind> = (0..w * h)
        .map(|i| {
            let cell = &rows[i / w][i % w];
            match cell.terrain() {
                Water | SeaRock => Kind::Water,
                Stairs => Kind::Stairs,
                Ledge | PathLedge | WestLedge | EastLedge => Kind::Ledge,
                Cliff | UpperCliff | CliffEntrance | CaveWall | CaveRim => Kind::Rock,
                Blocked if cell.texture() == Some(mesh::BACKDROP) => Kind::Rock,
                _ => match blocked[i] {
                    None => Kind::Rock,
                    Some(true) => Kind::Block,
                    Some(false) => Kind::Walk,
                },
            }
        })
        .collect();
    // Doors and ladders are blocked for the mesh but the player stands there.
    for (plan, _, [ox, oz]) in parts {
        for warp in &plan.warps {
            let i = (oz + warp.at[1]) * w + ox + warp.at[0];
            if kinds[i] == Kind::Rock {
                kinds[i] = Kind::Block;
            }
        }
    }
    let flights: Vec<([usize; 2], f32)> = parts
        .iter()
        .flat_map(|(p, _, [ox, oz])| {
            p.relief.iter().flat_map(|r| &r.flights).map(move |f| ([ox + f.at[0], oz + f.at[1]], f.rise))
        })
        .collect();

    // Shape of each cell above its lowest corner.
    let mut shape = vec![[0f32; 4]; w * h];
    let mut used = vec![false; flights.len()];
    let mut seen = vec![false; w * h];
    for i in 0..w * h {
        if kinds[i] != Kind::Stairs || seen[i] {
            continue;
        }
        let (x, z) = (i % w, i / w);
        let wide = (x..w)
            .take_while(|&a| kinds[z * w + a] == Kind::Stairs)
            .count();
        let deep = (z..h)
            .take_while(|&b| kinds[b * w + x] == Kind::Stairs)
            .count();
        let inside = |[a, b]: [usize; 2]| a >= x && b >= z && a < x + wide && b < z + deep;
        for b in z..z + deep {
            for a in x..x + wide {
                if kinds[b * w + a] != Kind::Stairs {
                    return Err(format!(
                        "Zone {}: the flight at ({x}, {z}) is not a rectangle",
                        zone
                    )
                    .into());
                }
                seen[b * w + a] = true;
            }
        }
        let mut rise = deep as f32 / 2.;
        for (k, flight) in flights.iter().enumerate().filter(|(_, f)| inside(f.0)) {
            rise = flight.1;
            used[k] = true;
        }
        let step = rise / deep as f32;
        if step != 1. && step != 0.5 {
            return Err(format!(
                "Zone {}: the flight at ({x}, {z}) must climb 0.5 or 1 per row",
                zone
            )
            .into());
        }
        for b in z..z + deep {
            for a in x..x + wide {
                shape[b * w + a] = climb(Side::North, step);
            }
        }
    }
    if used.contains(&false) {
        return Err(format!(
            "Zone {}: relief names a flight that does not exist",
            zone
        )
        .into());
    }
    let slopes = parts
        .iter()
        .flat_map(|(p, _, o)| p.relief.iter().flat_map(|r| &r.slopes).map(move |s| (*p, *o, s)));
    for (plan, [ox, oz], slope) in slopes {
        let [x, z, sw, sh] = slope.bounds;
        let length = if matches!(slope.up, Side::North | Side::South) {
            sh
        } else {
            sw
        };
        let step = slope.rise / length as f32;
        if x + sw > plan.width() || z + sh > plan.rows.len() || (step != 0.5 && step != 1.) {
            return Err(format!("Zone {}: invalid slope {:?}", plan.zone, slope.bounds).into());
        }
        for b in oz + z..oz + z + sh {
            for a in ox + x..ox + x + sw {
                if kinds[b * w + a] == Kind::Walk {
                    shape[b * w + a] = climb(slope.up, step);
                }
            }
        }
    }

    // Flood each stretch of ground and collect every disagreement.
    let ground = |i: usize| matches!(kinds[i], Kind::Walk | Kind::Stairs | Kind::Ledge);
    let mut base: Vec<Option<f32>> = vec![None; w * h];
    let mut faults = Vec::new();
    let mut stretches: Vec<Vec<usize>> = Vec::new();
    let mut owner = vec![usize::MAX; w * h];
    for seed in 0..w * h {
        if base[seed].is_some() || !ground(seed) {
            continue;
        }
        base[seed] = Some(0.);
        let mut part = vec![seed];
        let mut next = 0;
        while let Some(&i) = part.get(next) {
            next += 1;
            let here = shape[i].map(|v| v + base[i].unwrap());
            for (dx, dz, side, back) in SIDES {
                let Some(j) = at((i % w) as i32 + dx, (i / w) as i32 + dz).filter(|&j| ground(j))
                else {
                    continue;
                };
                let (a, b) = (edge(&here, side), edge(&shape[j], back));
                let want = a[0] - b[0];
                let fits = (a[1] - b[1] - want).abs() < 0.01;
                match base[j] {
                    None if fits => {
                        base[j] = Some(want);
                        part.push(j);
                    }
                    Some(v) if fits && (v - want).abs() < 0.01 => {}
                    None => {
                        faults.push([i % w, i / w, j % w, j / w]);
                    }
                    Some(_) => faults.push([i % w, i / w, j % w, j / w]),
                }
            }
        }
        // Warp heights are unsigned. Anchor each connected route at its lowest point.
        let origin = part
            .iter()
            .map(|&i| base[i].unwrap())
            .fold(f32::MAX, f32::min);
        for &i in &part {
            *base[i].as_mut().unwrap() -= origin;
            owner[i] = stretches.len();
        }
        stretches.push(part);
    }
    if !faults.is_empty() {
        let list: Vec<_> = faults
            .iter()
            .filter(|f| (f[0], f[1]) < (f[2], f[3]))
            .take(40)
            .map(|[a, b, c, d]| format!("({a}, {b})-({c}, {d})"))
            .collect();
        return Err(format!(
            "Zone {}: the ground is not level between {}. Add a slope to relief",
            zone,
            list.join(", ")
        )
        .into());
    }

    // Name the bodies of water and the banks each of them touches.
    let mut lake = vec![usize::MAX; w * h];
    let mut lakes: Vec<(Vec<usize>, BTreeMap<usize, f32>)> = Vec::new();
    for seed in 0..w * h {
        if kinds[seed] != Kind::Water || lake[seed] != usize::MAX {
            continue;
        }
        let mut part = vec![seed];
        let mut shores = BTreeMap::new();
        lake[seed] = lakes.len();
        let mut next = 0;
        while let Some(&i) = part.get(next) {
            next += 1;
            for (dx, dz, _, _) in SIDES {
                let Some(j) = at((i % w) as i32 + dx, (i / w) as i32 + dz) else {
                    continue;
                };
                if kinds[j] == Kind::Water && lake[j] == usize::MAX {
                    lake[j] = lakes.len();
                    part.push(j);
                } else if ground(j) {
                    let low = shores.entry(owner[j]).or_insert(f32::MAX);
                    *low = f32::min(*low, base[j].unwrap());
                }
            }
        }
        lakes.push((part, shores));
    }

    // Raise the stretches a plan names, then the islets of each lake, so that
    // one body of water never meets the same bank at two heights.
    let mut lift: Vec<Option<f32>> = vec![None; stretches.len()];
    for (plan, _, [ox, oz]) in parts {
        for level in plan.relief.iter().flat_map(|r| &r.levels) {
            let i = at((ox + level.at[0]) as i32, (oz + level.at[1]) as i32)
                .filter(|&i| ground(i) && shape[i] == [0.; 4]);
            let Some(i) = i else {
                return Err(format!("Zone {}: no level ground at {:?}", plan.zone, level.at).into());
            };
            let up = level.height - base[i].unwrap();
            if up < 0. || (up * 2.).fract() != 0. || lift[owner[i]].is_some_and(|v| v != up) {
                return Err(format!("Zone {}: invalid level at {:?}", plan.zone, level.at).into());
            }
            lift[owner[i]] = Some(up);
        }
    }
    let mut order: Vec<usize> = (0..stretches.len()).collect();
    order.sort_by_key(|&k| std::cmp::Reverse((lift[k].is_some(), stretches[k].len())));
    for first in order {
        lift[first].get_or_insert(0.);
        let mut next = vec![first];
        while let Some(k) = next.pop() {
            for (_, shores) in lakes.iter().filter(|(_, s)| s.contains_key(&k)) {
                let water = shores
                    .iter()
                    .filter_map(|(k, low)| lift[*k].map(|up| low + up))
                    .fold(f32::MAX, f32::min);
                for (&other, low) in shores {
                    if lift[other].is_none() {
                        lift[other] = Some((water - low).max(0.));
                        next.push(other);
                    }
                }
            }
        }
    }
    for (part, up) in stretches.iter().zip(&lift) {
        for &i in part {
            *base[i].as_mut().unwrap() += up.unwrap();
        }
    }

    // Water lies level with its lowest bank.
    let mut cells: Vec<Option<Corners>> = (0..w * h)
        .map(|i| base[i].map(|b| shape[i].map(|v| v + b)))
        .collect();
    for (part, shores) in &lakes {
        let level = shores
            .iter()
            .map(|(&k, low)| low + lift[k].unwrap())
            .fold(f32::MAX, f32::min);
        for &i in part {
            cells[i] = Some([if level < f32::MAX { level } else { 0. }; 4]);
        }
    }

    // Trees and buildings stand on the nearest level ground.
    let mut queue: Vec<usize> = (0..w * h)
        .filter(|&i| ground(i) && shape[i] == [0.; 4])
        .collect();
    let mut next = 0;
    while let Some(&i) = queue.get(next) {
        next += 1;
        for (dx, dz, _, _) in SIDES {
            let Some(j) = at((i % w) as i32 + dx, (i / w) as i32 + dz) else {
                continue;
            };
            if kinds[j] == Kind::Block && cells[j].is_none() {
                cells[j] = cells[i];
                queue.push(j);
            }
        }
    }
    // A fence between two terraces stays in line where a tree hides one of them.
    for z in 0..h {
        let mut x = 0;
        while x < w {
            let run = (x..w).take_while(|&a| rows[z][a].terrain() == Fence).count();
            let row = z * w + x..z * w + x + run;
            x += run.max(1);
            let held = |i: usize| i >= w && ground(i - w) && shape[i - w] == [0.; 4];
            let north: Vec<_> = row.clone().filter(|&i| held(i)).map(|i| cells[i - w]).collect();
            if north.first().is_some_and(|f| north.iter().all(|c| c == f)) {
                for i in row {
                    let tops = [i.checked_sub(w), i.checked_add(w).filter(|&i| i < w * h)];
                    let joins = tops.into_iter().flatten().any(|j| rows[j / w][j % w].terrain() == Fence);
                    if kinds[i] == Kind::Block && !joins {
                        cells[i] = north[0];
                    }
                }
            }
        }
    }
    // A fence along a slope climbs with it, then keeps to the same side.
    let mut climbing: Vec<usize> = Vec::new();
    for i in 0..w * h {
        let (x, z) = ((i % w) as i32, (i / w) as i32);
        if kinds[i] != Kind::Block || rows[i / w][i % w].terrain() != Fence {
            continue;
        }
        let beside = SIDES.iter().find_map(|&(dx, dz, _, _)| {
            let j = at(x + dx, z + dz)?;
            let c = shape[j];
            let along = if dx == 0 { c[0] == c[3] } else { c[0] == c[1] };
            (kinds[j] == Kind::Walk && c != [0.; 4] && along).then_some(cells[j])
        });
        if let Some(c) = beside {
            cells[i] = c;
            climbing.push(i);
        }
    }
    let mut settled: std::collections::BTreeSet<usize> = climbing.iter().copied().collect();
    while let Some(i) = climbing.pop() {
        let (x, z) = ((i % w) as i32, (i / w) as i32);
        for (dx, dz, side, _) in SIDES {
            let Some(j) = at(x + dx, z + dz) else { continue };
            let [a, b] = edge(&cells[i].unwrap(), side);
            let touches = SIDES.iter().any(|&(u, v, _, _)| {
                at(x + dx + u, z + dz + v)
                    .is_some_and(|k| ground(k) && cells[k] == Some([a; 4]))
            });
            if a == b && touches && kinds[j] == Kind::Block && rows[j / w][j % w].terrain() == Fence && settled.insert(j) {
                cells[j] = Some([a; 4]);
                climbing.push(j);
            }
        }
    }
    let mut footprints: Vec<[usize; 4]> = parts
        .iter()
        .flat_map(|(p, _, [ox, oz])| {
            p.props.iter().map(move |p| [ox + p.bounds[0], oz + p.bounds[1], p.bounds[2], p.bounds[3]])
        })
        .collect();
    for (z, row) in rows.iter().enumerate() {
        for (x, cell) in row.iter().enumerate() {
            match cell.terrain() {
                Tree => footprints.push([x, z, 2, 2]),
                ForestTree => footprints.push([x, z, 3, 2]),
                _ => {}
            }
        }
    }
    for [x, z, fw, fh] in footprints {
        // A boulder or a sign beside a slope sits on it.
        if fw == 1 && fh == 1 {
            let sloped = [(-1, 0), (1, 0), (0, -1), (0, 1)].into_iter().find_map(|(dx, dz)| {
                let j = at(x as i32 + dx, z as i32 + dz)?;
                let along = if dx == 0 { shape[j][0] == shape[j][3] } else { shape[j][0] == shape[j][1] };
                (kinds[j] == Kind::Walk && shape[j] != [0.; 4] && along).then_some(cells[j])
            });
            if let (Some(c), Kind::Block) = (sloped, kinds[z * w + x]) {
                cells[z * w + x] = c;
                continue;
            }
        }
        // The front of a building faces south. Its door sets the level.
        let front = (x..x + fw)
            .filter_map(|a| at(a as i32, (z + fh) as i32))
            .find(|&i| kinds[i] == Kind::Walk && shape[i] == [0.; 4])
            .and_then(|i| cells[i])
            .or_else(|| cells[(z + fh - 1) * w + x]);
        for b in z..(z + fh).min(h) {
            for a in x..(x + fw).min(w) {
                let i = b * w + a;
                if kinds[i] != Kind::Walk && front.is_some() {
                    cells[i] = front;
                }
            }
        }
    }

    // Rock joins whatever touches it, then relaxes across the massif.
    let cw = w + 1;
    let mut corners = vec![f32::MAX; cw * (h + 1)];
    for i in 0..w * h {
        if let Some(c) = cells[i] {
            let (x, z) = (i % w, i / w);
            for (k, y) in [
                (z + 1) * cw + x,
                (z + 1) * cw + x + 1,
                z * cw + x + 1,
                z * cw + x,
            ]
            .into_iter()
            .zip(c)
            {
                corners[k] = corners[k].min(y);
            }
        }
    }
    let fixed: Vec<bool> = corners.iter().map(|&y| y < f32::MAX).collect();
    let mut queue: Vec<usize> = (0..corners.len()).filter(|&k| fixed[k]).collect();
    let around = |k: usize| {
        let (x, z) = (k % cw, k / cw);
        [
            (x > 0).then(|| k - 1),
            (x < w).then(|| k + 1),
            (z > 0).then(|| k - cw),
            (z < h).then(|| k + cw),
        ]
        .into_iter()
        .flatten()
    };
    let mut next = 0;
    while let Some(&k) = queue.get(next) {
        next += 1;
        for j in around(k) {
            if corners[j] == f32::MAX {
                corners[j] = corners[k];
                queue.push(j);
            }
        }
    }
    for _ in 0..60 {
        for k in 0..corners.len() {
            if !fixed[k] {
                let (sum, n) = around(k).fold((0., 0.), |(s, n), j| (s + corners[j], n + 1.));
                corners[k] = sum / n;
            }
        }
    }
    let cells: Vec<Corners> = cells
        .into_iter()
        .enumerate()
        .map(|(i, c)| {
            let (x, z) = (i % w, i / w);
            c.unwrap_or_else(|| {
                [
                    (z + 1) * cw + x,
                    (z + 1) * cw + x + 1,
                    z * cw + x + 1,
                    z * cw + x,
                ]
                .map(|k| corners[k])
            })
        })
        .collect();
    if let Some(i) =
        (0..w * h).find(|&i| ground(i) && !cells[i].iter().all(|y| (0. ..=HIGHEST).contains(y)))
    {
        return Err(format!(
            "Zone {}: ({}, {}) is out of range at {:?}",
            zone,
            i % w,
            i / w,
            cells[i]
        )
        .into());
    }
    let cave = rows
        .iter()
        .flatten()
        .any(|c| matches!(c.terrain(), CaveWall | CaveRim | CaveFloor));
    Ok(Some(Arc::new(Field {
        width: w,
        cells,
        kinds,
        corners,
        cave,
    })))
}

/// Write the solved ground of every zone for `maps/relief.py`. Corners are
/// stored in half tiles, SW, SE, NE and NW, row by row.
pub fn export(plans: &BTreeMap<usize, Plan>, file: &Path) -> Result<()> {
    let zones: BTreeMap<_, _> = plans
        .iter()
        .filter_map(|(zone, plan)| {
            let ground = plan.ground.as_ref()?;
            let kinds: String = ground
                .tiles()
                .map(|i| match ground.field.kinds[i] {
                    Kind::Walk => '.',
                    Kind::Stairs => 'S',
                    Kind::Water => '~',
                    Kind::Ledge => 'v',
                    Kind::Block => 'o',
                    Kind::Rock => '#',
                })
                .collect();
            let cells: Vec<_> = ground
                .tiles()
                .map(|i| ground.field.cells[i].map(|y| (y * 2.).round() as i32))
                .collect();
            Some((
                zone,
                serde_json::json!({
                    "name": plan.name, "width": ground.size[0], "kinds": kinds, "cells": cells,
                    "warps": plan.warps.iter().map(|w| w.at).collect::<Vec<_>>(),
                }),
            ))
        })
        .collect();
    save(file, &serde_json::to_vec(&zones)?)
}

impl Relief {
    /// Matrix index of each tile, row by row.
    fn tiles(&self) -> impl Iterator<Item = usize> + '_ {
        let ([ox, oz], [w, h], stride) = (self.origin, self.size, self.field.width);
        (oz..oz + h).flat_map(move |z| (ox..ox + w).map(move |x| z * stride + x))
    }

    /// Height at the centre of a tile.
    pub fn level(&self, x: usize, z: usize) -> f32 {
        self.field.level(self.origin[0] + x, self.origin[1] + z)
    }

    /// Normal and distance indices of the walking plane, for the game's grid.
    pub fn plane(&self, x: usize, z: usize) -> (u32, u32) {
        self.field.plane(self.origin[0] + x, self.origin[1] + z)
    }

    /// Lift a finished block. `origin` is its first tile on the shared map.
    pub fn apply(&self, mesh: &mut BTreeMap<String, Vec<mesh::Face>>, origin: [usize; 2]) {
        self.field.apply(mesh, origin);
    }

    pub fn range(&self) -> [f32; 2] {
        self.tiles()
            .flat_map(|i| self.field.cells[i])
            .fold([0., 0.], |[a, b], y| [f32::min(a, y), f32::max(b, y)])
    }

    /// Ground next to water standing above it.
    pub fn high_banks(&self) -> Vec<([usize; 2], f32)> {
        let ([ox, oz], [w, h]) = (self.origin, self.size);
        self.field
            .high_banks()
            .into_iter()
            .filter(|([x, z], _)| (ox..ox + w).contains(x) && (oz..oz + h).contains(z))
            .map(|([x, z], gap)| ([x - ox, z - oz], gap))
            .collect()
    }
}

impl Field {
    /// The zone's share of the map, unless it lies flat at the base level.
    pub fn zone(self: &Arc<Self>, plan: &Plan, origin: [usize; 2]) -> Option<Relief> {
        let zone = Relief {
            field: self.clone(),
            origin,
            size: [plan.width(), plan.rows.len()],
        };
        let raised = plan.relief.is_some()
            || zone.tiles().any(|i| {
                self.kinds[i] == Kind::Stairs || self.cells[i].iter().any(|y| y.abs() > 0.02)
            });
        raised.then_some(zone)
    }

    /// Height at the centre of a tile.
    fn level(&self, x: usize, z: usize) -> f32 {
        self.cells[z * self.width + x].iter().sum::<f32>() / 4.
    }

    fn flat(&self, i: usize) -> bool {
        self.kinds[i] != Kind::Rock && self.cells[i].iter().all(|&y| y == self.cells[i][0])
    }

    /// Normal and distance indices of the walking plane, for the game's grid.
    fn plane(&self, x: usize, z: usize) -> (u32, u32) {
        let i = z * self.width + x;
        let c = self.cells[i];
        let (px, pz) = ((x % 32) as f32 - 16., (z % 32) as f32 - 16.);
        let pick = |(table, first): (&[usize], i32), y: f32| {
            let k = ((y * 2.).round() as i32 - first).clamp(0, table.len() as i32 - 1);
            table[k as usize] as u32
        };
        // y = c - g·z for north, and the same along the three other axes.
        let slope = |g: f32, normals: [u32; 2], c: f32| {
            if g == 1. {
                (normals[0], pick((&FULL.0, FULL.1), c))
            } else {
                (normals[1], pick((&HALF.0, HALF.1), c))
            }
        };
        if !matches!(self.kinds[i], Kind::Walk | Kind::Stairs) || self.flat(i) {
            let y = self.level(x, z);
            return (0, pick((&FLAT.0, FLAT.1), y));
        }
        let (ew, ns) = (c[1] - c[0], c[3] - c[0]);
        if ns > 0. {
            slope(ns, [2, 10], c[0] + ns * (pz + 1.))
        } else if ns < 0. {
            slope(-ns, [4, 7], c[3] + ns * pz)
        } else if ew > 0. {
            slope(ew, [1, 8], c[0] - ew * px)
        } else {
            slope(-ew, [6, 9], c[0] - ew * px)
        }
    }

    fn cell(&self, x: f32, z: f32) -> Option<usize> {
        let (a, b) = (x.floor() as i32, z.floor() as i32);
        (a >= 0 && b >= 0 && a < self.width as i32)
            .then(|| b as usize * self.width + a as usize)
            .filter(|&i| i < self.cells.len())
    }

    fn height(&self, owner: Option<usize>, x: f32, z: f32) -> f32 {
        let deep = self.cells.len() / self.width;
        let (x, z) = (x.clamp(0., self.width as f32), z.clamp(0., deep as f32));
        let blend = |[sw, se, ne, nw]: Corners, u: f32, v: f32| {
            (sw * (1. - u) + se * u) * v + (nw * (1. - u) + ne * u) * (1. - v)
        };
        match owner {
            Some(i) if self.kinds[i] != Kind::Rock => {
                let (u, v) = (x - (i % self.width) as f32, z - (i / self.width) as f32);
                blend(self.cells[i], u.clamp(0., 1.), v.clamp(0., 1.))
            }
            // Rock overhangs its tile. Read the shared surface where it is.
            _ => {
                let a = (x.floor() as usize).min(self.width - 1);
                let b = (z.floor() as usize).min(deep - 1);
                let cw = self.width + 1;
                let c = [
                    (b + 1) * cw + a,
                    (b + 1) * cw + a + 1,
                    b * cw + a + 1,
                    b * cw + a,
                ]
                .map(|k| self.corners[k]);
                blend(c, x - a as f32, z - b as f32)
            }
        }
    }

    /// Cut a strip crossing several tiles wherever the ground changes level.
    fn cuts(&self, p: &[[f32; 3]; 4]) -> Vec<f32> {
        let (a, b) = (p[0][0].min(p[1][0]), p[0][0].max(p[1][0]));
        let level = p.iter().all(|q| q[1] == p[0][1]) && p[0][0] == p[3][0] && p[1][0] == p[2][0];
        if !level || b - a <= 1.01 || p[0][0] > p[1][0] {
            return vec![0., 1.];
        }
        let z = (p[0][2] + p[3][2]) / 2.;
        let mut out = vec![0.];
        let mut x = a.floor() + 1.;
        while x < b - 0.001 {
            let (l, r) = (self.cell(x - 0.5, z), self.cell(x + 0.5, z));
            let same = match (l, r) {
                (Some(l), Some(r)) => {
                    self.flat(l)
                        && self.flat(r)
                        && self.cells[l][0] == self.cells[r][0]
                        && self.kinds[l] != Kind::Stairs
                        && self.kinds[r] != Kind::Stairs
                }
                _ => false,
            };
            if !same {
                out.push((x - a) / (b - a));
            }
            x += 1.;
        }
        out.push(1.);
        out
    }

    /// Lift a finished block. `origin` is its first tile.
    fn apply(&self, mesh: &mut BTreeMap<String, Vec<mesh::Face>>, origin: [usize; 2]) {
        let [ox, oz] = origin.map(|v| v as f32);
        for faces in mesh.values_mut() {
            let mut lifted = Vec::with_capacity(faces.len());
            for (mut p, uv) in faces.drain(..) {
                for q in &mut p {
                    q[0] += ox;
                    q[2] += oz;
                }
                let cuts = self.cuts(&p);
                for pair in cuts.windows(2) {
                    let (s, t) = (pair[0], pair[1]);
                    let mix = |a: f32, b: f32, k: f32| a + (b - a) * k;
                    let point =
                        |i: usize, j: usize, k: f32| [0, 1, 2].map(|n| mix(p[i][n], p[j][n], k));
                    let texel =
                        |i: usize, j: usize, k: f32| [0, 1].map(|n| mix(uv[i][n], uv[j][n], k));
                    let mut q = [
                        point(0, 1, s),
                        point(0, 1, t),
                        point(3, 2, t),
                        point(3, 2, s),
                    ];
                    let uv = [
                        texel(0, 1, s),
                        texel(0, 1, t),
                        texel(3, 2, t),
                        texel(3, 2, s),
                    ];
                    let mean = |n: usize| q.iter().map(|v| v[n]).sum::<f32>() / 4.;
                    let owner = self.cell(mean(0), mean(2));
                    if owner.is_some_and(|i| self.kinds[i] == Kind::Stairs) {
                        continue;
                    }
                    for v in &mut q {
                        v[1] += self.height(owner, v[0], v[2]);
                        v[0] -= ox;
                        v[2] -= oz;
                    }
                    lifted.push((q, uv));
                }
            }
            *faces = lifted;
        }
        for z in origin[1]..origin[1] + 32 {
            for x in origin[0]..origin[0] + 32 {
                self.steps(mesh, x, z, [ox, oz]);
                self.skirts(mesh, x, z, [ox, oz]);
            }
        }
        mesh.retain(|_, faces| !faces.is_empty());
    }

    // Each step shows one period of the step texture: light tread, dark riser.
    fn steps(
        &self,
        mesh: &mut BTreeMap<String, Vec<mesh::Face>>,
        x: usize,
        z: usize,
        [ox, oz]: [f32; 2],
    ) {
        let i = z * self.width + x;
        if self.kinds[i] != Kind::Stairs {
            return;
        }
        let stairs = |x: usize| x < self.width && self.kinds[z * self.width + x] == Kind::Stairs;
        // Columns 0 and 1 hold the edge of a flight. Mirror them on the right.
        let [u, v] = if x == 0 || !stairs(x - 1) {
            [0., 16.]
        } else if !stairs(x + 1) {
            [16., 0.]
        } else {
            [16., 32.]
        };
        let (base, rise) = (self.cells[i][0], self.cells[i][3] - self.cells[i][0]);
        let (l, r) = (x as f32 - ox, x as f32 + 1. - ox);
        let south = z as f32 + 1. - oz;
        let faces = mesh.entry(mesh::STEP.into()).or_default();
        for step in 0..4 {
            let k = step as f32 / 4.;
            let (low, high) = (base + k * rise, base + (k + 0.25) * rise);
            let (front, back) = (south - k, south - k - 0.25);
            let foot = 5. + rise * 4.;
            faces.push((
                [
                    [l, low, front],
                    [r, low, front],
                    [r, high, front],
                    [l, high, front],
                ],
                [[u, foot], [v, foot], [v, 5.], [u, 5.]],
            ));
            faces.push((
                [
                    [l, high, front],
                    [r, high, front],
                    [r, high, back],
                    [l, high, back],
                ],
                [[u, 5.], [v, 5.], [v, 1.], [u, 1.]],
            ));
        }
    }

    // Close the drop between two neighbours that do not share an edge height.
    fn skirts(
        &self,
        mesh: &mut BTreeMap<String, Vec<mesh::Face>>,
        x: usize,
        z: usize,
        [ox, oz]: [f32; 2],
    ) {
        let i = z * self.width + x;
        let deep = self.cells.len() / self.width;
        for (dx, dz, side, back) in SIDES {
            let (a, b) = (x as i32 + dx, z as i32 + dz);
            if a < 0 || b < 0 || a >= self.width as i32 || b >= deep as i32 {
                continue;
            }
            let j = b as usize * self.width + a as usize;
            let (high, low) = (edge(&self.cells[i], side), edge(&self.cells[j], back));
            if high[0] - low[0] < 0.02 && high[1] - low[1] < 0.02 {
                continue;
            }
            let ends = match side {
                Side::North => [[x + 1, z], [x, z]],
                Side::South => [[x, z + 1], [x + 1, z + 1]],
                Side::East => [[x + 1, z + 1], [x + 1, z]],
                Side::West => [[x, z], [x, z + 1]],
            };
            let flip = matches!(side, Side::North | Side::West);
            let pick = |e: [f32; 2]| if flip { [e[1], e[0]] } else { e };
            let (top, foot) = (pick(high), pick(low));
            let point = |k: usize, y: f32| [ends[k][0] as f32 - ox, y, ends[k][1] as f32 - oz];
            let u = ((x + z) % 2) as f32 * 16.;
            let (material, density) = if self.cave {
                (mesh::ROCK_FACE, 16.)
            } else {
                (mesh::CLIFF_FACE, 24.)
            };
            let v = |k: usize| (top[k] - foot[k]).max(0.) * density;
            mesh.entry(material.into()).or_default().push((
                [
                    point(0, foot[0].min(top[0])),
                    point(1, foot[1].min(top[1])),
                    point(1, top[1]),
                    point(0, top[0]),
                ],
                [[u, v(0)], [u + 16., v(1)], [u + 16., 0.], [u, 0.]],
            ));
        }
    }

    /// Ground next to water standing above it.
    fn high_banks(&self) -> Vec<([usize; 2], f32)> {
        let mut out = Vec::new();
        for (i, cell) in self.cells.iter().enumerate() {
            let (x, z) = ((i % self.width) as i32, (i / self.width) as i32);
            if !matches!(self.kinds[i], Kind::Walk | Kind::Stairs) {
                continue;
            }
            for (dx, dz, side, back) in SIDES {
                let (a, b) = (x + dx, z + dz);
                if a < 0 || b < 0 || a >= self.width as i32 {
                    continue;
                }
                let j = b as usize * self.width + a as usize;
                if j < self.cells.len() && self.kinds[j] == Kind::Water {
                    let gap = edge(cell, side)[0].max(edge(cell, side)[1])
                        - edge(&self.cells[j], back)[0];
                    if gap > 0. {
                        out.push(([x as usize, z as usize], gap));
                    }
                }
            }
        }
        out
    }
}

#[test]
fn pier_stairs_join_the_town_and_move_the_walking_plane() {
    let file = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans/sevii-island-1.json");
    let plan = read_plans(&file).unwrap().remove(&810).unwrap();
    let ground = solve(&plan, &plan.validate().unwrap()).unwrap().unwrap();
    for x in 19..=21 {
        assert_eq!(ground.level(x, 145), 0.);
        assert_eq!(ground.level(x, 144), 0.5);
        assert_eq!(ground.level(x, 143), 1.);
        assert_eq!(ground.plane(x, 145), (0, 0));
        assert_eq!(ground.plane(x, 144).0, 2);
        assert_eq!(ground.plane(x, 143), (0, 14));
    }
}

#[test]
fn stairs_cannot_end_in_a_flat_loop() {
    let mut plan = Plan::blank();
    plan.rows[5][6] = Cell::Auto(Stairs);
    assert!(solve(&plan, &vec![false; 32 * 32]).is_err());
}

#[test]
fn kindle_road_grass_and_stairs_reach_the_same_landing() {
    let file = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans/sevii-island-1.json");
    let plan = read_plans(&file).unwrap().remove(&810).unwrap();
    let ground = solve(&plan, &plan.validate().unwrap()).unwrap().unwrap();
    for x in 39..=41 {
        assert_eq!(ground.level(x, 95), 0.);
        assert_eq!(ground.level(x, 94), 0.25);
        assert_eq!(ground.level(x, 93), 0.75);
        assert_eq!(ground.plane(x, 94).0, 10);
        assert_eq!(ground.plane(x, 93).0, 10);
    }
    for x in 44..=45 {
        assert_eq!(ground.level(x, 95), 0.);
        assert_eq!(ground.level(x, 94), 0.5);
        assert_eq!(ground.level(x, 93), 1.);
    }
    for x in (39..=41).chain(43..=48) {
        assert_eq!(ground.level(x, 92), 1.);
    }
    // Follow the ridge around the rocks until the path descends to the spa.
    for (x, start, end) in [(44, 85, 92), (41, 77, 85), (43, 76, 77), (45, 72, 76)] {
        for z in start..=end {
            assert_eq!(ground.level(x, z), 1., "at ({x}, {z})");
        }
    }
    assert_eq!(ground.level(45, 71), 0.75);
    assert_eq!(ground.level(45, 70), 0.25);
    assert_eq!(ground.level(45, 69), 0.);
    // The eastern beach has a separate descent, falling as X increases.
    assert_eq!(ground.level(48, 87), 1.);
    assert_eq!(ground.plane(49, 87).0, 6);
    assert_eq!(ground.level(50, 87), 0.);
}
