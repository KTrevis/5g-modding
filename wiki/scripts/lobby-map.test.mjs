import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import test from 'node:test';
import { lobbyMap } from './lobby-map.mjs';

test('every Kanto location resolves to a regional marker, including upper floors', () => {
  const root = resolve(import.meta.dirname, '../..');
  const locations = lobbyMap(root);
  const zones = JSON.parse(readFileSync(resolve(root, 'maps/zones.json'), 'utf8'));
  for (const { zone, name } of zones) {
    const place = locations[zone];
    assert.ok(place, name);
    assert.ok(place.x >= 0 && place.x < 256 && place.y >= 0 && place.y < 168, name);
  }
  for (const zone of [431, 433]) {
    const { x, y, area } = locations[zone];
    assert.deepEqual([x, y, area], [locations[428].x, locations[428].y, 'Pallet Town']);
  }
  assert.equal(locations[433].name, "Prof. Oak's Lab");
});
