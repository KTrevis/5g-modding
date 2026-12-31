importScripts("library.js");

const reader = new FileReaderSync();
const bytes = (blob) => new Uint8Array(reader.readAsArrayBuffer(blob));
const progress = (message) => postMessage({ message });
const text = (data) => new TextDecoder().decode(data);
const word = (data, offset) =>
  new DataView(data.buffer, data.byteOffset, data.length).getUint32(
    offset,
    true,
  );
const slots = ["black", "gold", "sequel"];
const codes = {
  black: /^IR[AB][OFDIS]$/,
  gold: /^IP[KG]J$/,
  sequel: /^IR[ED][OFDIS]$/,
};
let recipe;
const modules = new Map();

async function verify(data, expected, name) {
  const digest = new Uint8Array(await crypto.subtle.digest("SHA-256", data));
  if (
    Array.from(digest, (n) => n.toString(16).padStart(2, "0")).join("") !==
    expected
  )
    throw Error("Incompatible or damaged data in " + name);
}

async function resource(name) {
  const response = await fetch("import/" + name);
  if (!response.ok) throw Error("Missing installer resource " + name);
  const data = new Uint8Array(await response.arrayBuffer());
  await verify(data, recipe.resources[name], name);
  return data;
}

async function program(name) {
  if (!modules.has(name))
    modules.set(
      name,
      await WebAssembly.compile(await resource(name + ".wasm")),
    );
  return modules.get(name);
}

// Same length-prefixed ABI and output limits as updates/core/src/generators.rs.
async function generate(name, inputs, limit) {
  const { exports: api } = await WebAssembly.instantiate(await program(name));
  const size = inputs.reduce(
    (n, input) => n + 4 + ((input.length + 3) & ~3),
    0,
  );
  const start = api.__heap_base.value;
  const out = start + size;
  const missing = out + limit - api.memory.buffer.byteLength;
  if (missing > 0) api.memory.grow(Math.ceil(missing / 65536));
  const memory = new Uint8Array(api.memory.buffer);
  const view = new DataView(memory.buffer);
  let p = start;
  for (const input of inputs) {
    view.setUint32(p, input.length, true);
    memory.set(input, p + 4);
    p += 4 + ((input.length + 3) & ~3);
  }
  const n = api.generate(start, size, out, limit);
  if (n <= 0 || n > limit) throw Error("Incompatible game data for " + name);
  return new Uint8Array(api.memory.buffer, out, n).slice();
}

async function extractBlack(file) {
  const files = new Map();
  let api,
    name,
    parts,
    block,
    offset = -1;
  const memory = () => new Uint8Array(api.memory.buffer);
  const string = (p) => text(memory().subarray(p, memory().indexOf(0, p)));
  const instance = await WebAssembly.instantiate(await program("extract"), {
    files: {
      read(at, p, n) {
        if (!block || at < offset || at + n > offset + block.length) {
          offset = at;
          block = bytes(file.slice(at, at + Math.max(n, 2 << 20)));
        }
        memory().set(block.subarray(at - offset, at - offset + n), p);
        return n;
      },
      open(p) {
        name = string(p);
        parts = [];
      },
      write(p, n) {
        parts.push(memory().slice(p, p + n));
      },
      close() {
        if (name !== ".eidos_partial") files.set(name, new Blob(parts));
        parts = null;
      },
    },
    // The native extractor uses cookie streams for all cartridge I/O.
    wasi_snapshot_preview1: {
      fd_close: () => 8,
      fd_seek: () => 8,
      fd_write: () => 8,
    },
  });
  api = instance.exports;
  api._initialize();
  const error = api.extract(file.size);
  if (error) throw Error(string(error) || "Invalid Black or White cartridge.");
  return files;
}

function cartridge(file, slot) {
  if (file.size < 512 || file.size > 512 << 20)
    throw Error("Choose a valid .nds file.");
  const header = bytes(file.slice(0, 512));
  const code = text(header.subarray(12, 16));
  if (!codes[slot].test(code))
    throw Error("Wrong game or language for this slot.");
  let crc = 65535;
  for (const byte of header.subarray(0, 0x15e)) {
    crc ^= byte;
    for (let i = 0; i < 8; i++) crc = (crc >>> 1) ^ (crc & 1 ? 0xa001 : 0);
  }
  if (crc !== (header[350] | (header[351] << 8)))
    throw Error("Damaged cartridge header.");
  const start = word(header, 72),
    length = word(header, 76);
  if (
    start < 512 ||
    start + length > file.size ||
    !length ||
    length % 8 ||
    length > 65536 * 8 ||
    (slot === "gold" && length !== recipe.count * 8)
  )
    throw Error("Invalid cartridge file table.");
  const table = bytes(file.slice(start, start + length));
  let total = 0;
  const ranges = [];
  for (let i = 0; i < length; i += 8) {
    const a = word(table, i),
      b = word(table, i + 4);
    total += b - a;
    if (a > b || b > file.size || (a !== b && a < 512) || total > file.size)
      throw Error("Invalid cartridge file range.");
    ranges.push([a, b]);
  }
  return {
    code,
    read(id, max) {
      const pair = ranges[id];
      if (!pair || pair[1] - pair[0] > max)
        throw Error("Missing or invalid archive " + id);
      return bytes(file.slice(...pair));
    },
  };
}

