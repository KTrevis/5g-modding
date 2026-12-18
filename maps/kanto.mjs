// Composite at the native Town Map resolution so both clients use the same pixels.
import { readFileSync, writeFileSync } from 'node:fs';

const width = 256, height = 168;
const pixels = readFileSync(new URL('kanto-terrain.rgba', import.meta.url));
if (pixels.length !== width * height * 4) throw Error('Invalid terrain size');

function dot(x, y, color) {
  pixels.writeUInt32BE(color * 256 + 255, 4 * (x + y * width));
}

const pallet = [105, 113], viridian = [102, 79], pewter = [109, 29];
const cerulean = [191, 41], lavender = [229, 75], saffron = [191, 70];
const celadon = [162, 76], vermilion = [191, 95], fuchsia = [162, 134];
const cinnabar = [105, 153], indigo = [62, 83], cape = [218, 15];
const route1 = [105, 96], route2 = [105, 65], forest = [107, 50], route3 = [128, 33];
const towns = [pallet, viridian, pewter, cerulean, lavender, saffron,
  celadon, vermilion, fuchsia, cinnabar, indigo];
const roads = [
  [indigo, [82, 85], viridian, [105, 65], pewter],
  [pewter, route3, [146, 37], [172, 35], cerulean],
  [cape, [197, 15], cerulean, [213, 45], [229, 45], lavender],
  [cerulean, saffron, vermilion, [229, 95]],
  [celadon, saffron, lavender, [229, 116], [208, 116], [207, 134], fuchsia],
  [celadon, [138, 86], [136, 133], fuchsia],
  [viridian, route1, pallet, cinnabar, [130, 153], [162, 151], fuchsia],
];

// Two-pixel gold tracks, with the offset dark edge used by the Town Map.
function track([x, y], [u, v], offset, color) {
  const count = Math.max(Math.abs(x-u), Math.abs(y-v));
  for (let i = 0; i <= count; i++) {
    const a = Math.round(x + (u-x)*i/count);
    const b = Math.round(y + (v-y)*i/count) + offset;
    dot(a, b, color);
    dot(a-1, b, color);
    dot(a, b-1, color);
    dot(a-1, b-1, color);
  }
}
const gold = 0xffc64a, shadow = 0x28251c;
for (const [offset, color] of [[2, shadow], [0, gold]]) {
  for (const road of roads) {
    for (let i = 1; i < road.length; i++) track(road[i-1], road[i], offset, color);
  }
}

// Half-pixel centres keep the rings symmetrical on the even-sized DS grid.
function disc([x, y], r, color, offset = 0) {
  for (let i = -r; i < r; i++) {
    for (let j = -r; j < r; j++) {
      if ((i+.5)**2 + (j+.5)**2 <= r*r) dot(x+i, y+j+offset, color);
    }
  }
}
for (const town of [...towns, cape]) {
  const radius = town === cape ? 4 : 6;
  disc(town, radius, shadow, 2);
  disc(town, radius, gold);
  disc(town, radius-2, 0x695a4a);
}
// Landmarks sit next to the route, leaving the gold line uninterrupted.
for (const spot of [[58,56],[43,82],[66,108],[111,56],[139,30],[181,33],
  [224,58],[206,60],[154,68],[165,119],[130,147],[216,101],[231,132]]) {
  disc(spot, 3, 0x153421, 2);
  disc(spot, 3, 0x94bd39);
  disc(spot, 2, 0x187342);
}

writeFileSync(new URL('../mods/kanto/kanto.rgba', import.meta.url), pixels);
writeFileSync(new URL('../mods/kanto/kanto.txt', import.meta.url),
  `428 ${pallet.join(' ')} Bourg Palette\n429 ${route1.join(' ')} Route 1\n434 ${viridian.join(' ')} Jadielle\n440 ${route2.join(' ')} Route 2\n442 ${forest.join(' ')} Forêt de Jade\n443 ${pewter.join(' ')} Argenta\n451 ${route3.join(' ')} Route 3\n452 135 35 Route 4 - Ouest\n454 165 36 Route 4 - Est\n455 139 30 Mont Sélénite - RDC\n456 139 30 Mont Sélénite - SS1\n457 139 30 Mont Sélénite - SS2\n458 ${cerulean.join(' ')} Azuria\n468 194 28 Route 24\n469 ${cape.join(' ')} Route 25\n471 191 55 Route 5\n473 ${saffron.join(' ')} Safrania\n495 210 73 Route 8\n496 ${lavender.join(' ')} Lavanville\n514 213 45 Route 9\n509 229 60 Route 10\n512 224 58 Grotte - RDC\n513 224 58 Grotte - SS1\n530 207 125 Route 14\n`);
