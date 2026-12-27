import assert from 'node:assert/strict';
import { mkdirSync, readFileSync, readdirSync, unlinkSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';

const root = resolve(import.meta.dirname, '../..');
const plans = join(root, 'maps/plans');
const docs = join(root, 'wiki/src/content/docs');
const output = join(docs, 'locations');
const read = (path) => readFileSync(path, 'utf8');
const names = read(join(import.meta.dirname, 'species.txt'))
  .trim()
  .split(/\r?\n/);
assert.equal(names.length, 151);

// Default slot shares from game.WildEncounters in eidos/sdk/lua/objects.lua.
const ground = [20, 20, 10, 10, 10, 10, 5, 5, 4, 4, 1, 1];
const water = [60, 30, 5, 4, 1];
const fishing = [40, 40, 15, 4, 1];

// Safari grass is rolled in Lua. Read only the numeric literals, never run the mod.
function safariGrass() {
  const lua = read(join(root, 'mods/kanto/safari.lua'));
  const limits = lua
    .match(/local limits\s*=\s*\{([\d,\s]+)\}/)[1]
    .split(',')
    .map(Number);
  const weights = limits.map((end, i) => end - (limits[i - 1] ?? 0));
  const rows = lua.match(/local slots\s*=\s*\{([\s\S]*?)\n\}/)[1];
  const tables = new Map();
  for (const [, zone, row] of rows.matchAll(/\[(\d+)\]\s*=\s*(\{[\d,\s{}]+\})/g)) {
    const pairs = JSON.parse(row.replaceAll('{', '[').replaceAll('}', ']'));
    tables.set(Number(zone), { slots: pairs.map(([id, level]) => [id, level, level]), weights });
  }
  assert.equal(tables.size, 4, 'Check Safari Zone grass tables');
  return tables;
}
const safari = safariGrass();

function methods(plan) {
  const tables = [];
  function add(label, table, defaults) {
    if (!table || table.rate === 0) return;
    const slots = table.slots ?? table;
    const weights = table.weights ?? defaults;
    const context = plan.name + ' / ' + label;
    assert.equal(slots.length, weights.length, context);
    assert.equal(
      weights.reduce((a, b) => a + b, 0),
      100,
      context,
    );
    const entries = new Map();
    slots.forEach(([id, low, high], i) => {
      const share = weights[i];
      assert(Number.isInteger(share) && share >= 0, context);
      if (!share) return;
      assert(names[id - 1] && low >= 1 && low <= high && high <= 100, context);
      const entry = entries.get(id) ?? { id, levels: new Set(), share: 0 };
      entry.share += share;
      for (let level = low; level <= high; level++) entry.levels.add(level);
      entries.set(id, entry);
    });
    tables.push({ label, entries: [...entries.values()].sort((a, b) => b.share - a.share) });
  }
  add(
    plan.floor_encounters ? 'Walking' : 'Tall grass',
    safari.get(plan.zone) ?? plan.grass_encounters,
    ground,
  );
  add(
    plan.floor_encounters ? 'Dust clouds' : plan.bridge_shadows ? 'Rustling grass and shadows' : 'Rustling grass',
    plan.spot_encounters,
    ground,
  );
  add('Surf', plan.surf_encounters, water);
  add('Surf in rippling water', plan.ripple_encounters, water);
  add('Old Rod', plan.rod_encounters?.[665], fishing);
  add('Good Rod', plan.rod_encounters?.[666], fishing);
  add('Super Rod', plan.fishing_encounters, fishing);
  // FIELD_ENCOUNT_CheckFishingEncount bypasses ordinary rod weights in ripples.
  add('Super Rod in rippling water', plan.ripple_fishing, fishing);
  return tables;
}

function levels(set) {
  const ranges = [];
  for (const level of [...set].sort((a, b) => a - b)) {
    const last = ranges.at(-1);
    if (last && last[1] + 1 === level) last[1] = level;
    else ranges.push([level, level]);
  }
  return ranges.map(([a, b]) => (a === b ? a : a + '–' + b)).join(', ');
}

const zones = [];
for (const file of readdirSync(plans).filter((file) => file.endsWith('.json'))) {
  const plan = JSON.parse(read(join(plans, file)));
  const tables = methods(plan);
  if (tables.length) zones.push({ name: plan.name, slug: file.slice(0, -5), tables });
}
assert(zones.length, 'No encounter tables found');
zones.sort((a, b) => a.name.localeCompare(b.name, 'en', { numeric: true }));

// Starlight owns the URLs and metadata. Astro renders the tables from the same
// records in both directions, without sending the encounter database to clients.
const pokedex = names.map((name, i) => ({ id: i + 1, name, encounters: [] }));
const groups = new Map();
for (const { name, slug, tables } of zones) {
  const [place, section] = name.split(/ [-–] /, 2);
  if (!groups.has(place)) groups.set(place, []);
  groups.get(place).push({ name, section, slug: 'locations/' + slug });

  for (const table of tables) {
    // Keep existing links to the shared grass and shadow table.
    table.anchor = table.label === 'Rustling grass' ? 'rustling-grass-and-shadows' : table.label.toLowerCase().replaceAll(' ', '-');
    for (const entry of table.entries) {
      entry.levels = levels(entry.levels);
      pokedex[entry.id - 1].encounters.push({
        name,
        slug,
        label: table.label,
        anchor: table.anchor,
        levels: entry.levels,
        share: entry.share,
      });
    }
  }
}
for (const mon of pokedex) mon.encounters.sort((a, b) => b.share - a.share);
const sidebar = [];
const routes = { label: 'Routes', collapsed: true, items: [] };
for (const [place, pages] of groups) {
  const isRoute = /^Route \d+$/.test(place);
  if (isRoute && !routes.items.length) {
    sidebar.push(routes);
  }
  const parent = isRoute ? routes.items : sidebar;
  if (pages.length === 1) {
    const [{ slug }] = pages;
    parent.push({ slug });
    continue;
  }
  const label = place === 'Harbor' ? 'Harbors' : place;
  const items = pages.map(({ section, slug }) => ({ label: section ?? 'Main area', slug }));
  parent.push({ label, collapsed: true, items });
}

function writePages(dir, pages) {
  mkdirSync(dir, { recursive: true });
  const stale = new Set(readdirSync(dir).filter((file) => file.endsWith('.md')));
  for (const [slug, title] of pages) {
    writeFileSync(join(dir, slug + '.md'), `---\ntitle: ${JSON.stringify(title)}\n---\n`);
    stale.delete(slug + '.md');
  }
  for (const file of stale) unlinkSync(join(dir, file));
}

writePages(
  output,
  zones.map((zone) => [zone.slug, zone.name]),
);
writePages(
  join(docs, 'pokedex'),
  pokedex.map(({ id, name }) => [id, '#' + String(id).padStart(3, '0') + ' ' + name]),
);
writeFileSync(join(docs, 'index.md'), '---\ntitle: Locations\n---\n');
writeFileSync(join(docs, '../locations.json'), JSON.stringify({ sidebar, zones, pokedex }));
console.log('Generated', zones.length, 'locations and', pokedex.length, 'Pokédex entries');