async function extractGold(rom) {
  const raw = new Map(),
    base = new Map();
  for (const [id, name, hash] of recipe.inputs) {
    const data = rom.read(id, 32 << 20);
    await verify(data, hash, name);
    raw.set(name, new Blob([data]));
  }
  for (const [group, ids] of Object.entries(recipe.sources)) {
    progress("Preparing " + group + "…");
    const source = bytes(
      new Blob(
        ids.map((id) => raw.get(recipe.inputs.find((row) => row[0] === id)[1])),
      ),
    );
    const patch = await resource(group);
    const result = await generate(
      "convert",
      [source, patch],
      patch.length - 8 - word(patch, 0),
    );
    for (const [name, [kind, start, size, hash]] of Object.entries(
      recipe.files,
    )) {
      if (kind !== group && !(kind === "sdat" && group === "sound")) continue;
      const data = (kind === "sdat" ? source : result).subarray(
        start,
        start + size,
      );
      await verify(data, hash, name);
      base.set(name, new Blob([data]));
    }
  }
  return { raw, base };
}

function extractSequel(rom) {
  const files = new Map();
  for (const [name, id] of Object.entries(recipe.sequelInputs)) {
    files.set(name, new Blob([rom.read(id, 32 << 20)]));
  }
  return files;
}

async function runJobs(sources, output) {
  for (const job of recipe.jobs) {
    const inputs = [];
    for (const path of job.inputs) {
      const kind = path.split("/")[0],
        name = path.slice(kind.length + 1);
      if (kind === "art") inputs.push(await resource(name));
      else if (kind === "u32")
        inputs.push(new Uint8Array(new Uint32Array([Number(name)]).buffer));
      else inputs.push(bytes(sources[kind].get(name)));
    }
    const result = await generate(job.module, inputs, job.limit);
    if (job.sha256) await verify(result, job.sha256, job.output);
    output.set(job.output, new Blob([result]));
  }
}

async function update(db, state, slot, file) {
  const rom = cartridge(file, slot);
  progress("Checking and extracting " + rom.code + "…");
  let value;
  if (slot === "black") value = await extractBlack(file);
  if (slot === "gold") value = await extractGold(rom);
  if (slot === "sequel") value = extractSequel(rom);
  const next = { ...state, [slot]: rom.code, revision: crypto.randomUUID() };
  let assets;
  if (slots.every((key) => next[key])) {
    progress("Preparing Kanto…");
    const [black, gold, sequel] = await readLibrary(db, ...slots);
    const { raw, base } = slot === "gold" ? value : gold;
    assets = new Map(base);
    await runJobs(
      {
        black: slot === "black" ? value : black,
        rom: slot === "sequel" ? value : sequel,
        raw,
        base,
        generated: assets,
      },
      assets,
    );
    next.version = recipe.version;
  }
  progress("Saving to this browser…");
  await new Promise((resolve, reject) => {
    const tx = db.transaction("files", "readwrite");
    const store = tx.objectStore("files");
    const request = store.get("state");
    request.onsuccess = () => {
      if (request.result?.revision !== state.revision) return tx.abort();
      store.put(value, slot);
      if (assets) store.put(assets, "assets");
      store.put(next, "state");
    };
    tx.oncomplete = resolve;
    tx.onabort = () =>
      reject(tx.error || Error("Library changed in another tab. Reload Play."));
  });
  return next;
}

onmessage = async ({ data: { slot, file } }) => {
  let db;
  try {
    recipe ??= await (await fetch("import/manifest.json")).json();
    db = await openLibrary();
    const [saved] = await readLibrary(db, "state");
    const state =
      saved?.recipe === recipe.version
        ? saved
        : { recipe: recipe.version, revision: saved?.revision };
    if (file && !slots.includes(slot)) throw Error("Unknown cartridge.");
    postMessage({ state: file ? await update(db, state, slot, file) : state });
  } catch (error) {
    postMessage({
      error:
        error.name === "QuotaExceededError"
          ? "Not enough browser storage. Free some space and try again."
          : error.message,
    });
  } finally {
    db?.close();
  }
};
