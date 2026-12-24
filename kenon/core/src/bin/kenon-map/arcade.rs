//! Indexed trim for the Celadon casino counters.
pub const COLORS: [u32; 16] = [
    0x392935, 0x664343, 0x985140, 0xb52f51, 0xf96945, 0xffad81, 0xab7844, 0xe0963c, 0xffd264,
    0xffedb5, 0xfffaf0, 0x305779, 0x64ced5, 0xadf4ff, 0x787394, 0xcac5de,
];

pub fn pixels() -> [u8; 4096] {
    let mut tile = [0; 4096];
    let mut put = |x: usize, y: usize, c: u8| tile[y * 64 + x] = c;
    for y in 0usize..16 {
        for x in 0usize..16 {
            let edge = x.min(15 - x).min(y.min(15 - y));
            // Register display and coin tray.
            put(
                x + 16,
                y + 32,
                if edge < 3 {
                    15
                } else if x < 8 {
                    11
                } else {
                    12
                },
            );
            put(
                x + 32,
                y + 32,
                match edge {
                    0 | 3 => 10,
                    1..=2 => 12,
                    _ if x % 4 == 0 || y % 4 == 0 => 10,
                    _ => 13,
                },
            );
            put(
                x,
                y + 16,
                match y {
                    0 | 10 => 14,
                    1..=3 => 15,
                    4..=8 => 10,
                    9 => 4,
                    11..=13 => 15,
                    _ => 11,
                },
            );
            put(
                x + 16,
                y + 16,
                match y {
                    0 | 15 => 14,
                    1 | 14 => 10,
                    _ => 15,
                },
            );
        }
    }
    tile
}
