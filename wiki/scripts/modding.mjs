import { mkdirSync, readFileSync, readdirSync, unlinkSync, writeFileSync } from 'node:fs';
import { slug as githubSlug } from 'github-slugger';
import { LuaFactory } from 'wasmoon';

const read = path => readFileSync('../' + path, 'utf8');
const pages = [];
function page(slug, title, body) {
  pages.push({ slug, title, body });
}

page('', 'Your First Mod', read('eidos/docs/lua-wiki/index.md'));

// imports.lua describes optional mod libraries, not built-in Lua bindings.
const dir = 'eidos/sdk/lua/types';
const sources = ['eidos', 'game', 'objects', 'patrol', 'pause'].map(name => read(dir + '/' + name + '.lua'));
const functions = new Map();
const types = new Map();
const events = new Map();
const constants = new Map();
const members = new Map();
function indexMember(owner, name) {
  if (!members.has(owner)) members.set(owner, []);
  members.get(owner).push(name);
}
const globals = { EidosStorage: 'Mod.Storage', EidosField: 'Mod.Field' };
for (const source of sources) {
  for (const [, name, type] of source.matchAll(/^---@overload fun\(name: '([^']+)', callback: fun\(event: (\w+)/gm)) {
    events.set(name, type);
  }
  let notes = [];
  let fields;
  let owner;
  for (const [, name, value] of source.matchAll(/^    ([A-Z_0-9]+) = (-?\d+),$/gm)) {
    const group = name.split('_')[0];
    if (!constants.has(group)) constants.set(group, []);
    indexMember(group, 'Mod.Game.' + name);
    constants.get(group).push('- `Mod.Game.' + name + ' = ' + value + '`');
  }
  for (const line of source.split('\n')) {
    const declaration = line.match(/^---@(?:class|alias) (?:\(exact\) )?(\w+)(.*)/);
    const fn = line.match(/^function ([\w.:]+)\((.*?)\)/);
    if (declaration) {
      const [, name, base] = declaration;
      owner = name;
      fields = [...notes];
      if (base.trim()) fields.push('`' + base.trim() + '`');
      types.set(name, fields);
    } else if (line.startsWith('---@field ')) {
      fields.push('- `' + line.slice(10) + '`');
      const method = line.match(/^---@field (\w+)(\??) fun(\(.*)$/);
      if (method && globals[owner] && !method[2]) {
        const name = globals[owner] + '.' + method[1];
        const [, signature, description] = method[3].match(/^(.*?)(?: ([A-Z][a-z]+ .*\.))?$/);
        functions.set(name, ['`' + name + signature + '`', description].filter(Boolean));
      } else if (method) indexMember(owner, owner + '.' + method[1]);
    } else if (fn) {
      functions.set(fn[1], ['```lua\n' + fn[1] + '(' + fn[2] + ')\n```', ...notes]);
    } else if (/^---@(?:param|return|vararg) /.test(line)) {
      const [, kind, value] = line.match(/^---@(\w+) (.+)/);
      const label = { param: 'Parameter', return: 'Returns', vararg: 'Variadic arguments' }[kind];
      notes.push('- **' + label + '** `' + value + '`');
      continue;
    } else if (/^---[^@]/.test(line)) {
      notes.push(line.slice(3).trim());
      continue;
    } else if (line.startsWith('---@overload')) {
      if (!line.includes('callback: fun(event:')) notes.push('- **Overload** `' + line.slice(13) + '`');
      continue;
    }
    notes = [];
  }
}

const slugOf = name => name.replace(/([a-z0-9])([A-Z])/g, '$1-$2').replace(/[.:]/g, '-').toLowerCase();
const urlOf = (category, name) => '/modding/' + category + '/' + slugOf(name) + '/';
const children = {};
const search = [];
const links = [];

function category(key, title, intro, entries) {
  if (!entries.size) throw new Error('Empty Lua reference: ' + key);
  page(key, title, intro);
  const items = children[key] = [];
  const slugs = new Set();
  for (const [name, lines] of [...entries].sort(([a], [b]) => a.localeCompare(b, 'en'))) {
    const slug = slugOf(name);
    if (slugs.has(slug)) throw new Error('Duplicate Lua page: ' + slug);
    slugs.add(slug);
    const url = urlOf(key, name);
    items.push([name, url, githubSlug(name)]);
    search.push([name, url, title]);
    if (key === 'types' || key === 'constants') {
      for (const member of members.get(name) ?? []) search.push([member, url, title]);
    }
    const body = lines.join('\n\n') || 'This type has no documented fields.';
    const related = [...new Set(body.match(/\bEidos\w+/g))].filter(t => types.has(t) && t !== name && !body.includes(urlOf('types', t)));
    const references = related.map(t => '[' + t + '](' + urlOf('types', t) + ')');
    page(key + '/' + slug, name, body + (references.length ? '\n\n## Related types\n\n' + references.join(' · ') : ''));
  }
}

types.get('EidosAssets').push('See [Mod.Assets.loadImage](/modding/api/mod-assets-load-image/).');
types.get('EidosImage').push('Image handle returned by [Mod.Assets.loadImage](/modding/api/mod-assets-load-image/).');
types.get('EidosGame').push('See [functions](/modding/api/) and [constants](/modding/constants/).');
functions.get('Mod.On').push('See [event names and payloads](/modding/events/).');
functions.get('Mod.Game.PartyCount').push('Returns the number of Pokémon in the party. See [Your First Mod](/modding/).');

category('api', 'Lua API', 'Choose a function or press **/** to search. Use callbacks to change game state.', functions);

const payloads = new Map();
for (const [name, type] of events) {
  if (!types.has(type)) throw new Error('Missing payload for ' + name);
  payloads.set(name, [
    '```lua\nMod.On("' + name + '", function(event)\n    -- Handle the event here.\nend)\n```',
    'Payload: [`' + type + '`](' + urlOf('types', type) + ')',
    ...types.get(type),
  ]);
}
category('events', 'Events', [
  'Register [Mod.On](/modding/api/mod-on/) handlers when the script loads. Each callback receives an event object.',
  'Only writable fields are copied back. Arrays start at 1. Return `true` or `Mod.Game.EVENT_REFUSE` to refuse an event that permits refusal.',
].join('\n\n'), payloads);
category('types', 'Types & Fields', 'A question mark marks an optional field or value. Call methods that take `self` with a colon, as in `mon:IsValid()`.', types);
category('constants', 'Constants', 'Values exposed through `Mod.Game`, grouped by prefix.', constants);

const output = 'src/content/docs/modding';
const filenames = new Set(pages.map(({ slug }) => (slug || 'index') + '.md'));
for (const folder of ['', ...Object.keys(children)]) {
  mkdirSync(output + '/' + folder, { recursive: true });
  for (const file of readdirSync(output + '/' + folder)) {
    const path = folder ? folder + '/' + file : file;
    if (file.endsWith('.md') && !filenames.has(path)) unlinkSync(output + '/' + path);
  }
}
const lua = await new LuaFactory().createEngine();
let checked = 0;
try {
  for (const { slug, title, body } of pages) {
    if (!slug.includes('/')) {
      links.push([title, '/modding/' + (slug ? slug + '/' : '')]);
      if (!slug) {
        for (const [, heading] of body.matchAll(/^## (.+)$/gm)) {
          search.push([heading, '/modding/#' + githubSlug(heading), title]);
        }
      }
    }
    for (const [, code] of body.matchAll(/^```lua\n([\s\S]*?)^```/gm)) {
      lua.global.loadString(code, title + ' example ' + (checked + 1));
      lua.global.pop();
      checked++;
    }
    writeFileSync(output + '/' + (slug || 'index') + '.md', '---\ntitle: ' + JSON.stringify(title) + '\n---\n\n' + body + '\n');
  }
} finally {
  lua.global.close();
}
writeFileSync('src/content/modding.json', JSON.stringify({ links, children, search: [...links, ...search] }));
console.log('Checked ' + checked + ' Lua examples across ' + pages.length + ' modding pages.');
