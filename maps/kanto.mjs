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
const positions = [
  [428,...pallet], [429,...route1], [434,...viridian], [440,...route2],
  [442,...forest], [443,...pewter], [451,...route3], [452,135,35], [454,165,36],
  ...[455,456,457].map(id => [id,139,30]),
  [458,...cerulean], [468,194,28], [469,...cape], [471,191,55], [473,...saffron],
  [495,210,73], [496,...lavender], [514,213,45], [509,229,60], [511,229,65],
  [512,224,58], [513,224,58], [515,191,82], [518,176,73], [521,211,95],
  [524,229,102], [527,219,116], [530,207,125], [533,184,134], [536,150,81],
  [539,137,110], [542,149,134], [545,...vermilion], [575,...celadon], [620,...fuchsia],
  [640,111,56], [641,154,68], [642,206,95], [650,191,105], [680,165,119],
  [681,168,119], [682,165,116], [683,162,119], [701,194,70], [706,192,73],
  [740,162,143], [741,144,152], [747,119,153], [725,105,133],
  ...[742,743,744,745,746].map(id => [id,130,147]),
  ...[726,735,739,729,804].map(id => [id,...cinnabar]),
  [748,82,85], [749,76,84], [750,72,84],
  ...[751,752,753].map(id => [id,66,83]),
  ...[754,755,762,756,757,758,759,760,761].map(id => [id,...indigo]),
  ...[763,764,765].map(id => [id,181,33]),
  [793,107,55], [794,107,44], [795,191,63], [796,201,71],
  ...sevii.flatMap((xy, i) => [[810+i,...xy],[819+i,...xy]]),
  ...[[870,1],[883,4],[887,3],[888,6],[889,1],[890,3],[905,5],[920,6],
      [921,6],[945,8],[948,7],[956,7],[967,5]].map(([id,island]) => [id,...sevii[island-1]]),
];
const labels = new Map();
for (const file of readdirSync(new URL('plans/', import.meta.url)).filter(f => f.endsWith('.json'))) {
  const plan = JSON.parse(readFileSync(new URL('plans/' + file, import.meta.url), 'utf8'));
  labels.set(plan.zone, plan.name);
}
const markers = positions.map(([zone,x,y]) => {
  if (!labels.has(zone)) throw Error(`Missing plan for zone ${zone}`);
  return `${zone} ${x} ${y} ${labels.get(zone)}\n`;
}).join('');

writeFileSync(new URL('../mods/kanto/kanto.rgba', import.meta.url), pixels);
writeFileSync(new URL('../mods/kanto/kanto.txt', import.meta.url), markers);
