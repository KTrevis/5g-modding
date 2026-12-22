//! Two indexed DS texture sheets. Coordinates are shared with mesh/arcade.rs.
use super::btx;

pub const COLORS: [u32; 16] = [
    0x221b36, 0x432744, 0x772745, 0xb52f51, 0xe94c5b, 0xff9183, 0x995435, 0xe0963c, 0xffd264,
    0xfff0ae, 0xfffaf0, 0x064459, 0x0b887e, 0x43cbb0, 0x4c537e, 0x908ed0,
];

pub fn pixels(id: &str) -> [u8; 4096] {
    let mut tile = [0; 4096];
    let mut put = |x: usize, y: usize, c: u8| tile[y * 64 + x] = c;
    if id == btx::CASINO {
        for y in 0usize..32 {
            for x in 0usize..16 {
                let d = x.abs_diff(7usize) + y.abs_diff(15usize);
                // Gold moulding, globe lights, velvet panels and wainscot.
                let c = match y {
                    0 | 6 | 24 | 30 => 6,
                    1 | 5 | 23 | 29 => 8,
                    2..=4 if x % 4 == 1 => 10,
                    2..=4 | 25..=28 => 1,
                    7..=22 if d < 3 => 9,
                    7..=22 if d == 3 || x == 0 => 7,
                    7..=22 if d == 5 => 4,
                    7..=22 if x > 1 && x < 14 => 3,
                    _ => 2,
                };
                put(x, y, c);
            }
        }
        for y in 0usize..16 {
            for x in 0usize..16 {
                let d = x.abs_diff(7usize) + y.abs_diff(7usize);
                put(
                    16 + x,
                    y,
                    match d {
                        0 | 7 => 8,
                        _ => 9,
                    },
                );
                put(
                    32 + x,
                    y,
                    match d {
                        0 => 8,
                        1 => 5,
                        6 | 8 => 2,
                        7 => 4,
                        _ => 3,
                    },
                );
                put(
                    48 + x,
                    y,
                    match x {
                        0 | 5 => 6,
                        1 | 4 => 8,
                        2..=3 if y % 4 < 2 => 10,
                        2..=3 => 7,
                        _ => 3,
                    },
                );
            }
        }
        return tile;
    }

    // The slot cabinet has a backlit crown, three reels and a coin tray.
    for (y, row) in [
        "000677888888888887760000",
        "006899999999999999986000",
        "068101010101010101018600",
        "081a181a181a181a181a1800",
        "076222222222222222226700",
        "08633aaaa3aaaa3aaaa36800",
        "0763444a3444a3444a336700",
        "086333a3333a3333a3336800",
        "07633a3333a3333a33336700",
        "088888888888888888888800",
        "06eeeeeeeeeeeeeeeeeee600",
        "080000000000000000000800",
        "081999991999991999991800",
        "081aaaaa1aaaaa1aaaaa1800",
        "081a333a1a333a1a333a1800",
        "081aaa3a1aaa3a1aaa3a1800",
        "081aa3aa1aa3aa1aa3aa1800",
        "081aa3aa1aa3aa1aa3aa1800",
        "081aaaaa1aaaaa1aaaaa1800",
        "081999991999991999991800",
        "080000000000000000000800",
        "068888888888888888886600",
        "0eeeeeeeeeeeeeeeeeeee000",
        "0e000000000000000000e000",
        "011cdddccc11cddddcc11000",
        "011000000000000000011000",
        "011111111111111111111000",
        "011166666666666661111000",
        "011100000000000001111000",
        "011177788888887771111000",
        "011111111111111111111000",
        "000000000000000000000000",
    ]
    .iter()
    .enumerate()
    {
        for (x, c) in row.chars().enumerate() {
            put(x, y, c.to_digit(16).unwrap() as u8);
        }
    }
    for y in 0usize..32 {
        for x in 0usize..16 {
            put(
                24 + x,
                y,
                match x {
                    0 | 15 => 0,
                    1 | 13 => 7,
                    2 | 14 => 8,
                    _ if y % 12 < 2 => 14,
                    _ => 1,
                },
            );
        }
    }
    // A gilt jackpot print with three scarlet sevens on ivory reels.
    for y in 0usize..24 {
        for x in 0usize..24 {
            let edge = x.min(23 - x).min(y.min(23 - y));
            let ink = match edge {
                0 => 1,
                1 => 8,
                _ if (6..18).contains(&y) => {
                    let col = (x - 2) % 7;
                    let row = y - 6;
                    let seven = [0, 0, 31, 31, 24, 12, 12, 6, 6, 6, 0, 0];
                    match (col, row) {
                        (6, _) | (_, 0 | 11) => 1,
                        (1..=5, _) if seven[row] & (1 << (col - 1)) != 0 => 3,
                        (_, 1 | 10) => 9,
                        _ => 10,
                    }
                }
                2 if (x + y) % 3 == 0 => 10,
                2 => 6,
                _ if x.abs_diff(11) + y.abs_diff(4).min(y.abs_diff(19)) <= 1 => 9,
                _ if y == 4 || y == 19 => 8,
                _ => 11,
            };
            put(40 + x, y, ink);
        }
    }
    // A second reel strip with a cherry, a seven and a gold bell.
    for (y, row) in [
        "1999991999991999991",
        "1aaaca1aaaaa1aaaaa1",
        "1aacaa1a333a1aa8aa1",
        "1a3a3a1aaa3a1a878a1",
        "1334331aa3aa1a878a1",
        "1a2a2a1aa3aa1777771",
        "1aaaaa1aaaaa1aa6aa1",
        "1999991999991999991",
    ]
    .iter()
    .enumerate()
    {
        for (x, c) in row.chars().enumerate() {
            put(24 + x, 56 + y, c.to_digit(16).unwrap() as u8);
        }
    }
    for y in 0usize..24 {
        for x in 0usize..48 {
            let edge = x.min(47 - x).min(y.min(23 - y));
            let d = x.abs_diff(23) + y.abs_diff(11);
            put(
                x,
                32 + y,
                match edge {
                    0 => 1,
                    1 => 6,
                    2 => 8,
                    3 => 9,
                    4 => 11,
                    _ if d == 5 || d == 2 => 8,
                    _ if d < 2 => 10,
                    _ if (x + y) % 6 == 0 || (x + 24 - y) % 6 == 0 => 13,
                    _ => 12,
                },
            );
        }
    }
    for y in 0usize..16 {
        for x in 0usize..16 {
            put(
                48 + x,
                32 + y,
                match y {
                    0 | 3 | 14 => 8,
                    1 | 2 | 13 => 6,
                    _ if x == 0 || x == 15 => 1,
                    _ if y < 10 => 3,
                    _ => 2,
                },
            );
            put(
                48 + x,
                48 + y,
                match y {
                    0 | 15 => 6,
                    1 | 14 => 8,
                    2 | 13 => 9,
                    _ if (x + y) % 9 < 2 => 13,
                    _ => 12,
                },
            );
        }
    }
    // The felt begins at row 32. Rows 0..32 belong to the cabinet and poster.
    for (x, y, color) in [(9, 7, 3), (14, 9, 0), (31, 6, 0), (36, 8, 3)] {
        let y = y + 32;
        for a in 0..4 {
            for b in 0..6 {
                put(
                    x + a,
                    y + b,
                    if (1..=2).contains(&a) && (2..=3).contains(&b) {
                        color
                    } else {
                        10
                    },
                );
            }
        }
        for a in 0..3 {
            put(x + a, y + 7, if a == 1 { 9 } else { 4 });
            put(x + a, y + 8, 2);
        }
    }
    for y in 0usize..8 {
        for x in 0usize..24 {
            put(
                x,
                56 + y,
                match (x, y) {
                    (0 | 23, _) | (_, 0 | 7) => 6,
                    (3..=7, 2..=5) => 11,
                    (4..=6, 1..=4) => 13,
                    (10..=20, 2..=4) if x % 4 != 1 => 4,
                    _ => 14,
                },
            );
        }
    }
    tile
}

#[test]
fn cards_stay_on_the_felt_and_off_the_reels() {
    let sheet = pixels(btx::ARCADE);
    let at = |x: usize, y: usize| sheet[64 * y + x];
    // Centermost pixels of the first red and black cards, and the same
    // coordinates on the cabinet before applying the table origin.
    assert_eq!((at(10, 32 + 9), at(15, 32 + 11)), (3, 0));
    assert_eq!((at(10, 9), at(15, 11)), (8, 0));
    assert_eq!(at(14, 9), 8);
}
