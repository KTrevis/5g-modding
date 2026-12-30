//! Decorative terrain in vacant matrix space. It belongs to the nearest
//! existing block and never allocates a grid, warp, or collision record.
use super::*;
use std::collections::BTreeSet;

#[derive(Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum Surface {
    Grass,
    Forest,
    Water,
    Cliff,
    UpperCliff,
}

impl Surface {
    pub fn is_rock(self) -> bool {
        matches!(self, Self::Cliff | Self::UpperCliff)
    }
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Patch {
    pub bounds: [i32; 4],
    pub terrain: Surface,
}

pub fn validate(plan: &Plan) -> Result<()> {
    for patch in &plan.scenery {
        let [x, z, w, h] = patch.bounds;
        let width = plan.width() as i32;
        let height = plan.rows.len() as i32;
        // VTX_16 spans [-16,48) in local block coordinates.
        if plan.room.is_some()
            || plan.pokemon_center
            || w <= 0
            || h <= 0
            || x < -14
            || z < -14
            || x > width + 14 - w
            || z > height + 14 - h
            || (x < width && z < height && x + w > 0 && z + h > 0)
            || (patch.terrain == Surface::Forest && patch.bounds.iter().any(|n| n % 2 != 0))
        {
            return Err(format!("Invalid scenery in zone {} at ({x}, {z})", plan.zone).into());
        }
    }
    Ok(())
}

pub fn fill_voids(
    plans: &BTreeMap<usize, Plan>,
    origins: &[(usize, usize, usize)],
    blocks: &[u32],
    rows: &mut [Row],
) -> Result<()> {
    let columns = rows[0].len() / 32;
    let mut used = BTreeSet::new();
    for &(id, left, top) in origins {
        for patch in &plans[&id].scenery {
            let [x, z, w, h] = patch.bounds;
            for dz in z..z + h {
                for dx in x..x + w {
                    let u = left as i32 + dx;
                    let v = top as i32 + dz;
                    let cell = rows.get_mut(v as usize).and_then(|r| r.get_mut(u as usize));
                    if !used.insert((u, v))
                        || (cell.is_some()
                            && blocks[v as usize / 32 * columns + u as usize / 32] != u32::MAX)
                    {
                        return Err(
                            format!("Overlapping scenery in zone {id} at ({dx}, {dz})").into()
                        );
                    }
                    // Neighbour queries must see open sea, not a bank around
                    // the empty matrix slot. Outside the matrix this is implicit.
                    if let Some(tile) = cell {
                        if patch.terrain == Surface::Water {
                            *tile = Cell::Auto(Water);
                        }
                    }
                }
            }
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn scenery_rejects_bad_extents_and_split_trees() {
        let mut plan = Plan::blank();
        for bounds in [
            [-2, 0, 4, 8],
            [-15, 0, 6, 6],
            [32, 0, 0, 2],
            [32, 0, 3, 8],
            [32, 0, i32::MAX, 2],
        ] {
            plan.scenery = vec![Patch {
                bounds,
                terrain: Surface::Forest,
            }];
            assert!(validate(&plan).is_err());
        }
    }

    #[test]
    fn sea_continues_only_in_unoccupied_space() -> Result<()> {
        let mut plan = Plan::blank();
        plan.scenery.push(Patch {
            bounds: [32, 0, 12, 32],
            terrain: Surface::Water,
        });
        validate(&plan)?;
        let mut rows = vec![vec![Cell::Auto(Blocked); 64]; 32];
        let plans = BTreeMap::from([(ZONE, plan)]);
        let origins = [(ZONE, 0, 0)];
        assert!(fill_voids(&plans, &origins, &[1, 2], &mut rows).is_err());
        fill_voids(&plans, &origins, &[1, u32::MAX], &mut rows)?;
        assert!(rows.iter().all(|row| row[31].terrain() == Blocked
            && row[32].terrain() == Water
            && row[44].terrain() == Blocked));
        Ok(())
    }
}
