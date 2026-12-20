// Composite at the native Town Map resolution so both clients use the same pixels.
import { readdirSync, readFileSync, writeFileSync } from 'node:fs';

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

// The islands occupy the open water in the southwest of the regional map.
// Their order follows the ferry panels. The last two are event destinations.
const sevii = [[13,139],[29,143],[46,137],[63,141],[79,134],
  [25,158],[49,156],[69,157],[85,151]];
const shores = [
  [[0,-3,4],[-1,1,4],[1,4,2]], [[-2,1,4],[1,-1,3],[2,-4,2]],
  [[-5,0,3],[-1,0,3],[2,1,4]], [[0,0,4],[-2,1,2]],
  [[0,0,4],[4,-3,2],[-3,4,2]], [[0,-3,3],[1,0,4],[-1,2,3]],
  [[-1,-3,3],[0,0,4],[2,3,3],[5,4,1]], [[0,0,3]], [[0,-1,2],[0,1,3]],
];
for (const [i, [x, y]] of sevii.entries()) {
  for (const [margin, color] of [[2,0x126880],[1,0x8db993],[0,0x187342]]) {
    for (const [dx,dy,size] of shores[i]) disc([x+dx,y+dy], size+margin, color);
  }
  disc([x,y], 2, shadow, 1);
  disc([x,y], 2, i < 7 ? gold : 0x94bd39);
}
const additions = [
  [740,162,143], [741,144,152], [742,105,133],
  ...[743,744,745,746,747].map(id => [id,130,147]),
  [760,...cinnabar], [761,...cinnabar], [765,...cinnabar], [766,...cinnabar],
  [790,181,33], [791,181,33], [792,181,33], [793,107,55], [794,107,44],
  [795,191,63], [796,201,71], [804,...cinnabar],
  ...sevii.flatMap((xy, i) => [[810+i,...xy],[819+i,...xy]]),
  ...[[870,1],[883,4],[887,3],[888,6],[889,1],[890,3],[905,5],[920,6],
      [921,6],[945,8],[948,7],[956,7],[967,5]].map(([id,island]) => [id,...sevii[island-1]]),
];
const labels = new Map();
for (const file of readdirSync(new URL('plans/', import.meta.url)).filter(f => f.endsWith('.json'))) {
  const plan = JSON.parse(readFileSync(new URL('plans/' + file, import.meta.url), 'utf8'));
  labels.set(plan.zone, plan.name);
}
const markers = additions.map(([zone,x,y]) => {
  if (!labels.has(zone)) throw Error(`Missing plan for zone ${zone}`);
  return `${zone} ${x} ${y} ${labels.get(zone)}\n`;
}).join('');

writeFileSync(new URL('../mods/kanto/kanto.rgba', import.meta.url), pixels);
writeFileSync(new URL('../mods/kanto/kanto.txt', import.meta.url),
  `428 ${pallet.join(' ')} Bourg Palette\n429 ${route1.join(' ')} Route 1\n725 82 85 Route 22\n727 72 84 Route 23\n728 66 83 Route Victoire - RDC\n729 66 83 Route Victoire - 1er étage\n730 66 83 Route Victoire - 2e étage\n731 ${indigo.join(' ')} Plateau Indigo\n732 ${indigo.join(' ')} Ligue Pokémon - Hall\n733 ${indigo.join(' ')} Ligue Pokémon - Communication\n734 ${indigo.join(' ')} Conseil des Quatre - Olga\n735 ${indigo.join(' ')} Conseil des Quatre - Aldo\n736 ${indigo.join(' ')} Conseil des Quatre - Agatha\n737 ${indigo.join(' ')} Conseil des Quatre - Peter\n738 ${indigo.join(' ')} Ligue Pokémon - Maître\n739 ${indigo.join(' ')} Panthéon\n434 ${viridian.join(' ')} Jadielle\n440 ${route2.join(' ')} Route 2\n442 ${forest.join(' ')} Forêt de Jade\n443 ${pewter.join(' ')} Argenta\n451 ${route3.join(' ')} Route 3\n452 135 35 Route 4 - Ouest\n454 165 36 Route 4 - Est\n455 139 30 Mont Sélénite - RDC\n456 139 30 Mont Sélénite - SS1\n457 139 30 Mont Sélénite - SS2\n458 ${cerulean.join(' ')} Azuria\n468 194 28 Route 24\n469 ${cape.join(' ')} Route 25\n471 191 55 Route 5\n473 ${saffron.join(' ')} Safrania\n495 210 73 Route 8\n496 ${lavender.join(' ')} Lavanville\n514 213 45 Route 9\n509 229 60 Route 10\n512 224 58 Grotte - RDC\n513 224 58 Grotte - SS1\n515 191 82 Route 6\n518 176 73 Route 7\n521 211 95 Route 11\n524 229 102 Route 12\n527 219 116 Route 13\n530 207 125 Route 14\n533 184 134 Route 15\n536 150 81 Route 16\n539 137 110 Route 17\n542 149 134 Route 18\n545 191 95 Carmin sur Mer\n575 162 76 Céladopole\n620 162 134 Parmanie\n640 111 56 Cave Taupiqueur - Entrée nord\n641 154 68 Cave Taupiqueur - Galerie\n642 206 95 Cave Taupiqueur - Entrée sud\n650 191 105 Océane - Port de Carmin\n680 165 119 Parc Safari - Centre\n681 168 119 Parc Safari - Est\n682 165 116 Parc Safari - Nord\n683 162 119 Parc Safari - Ouest\n701 194 70 Souterrain 5–6\n706 192 73 Souterrain 7–8 – SS1\n` + markers);
