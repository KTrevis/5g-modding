import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';

export function lobbyMap(root) {
  const read = (path) => readFileSync(join(root, path), 'utf8');
  const locations = {};
  const exits = new Map();
  for (const row of read('mods/kanto/kanto.txt').trim().split('\n')) {
    const [zone, x, y, ...name] = row.split(' ');
    locations[zone] = { x: Number(x), y: Number(y), name: name.join(' ') };
  }
  for (const file of readdirSync(join(root, 'maps/plans'))) {
    if (!file.endsWith('.json')) continue;
    const plan = JSON.parse(read('maps/plans/' + file));
    exits.set(
      plan.zone,
      (plan.warps ?? []).map((w) => w.to?.[0]),
    );
  }

  // Follow the shortest chain of exits to a regional marker, including upstairs rooms.
  for (const { zone, name } of JSON.parse(read('maps/zones.json'))) {
    if (locations[zone]) continue;
    const queue = new Set([zone]);
    for (const current of queue) {
      const marker = locations[current];
      if (marker && !marker.area) {
        locations[zone] = { x: marker.x, y: marker.y, name, area: marker.name };
        break;
      }
      for (const next of exits.get(current) ?? []) queue.add(next);
    }
  }
  return locations;
}
