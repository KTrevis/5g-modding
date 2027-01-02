importScripts("gl.js");
// The module owns all game state. Only the browser profile is writable.
const log = (message) => {
  if (String(message).trim()) postMessage(String(message).trimEnd());
};
const enc = new TextEncoder(),
  dec = new TextDecoder();
let game, buffer, mem, view;
function refresh() {
  if (buffer !== game.memory.buffer) {
    buffer = game.memory.buffer;
    mem = new Uint8Array(buffer);
    view = new DataView(buffer);
  }
}
const read = (p) => view.getUint32(p, true);
const put = (p, v) => view.setUint32(p, v, true);
const wide = (p, v) => view.setBigUint64(p, BigInt(v), true);
const str = (p, n) =>
  dec.decode(mem.subarray(p, n == null ? mem.indexOf(0, p) : p + n));
const copy = (p, s) => mem.set(enc.encode(s + "\0"), p);
const now = () => BigInt(Math.floor(performance.now() * 1e6));
// Safari can expose a JSPI import as a callable that fails instanceof.
// Wrapping it in another JS frame prevents WebKit from suspending Wasm.
const suspending = new WeakSet();
function suspend(f) {
  const fn = new WebAssembly.Suspending(f);
  suspending.add(fn);
  return fn;
}
const delay = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

// Older workers renamed only the campaign directory. Recover its orphaned
// children only if they still match the whole copy made by bw_profile_campaign.
function recoverKantoCopy(entries) {
  const root = "profile/saves/",
    dest = root + "campaign-kanto",
    stage = dest + ".tmp";
  const orphans = entries.filter(([path]) => path.startsWith(stage + "/"));
  if (!orphans.length) return false;
  const files = new Map(entries);
  if (
    files.size !== entries.length ||
    files.has(stage) ||
    !files.get(dest)?.dir
  )
    return false;
  const copied = /^(pokeblack\.sav|slot\.txt|games\.ini|(slots|mods|games|multiplayer)(\/.*)?)$/;
  const save = /^(pokeblack|(slots\/save|games\/game)[1-9]\d*|multiplayer\/(host|session|games\/[^/]+\/host))\.sav$/;
  const valid = (file) =>
    ArrayBuffer.isView(file.data) &&
    file.data.BYTES_PER_ELEMENT === 1 &&
    file.data.length === file.size;
  let count = 0;
  let hasSave = false;
  for (const [path, original] of entries) {
    if (!path.startsWith(root)) continue;
    const name = path.slice(root.length);
    if (!copied.test(name)) continue;
    if (name.includes("/") && !files.get(path.slice(0, path.lastIndexOf("/")))?.dir)
      return false;
    const copy = files.get(stage + "/" + name);
    if (!copy || !!copy.dir !== !!original.dir) return false;
    if (!original.dir && (!valid(copy) || !valid(original) ||
      copy.size !== original.size ||
      !copy.data.every((byte, i) => byte === original.data[i])))
      return false;
    if (!original.dir && original.size > 0 && save.test(name)) hasSave = true;
    count++;
  }
  if (!hasSave || count !== orphans.length) return false;
  // The failed migration may have reached the field before the first
  // manual save. Keep its firmware and put its new-game mod files aside.
  // Any native save, pending write or other unexpected file takes priority.
  const active = entries.filter(([path]) => path.startsWith(dest + "/"));
  if (active.length) {
    const firmware = dest + "/firmware.bin",
      mods = dest + "/mods",
      backup = dest + ".previous-mods";
    if (files.get(firmware)?.size !== 0x40000 || !valid(files.get(firmware)) ||
        entries.some(([path]) => path === backup || path.startsWith(backup + "/")))
      return false;
    for (const [path, file] of active) {
      if (path === firmware) continue;
      const name = path.slice(dest.length + 1);
      if (file.dir ? !/^mods(\/[^/]+)?$/.test(name) :
          !/^mods\/[^/]+\/pokeblack\.bin$/.test(name) || !valid(file))
        return false;
      if (!files.get(path.slice(0, path.lastIndexOf("/")))?.dir) return false;
    }
    for (const entry of active) {
      if (entry[0] !== firmware) entry[0] = backup + entry[0].slice(mods.length);
    }
  }
  for (const entry of orphans) entry[0] = dest + entry[0].slice(stage.length);
  return true;
}

// Commit the save tree and mod sidecars together. Compare revisions inside
// the same transaction so a stale tab cannot replace another tab's save.
async function openProfile(key) {
  const db = await new Promise((resolve, reject) => {
    const req = indexedDB.open("eidos-local", 1);
    req.onupgradeneeded = () => req.result.createObjectStore("profiles");
    req.onsuccess = () => resolve(req.result);
    req.onerror = () => reject(req.error);
  });
  const { entries, revision } = await new Promise((resolve, reject) => {
    const req = db.transaction("profiles").objectStore("profiles").get(key);
    req.onsuccess = () => resolve(req.result ?? { entries: [], revision: 0 });
    req.onerror = () => reject(req.error);
  });
  const kanto = key === "kanto" || (key.startsWith("test-") && key.endsWith("-kanto"));
  let version = revision,
    dirty = kanto && recoverKantoCopy(entries),
    saveChanged = false,
    saving = false,
    failed = false;
  const keep = (path) =>
    path === "profile/settings.ini" ||
    path === "profile/touch_controls.txt" ||
    (path.startsWith("profile/saves/") && !path.endsWith(".tmp"));
  const status = (save) => postMessage({ save, profile: key, failed });
  function failSave(message) {
    failed = true;
    game.web_save_failed();
    status("NOT SAVED · " + message);
  }
  const saved = entries.some(([path, f]) => path.endsWith(".sav") && f.size);
  status(saved ? "Save loaded" : "No save yet");
  return {
    entries: entries.filter(([path]) => keep(path)),
    saved,
    change(path) {
      if (!keep(path)) return;
      dirty = true;
      if (path.endsWith(".sav")) saveChanged = true;
    },
    async flush(files, fd) {
      if (failed) return;
      const state = game.web_save_state();
      if (state < 0) {
        failSave("Game or mod write failed. Reload the previous save.");
        return;
      }
      if (state > 0) {
        // Starting a new game can leave the save hook open until the first
        // manual save. Show progress only after a save file actually changes.
        if (saveChanged && !saving) {
          status("Saving… Keep this tab open.");
          saving = true;
        }
        return;
      }
      saving = false;
      if (!dirty || [...fd.values()].some((e) => e.writing && keep(e.path)))
        return;
      dirty = false;
      const snapshot = [...files].filter(([path]) => keep(path));
      try {
        await new Promise((resolve, reject) => {
          const tx = db.transaction("profiles", "readwrite");
          const store = tx.objectStore("profiles");
          const req = store.get(key);
          req.onsuccess = () => {
            if ((req.result?.revision ?? 0) !== version) {
              tx.abort();
              return;
            }
            store.put({ entries: snapshot, revision: version + 1 }, key);
          };
          tx.oncomplete = resolve;
          tx.onabort = () =>
            reject(
              tx.error ?? Error("Another tab changed this profile. Reload."),
            );
        });
        version++;
        if (
          saveChanged &&
          snapshot.some(([path, f]) => path.endsWith(".sav") && f.size)
        )
          status("Saved in this browser · " + new Date().toLocaleTimeString());
        saveChanged = false;
      } catch (e) {
        failSave(e.message);
        log(String(e));
      }
    },
  };
}

// SDL requests signed stereo PCM. Keep its 70 ms queue moving even
// before the browser permits playback.
let playing = false,
  queuedUntil = 0;
const sampleRate = 32768;
const audio = {
  SDL_GetAudioDeviceFormat: () => 0,
  SDL_OpenAudioDeviceStream: () => 1,
  SDL_ResumeAudioStreamDevice: () => 1,
  SDL_DestroyAudioStream: () => {},
  SDL_GetAudioStreamQueued: () =>
    4 *
    Math.max(
      0,
      Math.round(((queuedUntil - performance.now()) * sampleRate) / 1000),
    ),
  SDL_PutAudioStreamData(stream, p, n) {
    queuedUntil =
      Math.max(performance.now(), queuedUntil) + (n * 250) / sampleRate;
    if (playing) {
      const samples = new Int16Array(mem.slice(p, p + n).buffer);
      postMessage({ samples, sampleRate }, [samples.buffer]);
    }
    return 1;
  },
};

function wasi(index, ids, args, walkthrough, profile, gpu, local) {
  const env = [
    "EIDOS_WINDOW_HIDDEN=1",
    "SDL_MAC_BACKGROUND_APP=1",
    "HOME=/profile",
    "EIDOS_PHONE=1",
    "EIDOS_USER_DIR=/profile",
    "EIDOS_GL_ES=1",
    gpu ? "EIDOS_LOOK_ES=1" : "EIDOS_LOOK_ES=0",
    gpu ? "EIDOS_RENDERER=gl" : "EIDOS_RENDERER=sdl",
    "EIDOS_LOOK_SIZE=1",
  ];
  const files = new Map(
    ids.map((path, id) => [path, { id, size: index[path] }]),
  );
  for (const [path, size] of Object.entries(index))
    if (size < 0) files.set(path, { dir: true });
  for (const path of ["", "profile", "profile/saves"])
    files.set(path, { dir: true });
  for (const [path, f] of local) files.set(path, f);
  for (const [path, f] of profile.entries) files.set(path, f);
  if (walkthrough) {
    env.push("EIDOS_UI_SCRIPT=/profile/entry.txt");
    const data = enc.encode(
      profile.saved
        ? "mash field A 35\nplay\n"
        : "mash name_entry A 18\nwait ready_name_length_0 1\ntype Red\nwait name_length_3 1\npckey Return\nmash field A 20\nplay\n",
    );
    files.set("profile/entry.txt", { data, size: data.length });
  }
  const fd = new Map([[3, { path: "", file: files.get("") }]]);
  let next = 4,
    luaCount = 0,
    bytes = 0;
  function name(d, p, n) {
    return (fd.get(d).path + "/" + str(p, n))
      .split("/")
      .filter((x) => x && x !== ".")
      .join("/");
  }
  function sizes(list, p, q) {
    put(p, list.length);
    put(q, enc.encode(list.join("\0")).length + 1);
    return 0;
  }
  function strings(list, p, q) {
    for (const s of list) {
      put(p, q);
      copy(q, s);
      p += 4;
      q += enc.encode(s).length + 1;
    }
    return 0;
  }
  function stat(f, p) {
    if (!f) return 44;
    mem.fill(0, p, p + 64);
    mem[p + 16] = f.dir ? 3 : 4;
    wide(p + 24, 1);
    wide(p + 32, f.size || 0);
    return 0;
  }
  function resize(entry, size) {
    if (!entry || entry.file.dir) return 8;
    if (!entry.path.startsWith("profile/")) return 69;
    if (!Number.isSafeInteger(size) || size < 0 || size > 0xffffffff) return 22;
    const f = entry.file;
    if (size === f.size) return 0;
    let data;
    try {
      data = new Uint8Array(size);
    } catch (error) {
      if (error instanceof RangeError) return 48; // ENOMEM
      throw error;
    }
    data.set(f.data.subarray(0, size));
    f.data = data;
    f.size = size;
    entry.writing = true;
    profile.change(entry.path);
    return 0;
  }
  function io(d, v, n, out, write, at) {
    const entry = fd.get(d);
    let pos = at == null ? entry?.pos : Number(at),
      total = 0;
    const f = entry?.file;
    if (d >= 3 && !f) return 8;
    if (f?.dir) return 31;
    if (write && entry?.append && at == null) pos = f.size;
    if (f && (!Number.isSafeInteger(pos) || pos < 0)) return 28;
    if (f?.blob && !f.data)
      f.data = new Uint8Array(new FileReaderSync().readAsArrayBuffer(f.blob));
    if (f && !f.data) {
      const req = new XMLHttpRequest();
      req.open("GET", "/file/" + f.id, false);
      req.responseType = "arraybuffer";
      req.send();
      if (req.status !== 200) throw Error("Read failed: " + entry.path);
      f.data = new Uint8Array(req.response);
      bytes += f.data.length;
      if (entry.path.endsWith(".lua")) luaCount++;
    }
    for (let i = 0; i < n; i++, v += 8) {
      const p = read(v);
      let len = read(v + 4);
      if (!entry) {
        if (write) log(str(p, len));
        else len = 0;
      } else if (write) {
        if (!entry.path.startsWith("profile/")) return 69;
        if (pos + len > f.size) {
          const error = resize(entry, pos + len);
          if (error) return error;
        } else {
          entry.writing = true;
          profile.change(entry.path);
        }
        f.data.set(mem.subarray(p, p + len), pos);
      } else {
        len = Math.min(len, Math.max(0, f.size - pos));
        mem.set(f.data.subarray(pos, pos + len), p);
      }
      pos += len;
      total += len;
    }
    if (entry && at == null) entry.pos = pos;
    put(out, total);
    return 0;
  }
  const clock = id => id ? now() : BigInt(Date.now()) * 1000000n;
  const unavailable = () => 52; // WASI ENOSYS, as in host/wasi.c
  return {
    flush: () => profile.flush(files, fd),
    fd_advise: unavailable,
    fd_allocate: unavailable,
    fd_fdstat_set_rights: unavailable,
    fd_filestat_set_times: unavailable,
    path_filestat_set_times: unavailable,
    path_readlink: unavailable,
    path_symlink: unavailable,
    // The game uses eidos.sock_* for WSS, not WASI sockets.
    sock_accept: unavailable,
    sock_recv: unavailable,
    sock_send: unavailable,
    sock_shutdown: unavailable,
    // A snapshot for the browser diagnostics, never imported by WASI.
    report: () =>
      log(
        `Read ${luaCount} Lua files · ${(bytes / 1048576).toFixed(1)} MiB cached · ${buffer.byteLength / 1048576} MiB linear memory`,
      ),
    args_sizes_get: (p, q) => sizes(args, p, q),
    args_get: (p, q) => strings(args, p, q),
    environ_sizes_get: (p, q) => sizes(env, p, q),
    environ_get: (p, q) => strings(env, p, q),
    clock_res_get(id, p) {
      wide(p, id ? 1000n : 1000000n);
      return 0;
    },
    clock_time_get: (id, prec, p) => {
      wide(p, clock(id));
      return 0;
    },
    sched_yield: () => 0,
    // WASI Preview 1 uses a 48-byte clock subscription for libc sleep.
    poll_oneoff: suspend(async (input, output, count, written) => {
      refresh();
      if (!count) return 28;
      if (count !== 1 || mem[input + 8] !== 0) return unavailable();
      const userdata = view.getBigUint64(input, true);
      const id = read(input + 16);
      const timeout = view.getBigUint64(input + 24, true);
      const absolute = view.getUint16(input + 40, true) & 1;
      const deadline = absolute ? timeout : clock(id) + timeout;
      for (let left = deadline - clock(id); left > 0n; left = deadline - clock(id))
        await delay(Math.min(Math.ceil(Number(left) / 1e6), 0x7fffffff));
      refresh();
      mem.fill(0, output, output + 32);
      wide(output, userdata);
      put(written, 1);
      return 0;
    }),
    random_get: (p, n) => {
      crypto.getRandomValues(mem.subarray(p, p + n));
      return 0;
    },
    fd_prestat_get: (d, p) => {
      if (d !== 3) return 8;
      put(p, 0);
      put(p + 4, 1);
      return 0;
    },
    fd_prestat_dir_name: (d, p) => {
      mem[p] = 47;
      return 0;
    },
    fd_fdstat_get(d, p) {
      if (d >= 3 && !fd.has(d)) return 8;
      mem.fill(0, p, p + 24);
      mem[p] = !fd.has(d) ? 2 : fd.get(d).file.dir ? 3 : 4;
      if (fd.get(d)?.append) mem[p + 2] = 1;
      wide(p + 8, -1);
      wide(p + 16, -1);
      return 0;
    },
    fd_fdstat_set_flags(d, flags) {
      if (d < 3 && !fd.has(d)) return 0;
      const entry = fd.get(d);
      if (!entry) return 8;
      entry.append = !!(flags & 1);
      return 0;
    },
    path_open(d, flags, p, n, of, r, inh, ff, out) {
      const path = name(d, p, n);
      let file = files.get(path);
      if (
        path.startsWith("profile/") &&
        ((!file && of & 1) || (file && of & 8))
      ) {
        file = { data: new Uint8Array(), size: 0 };
        files.set(path, file);
        profile.change(path);
      }
      if (!file) return 44;
      while (fd.has(next)) next++;
      fd.set(next, {
        file,
        path,
        writing: !!(of & 8),
        append: !!(ff & 1),
        pos: ff & 1 ? file.size : 0,
      });
      put(out, next++);
      return 0;
    },
    path_filestat_get: (d, flags, p, n, out) =>
      stat(files.get(name(d, p, n)), out),
    fd_filestat_get: (d, p) => stat(fd.get(d)?.file, p),
    fd_filestat_set_size: (d, size) => resize(fd.get(d), Number(size)),
    fd_renumber(from, to) {
      if (from < 4 || !fd.has(from) || to < 1 || to === 3) return 8;
      fd.set(to, fd.get(from));
      if (from !== to) fd.delete(from);
      return 0;
    },
    fd_close: (d) => (fd.delete(d) ? 0 : 8),
    fd_read: (d, v, n, o) => io(d, v, n, o, false),
    fd_write: (d, v, n, o) => io(d, v, n, o, true),
    fd_pread: (d, v, n, a, o) => io(d, v, n, o, false, a),
    fd_pwrite: (d, v, n, a, o) => io(d, v, n, o, true, a),
    fd_seek(d, a, w, o) {
      const e = fd.get(d);
      if (!e) return 8;
      e.pos = (w === 2 ? e.file.size : w === 1 ? e.pos : 0) + Number(a);
      wide(o, e.pos);
      return 0;
    },
    fd_tell: (d, o) => {
      wide(o, fd.get(d).pos);
      return 0;
    },
    fd_sync: () => 0,
    fd_datasync: () => 0,
    path_create_directory(d, p, n) {
      const path = name(d, p, n);
      if (files.has(path)) return 20;
      if (!path.startsWith("profile/")) return 69;
      files.set(path, { dir: true });
      return 0;
    },
    // No hard links in the browser. Like the native host, let
    // bw_plat_move_new check the destination before renaming the save.
    path_link: unavailable,
    path_rename(d, p, n, d2, q, m) {
      const src = name(d, p, n),
        dst = name(d2, q, m);
      if (![src, dst].every((x) => x.startsWith("profile/"))) return 69;
      const from = files.get(src),
        to = files.get(dst);
      if (!from) return 44;
      if (src === dst) return 0;
      if (from.dir && dst.startsWith(src + "/")) return 28; // EINVAL
      const oldParent = src.slice(0, src.lastIndexOf("/")),
        newParent = dst.slice(0, dst.lastIndexOf("/"));
      if (!files.has(newParent)) return 44;
      if (!files.get(newParent).dir) return 54;

      // Campaign setup publishes a whole staged tree in one rename.
      // Check every destination before moving any of the save or mod files.
      const paths = [src];
      if (from.dir) {
        if (to && !to.dir) return 54; // ENOTDIR
        for (const key of files.keys()) {
          if (key.startsWith(dst + "/")) return 55; // ENOTEMPTY
          if (key.startsWith(src + "/")) paths.push(key);
        }
      } else if (to?.dir) return 31; // EISDIR
      for (const path of paths) {
        const target = dst + path.slice(src.length);
        files.set(target, files.get(path));
        files.delete(path);
        profile.change(path);
        profile.change(target);
      }
      for (const entry of fd.values()) {
        if (entry.path === src || (from.dir && entry.path.startsWith(src + "/"))) {
          entry.path = dst + entry.path.slice(src.length);
          delete entry.list;
        } else if (entry.path === oldParent || entry.path === newParent) {
          // fd_readdir caches full paths, including the renamed child.
          delete entry.list;
        }
      }
      return 0;
    },
    // WASI libc remove() also tries rmdir when a cache file is absent.
    path_remove_directory(d, p, n) {
      const path = name(d, p, n);
      if (!files.has(path)) return 44;
      if (!path.startsWith("profile/")) return 69;
      if (!files.get(path).dir) return 54;
      for (const key of files.keys()) if (key.startsWith(path + "/")) return 55;
      files.delete(path);
      profile.change(path);
      return 0;
    },
    path_unlink_file(d, p, n) {
      const path = name(d, p, n);
      if (!files.has(path)) return 44;
      if (!path.startsWith("profile/")) return 69;
      if (files.get(path).dir) return 31;
      files.delete(path);
      profile.change(path);
      return 0;
    },
    fd_readdir(d, p, n, cookie, out) {
      const entry = fd.get(d),
        prefix = entry.path + "/";
      entry.list ??= [...files.keys()].filter(
        (k) => k.startsWith(prefix) && !k.slice(prefix.length).includes("/"),
      );
      let used = 0;
      for (let i = Number(cookie); i < entry.list.length; i++) {
        const key = entry.list[i],
          b = enc.encode(key.slice(prefix.length));
        if (used + 24 + b.length > n) {
          used = n;
          break;
        }
        wide(p, i + 1);
        wide(p + 8, i + 1);
        put(p + 16, b.length);
        put(p + 20, files.get(key).dir ? 3 : 4);
        mem.set(b, p + 24);
        used += 24 + b.length;
        p += 24 + b.length;
      }
      put(out, used);
      return 0;
    },
    proc_exit: (code) => {
      throw Error("WASI exit " + code);
    },
  };
}

// Expose the same nonblocking byte stream as the native host. The game
// can only connect to the K5 relay, never to an arbitrary TCP address.
function relaySockets() {
  const slots = new Map();
  const limit = 2 * 1024 * 1024;
  return {
    sock_open() {
      for (let id = 0; id < 64; id++) {
        if (slots.has(id)) continue;
        slots.set(id, { chunks: [], size: 0 });
        return id;
      }
      return -1;
    },
    sock_relay(id) {
      const slot = slots.get(id);
      if (!slot || slot.ws) return -1;
      try {
        const ws = new WebSocket("wss://k5-dashboard.nikev.fr/relay");
        slot.ws = ws;
        ws.binaryType = "arraybuffer";
        ws.onmessage = ({ data }) => {
          if (!(data instanceof ArrayBuffer) || data.byteLength + slot.size > limit) {
            ws.close();
            return;
          }
          if (data.byteLength) {
            slot.chunks.push(new Uint8Array(data));
            slot.size += data.byteLength;
          }
        };
        return 1;
      } catch {
        return -1;
      }
    },
    sock_poll(id, write) {
      const slot = slots.get(id);
      if (!slot?.ws) return -1;
      const ws = slot.ws;
      if (ws.readyState === WebSocket.CONNECTING) return 0;
      if (ws.readyState !== WebSocket.OPEN) return 1;
      return Number(write ? ws.bufferedAmount < limit : slot.size > 0);
    },
    sock_error: (id) => Number(slots.get(id)?.ws?.readyState !== WebSocket.OPEN),
    sock_send(id, p, n) {
      const ws = slots.get(id)?.ws;
      if (ws?.readyState !== WebSocket.OPEN) return -1;
      if (ws.bufferedAmount >= limit) return -2;
      n = Math.min(n, 16384);
      ws.send(mem.subarray(p, p + n));
      return n;
    },
    sock_recv(id, p, n) {
      const slot = slots.get(id);
      if (!slot?.ws) return -1;
      if (!slot.size) return slot.ws.readyState === WebSocket.OPEN ? -2 : 0;
      const chunk = slot.chunks[0];
      n = Math.min(n, chunk.length);
      mem.set(chunk.subarray(0, n), p);
      if (n === chunk.length) slot.chunks.shift();
      else slot.chunks[0] = chunk.subarray(n);
      slot.size -= n;
      return n;
    },
    sock_close(id) {
      slots.get(id)?.ws?.close();
      slots.delete(id);
    },
    sock_connect: () => -1,
    sock_resolve: () => -1,
    sock_listen_loopback: () => -1,
    sock_accept: () => -1,
  };
}

// Only the document can access the clipboard. Suspend the calling game
// action until it succeeds or the browser declines the request.
let clipboardReply;
function clipboard(request) {
  if (clipboardReply) return null;
  return new Promise((resolve) => {
    clipboardReply = resolve;
    postMessage({ clipboard: request });
  });
}

// JSPI preserves the Wasm call stack. Eidos uses a separate linear stack
// per fiber, so restore its exported stack pointer before resuming.
function fibers() {
  let current = 0;
  const waiting = new Map();
  function noPicker(out, size) {
    // BW_PICK_UNAVAILABLE. The web installer handles cartridge selection.
    if (size) copy(out, "File dialog unavailable in the browser.".slice(0, size - 1));
    return 2;
  }
  function transfer(id, exit) {
    const target = waiting.get(id);
    if (!target) throw Error("Missing fiber " + id);
    waiting.delete(id);
    const previous = current,
      top = game.__stack_pointer.value;
    current = id;
    return new Promise((resolve) => {
      if (!exit) waiting.set(previous, { top, resume: resolve });
      game.__stack_pointer.value = target.top;
      queueMicrotask(target.resume);
    });
  }
  return {
    fiber_create(id, top) {
      waiting.set(id, {
        top,
        resume: () => WebAssembly.promising(game.bw_fiber_main)(id).catch(fail),
      });
    },
    fiber_switch: suspend((id) => transfer(id, false)),
    fiber_exit: suspend((id) => transfer(id, true)),
    sleep_ns: suspend((ns) => delay(Number(ns) / 1e6)),
    // Single-threaded rendering. No background workers or native crash reporter.
    heap_lock: () => {},
    heap_unlock: () => {},
    crash_folder: () => {},
    console_open: () => {},
    pick_rom: (title, out, size) => noPicker(out, size),
    pick_save: (what, title, src, name, out, size) => noPicker(out, size),
    read_ahead: () => {},
    par_workers: () => 0,
    par_run(fn, ctx, count) {
      for (let i = 0; i < count; i++) game.bw_par_task(fn, ctx, i);
    },
    job_ready: () => 0,
    job_start: () => 0,
    job_join: () => {},
    cpu_count: () => 1,
    cores: () => 1,
    crew_give: () => 0,
    // Match EIDOS_PHONE above. Avoid speculative work on the game thread.
    carried: () => 1,
    // This worker runs one game module and has no native host services.
    game_given: () => 0,
    game_next: () => 0,
    discord_available: () => 0,
    discord_set: () => {},
    discord_stop: () => {},
    speech_there: () => 0,
    speech_asked: () => 0,
    speech_open: () => 0,
    speech_say: () => {},
    speech_hush: () => {},
    // The desktop preview server requires shared memory and stdin.
    preview_start: () => -1,
    preview_take: () => -1,
    preview_say: () => {},
    preview_picture: () => {},
    pad_learn: () => 0,
    test_pad: () => -1,
    sun_data: () => -1,
    tz_offset: () => BigInt(-new Date().getTimezoneOffset() * 60),
    os_path: (kind, p, n) => {
      if (n < 15) return -1;
      copy(p, kind === 2 ? "/profile/saves" : "/profile");
      return 0;
    },
    ...relaySockets(),
    clipboard_get: suspend(async (out, size) => {
      if (!out || size < 2) return -1;
      const text = await clipboard({ read: size });
      if (!text || text.includes("\0") || enc.encode(text).length >= size)
        return -1;
      refresh();
      copy(out, text);
      return 0;
    }),
  };
}

// Check even rarely called imports before starting the game. The beta
// package check runs this same lookup against the shipped module.
function eidosImports(required) {
  const host = { ...fibers(), view: presentView };
  for (const { module, name, kind } of required) {
    if (module !== "eidos") continue;
    if (
      kind !== "function" ||
      !Object.hasOwn(host, name) ||
      (typeof host[name] !== "function" && !suspending.has(host[name]))
    )
      throw Error("Unhandled import: eidos." + name);
  }
  return host;
}

const keys = new Set(),
  tapped = new Set();
let scene = "",
  position = "",
  world = 0,
  black = 0,
  layers = [];
let pendingSize;
const width = 512,
  height = 384;
const textQueue = [],
  keyEvents = [],
  events = [];
let textMode = false,
  holdWorld = false,
  keepWorld = false,
  hide2D = false,
  threeD;
let savedWorld,
  blurAmount = 0,
  backdrop;
function presentView(
  screen,
  blank,
  base,
  over,
  name,
  hold,
  keep,
  hide,
  frame3d,
  scale,
  blur,
) {
  blurAmount = blur;
  world = screen;
  black = blank;
  layers = [base, over];
  scene = name ? str(name) : "";
  holdWorld = hold;
  keepWorld = keep;
  hide2D = hide;
  threeD = frame3d ? { p: frame3d, w: scale * 256, h: scale * 192 } : null;
}

// Optional smoke route. Feed SDL scancodes only. A map transition can
// invalidate the player pointer, so release input until it is readable again.
const right = 79,
  left = 80,
  down = 81,
  up = 82;
const route = [
  [0, 431, 4, 7],
  [right, 431, 11, 7],
  [up, 431, 11, 3],
  [left, 430, 11, 3],
  [down, 430, 11, 8],
  [left, 430, 5, 8],
  [down, 428, 44, 261],
  [down, 428, 44, 263],
  [right, 428, 48, 263],
  [down, 428, 48, 268],
];
let waypoint = -1,
  direction = 0,
  deadline = 0;
function updatePosition() {
  const cell = game.dev_walk_position();
  direction = 0;
  let zone, x, z;
  if (cell) {
    zone = Number((cell >> 32n) & 65535n);
    x = Number((cell >> 16n) & 65535n);
    z = Number(cell & 65535n);
    position = zone + " (" + x + ", " + z + ")";
  }
  if (waypoint < 0) return;
  const [key, map, tx, tz] = route[waypoint];
  if (scene === "field" && zone === map && x === tx && z === tz) {
    log("Walk reached " + position);
    deadline = performance.now() + 15000;
    if (++waypoint === route.length) waypoint = -1;
  } else if (performance.now() > deadline) {
    log(
      "Error: expected " +
        map +
        " (" +
        tx +
        ", " +
        tz +
        "), observed " +
        scene +
        " " +
        position,
    );
    waypoint = -1;
  } else if (cell && scene === "field") direction = key;
}

// Eidos canvases contain straight alpha. Scale in integer pixels before
// blending so translucent edges and the native bitmap font stay sharp.
function compose(t) {
  const pixels = new Uint8ClampedArray(width * height * 4);
  const out = new Uint32Array(pixels.buffer);
  // The field menu replaces the DS message frame. Never blend that frame
  // under the menu. Keep the last field image for pages that close the map.
  if (black || (hide2D && !threeD && !holdWorld)) out.fill(0xff000000);
  else if (holdWorld && savedWorld) out.set(savedWorld);
  else {
    if (hide2D && threeD) t = threeD;
    const src = new Uint32Array(buffer, t.p, t.w * t.h);
    for (let y = 0; y < height; y++) {
      const row = Math.floor((y * t.h) / height) * t.w;
      for (let x = 0; x < width; x++) {
        const color = src[row + Math.floor((x * t.w) / width)];
        out[y * width + x] =
          0xff000000 | (hide2D && !(color >>> 24) ? 0 : color);
      }
    }
    if (keepWorld) {
      savedWorld ??= new Uint32Array(out.length);
      savedWorld.set(out);
    }
  }
  // Match the native modal tint. Blur the world before drawing either
  // interface layer, keeping dialog text and key glyphs at full contrast.
  if (blurAmount && !black) {
    const amount = blurAmount / 16;
    backdrop ??= new OffscreenCanvas(width, height).getContext("2d", {
      willReadFrequently: true,
    });
    backdrop.putImageData(new ImageData(pixels, width, height), 0, 0);
    backdrop.filter = `blur(${(amount * height) / 90}px) brightness(${1 - amount * 0.55})`;
    backdrop.drawImage(backdrop.canvas, 0, 0);
    pixels.set(backdrop.getImageData(0, 0, width, height).data);
  }
  for (const layer of layers) {
    if (!layer || !read(layer + 12)) continue;
    const w = read(layer),
      h = read(layer + 4),
      k = read(layer + 8);
    const rgba = new Uint32Array(buffer, read(layer + 12), w * h);
    for (let y = 0; y < Math.min(height, h * k); y++) {
      const row = Math.floor(y / k) * w;
      for (let x = 0; x < Math.min(width, w * k); x++) {
        const color = rgba[row + Math.floor(x / k)],
          a = color >>> 24;
        if (!a) continue;
        const i = y * width + x;
        if (a === 255) {
          out[i] = color;
          continue;
        }
        for (let c = 0; c < 3; c++)
          pixels[i * 4 + c] =
            (((color >>> (8 * c)) & 255) * a + pixels[i * 4 + c] * (255 - a)) /
            255;
      }
    }
  }
  return pixels;
}
// SDL sends both finger events and a mouse stream for the first contact.
// Keep the press position visible for one presentation before a drag or release.
const pointers = [],
  fingers = new Set(),
  pressed = new Set();
let mouseX = -1,
  mouseY = -1,
  mouseButtons = 0;
function pollPointer(p, w, h) {
  const next = pointers[0];
  if (!next || (pressed.has(next.id) && (next.kind === 1 || next.kind === 2)))
    return 0;
  pointers.shift();
  const { kind, id, primary, button } = next;
  // A resize can land between a pointer event and the next SDL poll.
  const x = next.x < 0 ? next.x : (next.x * w) / next.width;
  const y = next.y < 0 ? next.y : (next.y * h) / next.height;
  const send = (finger, btn) =>
    game.web_pointer(p, kind, finger, id, btn, x, y, w, h);
  if (kind === 0) pressed.add(id);
  if (primary) {
    mouseX = x;
    mouseY = y;
    if (kind === 0) mouseButtons = button === 3 ? 4 : 1;
    if (kind === 2) mouseButtons = 0;
    const pad = send(0, button);
    if (kind === 0 && (button === 0 || (button === 1 && pad))) {
      fingers.add(id);
      if (button === 1) send(0, 0);
    }
    if (fingers.has(id)) pointers.unshift({ ...next, primary: false });
  } else {
    send(1, 0);
    if (kind === 2) fingers.delete(id);
  }
  return 1;
}

function sdl(report, flush, gpu) {
  const textures = new Map();
  const drawn = [];
  const keyNames = new Map();
  const names = {
    40: "Return", 41: "Escape", 42: "Backspace", 43: "Tab", 44: "Space",
    45: "-", 46: "=", 47: "[", 48: "]", 49: "\\", 51: ";", 52: "'",
    53: "`", 54: ",", 55: ".", 56: "/",
    73: "Insert", 74: "Home", 75: "PageUp", 76: "Delete", 77: "End",
    78: "PageDown", 79: "Right", 80: "Left", 81: "Down", 82: "Up",
    225: "Left Shift", 229: "Right Shift",
  };
  for (let i = 0; i < 26; i++) names[4 + i] = String.fromCharCode(65 + i);
  for (let i = 0; i < 10; i++) names[30 + i] = String((i + 1) % 10);
  const codes = new Map(Object.entries(names).map(([k, v]) => [v, Number(k)]));
  let keyboard,
    software,
    frame = 0,
    start = 0,
    last = 0,
    rate = 0,
    input = "";
  function size(handle, x, y) {
    if (x) put(x, gpu?.width ?? width);
    if (y) put(y, gpu?.height ?? height);
    return 1;
  }
  function alloc(n) {
    const p = game.__wrap_malloc(n);
    refresh();
    return p;
  }
  const present = (useGL) =>
    suspend(async () => {
      refresh();
      await flush();
      updatePosition();
      const selected = drawn[world] || drawn[0];
      const output = useGL ? gpu.frame() : { label: "Software" };
      if (!output) {
        log("WebGL context lost. Continuing with software rendering.");
        gpu = null;
      } else if (useGL || selected?.p) {
        const { bitmap, label } = output;
        const pixels = useGL ? null : compose(selected),
          w = bitmap?.width ?? width,
          h = bitmap?.height ?? height;
        if (!frame) {
          start = performance.now();
          report();
        }
        if (++frame % 60 === 0) {
          rate = Math.round(60000 / (performance.now() - start));
          start = performance.now();
        }
        postMessage(
          {
            pixels,
            bitmap,
            label,
            w,
            h,
            frame,
            rate,
            input,
            scene,
            position,
            textMode,
            walking: waypoint >= 0,
          },
          [bitmap || pixels.buffer],
        );
      }
      tapped.clear();
      pressed.clear();
      await delay(0);
      // Change the drawing buffer between frames, never during a render pass.
      if (gpu && pendingSize) {
        gpu.resize(...pendingSize);
        pendingSize = null;
      }
      return 1;
    });
  return {
    // WAMR checks the return code before creating a threaded timer.
    os_cond_init: () => -1,
    os_cond_destroy: () => -1,
    SDL_SetClipboardText: suspend(async (p) => {
      refresh();
      return (await clipboard({ write: str(p) })) ? 1 : 0;
    }),
    SDL_GetScancodeName(code) {
      const name = names[code];
      if (!name) return 0;
      if (!keyNames.has(code)) {
        const p = alloc(name.length + 1);
        copy(p, name);
        keyNames.set(code, p);
      }
      return keyNames.get(code);
    },
    SDL_GetScancodeFromName: (p) => codes.get(str(p)) ?? 0,
    SDL_StartTextInput() {
      keys.clear();
      tapped.clear();
      textMode = true;
      return 1;
    },
    SDL_StopTextInput() {
      textMode = false;
      textQueue.length = 0;
      return 1;
    },
    SDL_PushEvent(p) {
      events.push(mem.slice(p, p + 128));
      return 1;
    },
    SDL_GetMouseFocus: () => (mouseX >= 0 && mouseY >= 0 ? 1 : 0),
    SDL_GetMouseState(x, y) {
      if (x) view.setFloat32(x, mouseX, true);
      if (y) view.setFloat32(y, mouseY, true);
      return mouseButtons;
    },
    SDL_PollEvent(p) {
      if (p && pollPointer(p, gpu?.width ?? width, gpu?.height ?? height))
        return 1;
      if (events.length && p) {
        mem.set(events.shift(), p);
        return 1;
      }
      if (p && keyEvents.length) {
        const [code, down] = keyEvents.shift();
        game.web_key(p, code, down);
        return 1;
      }
      if (!textMode || !textQueue.length || !p) return 0;
      const key = textQueue.shift();
      if (key === "Enter" || key === "Backspace") {
        game.web_key(p, key === "Enter" ? 40 : 42, true);
      } else {
        mem.fill(0, p, p + 128);
        put(p, 0x303);
        put(p + 20, p + 64);
        copy(p + 64, key);
      }
      return 1;
    },
    ...audio,
    SDL_Init: () => 1,
    SDL_InitSubSystem: () => 1,
    SDL_WasInit: (flags) => flags,
    SDL_CreateWindow: () => 1,
    SDL_CreateRenderer: () => 2,
    SDL_GetWindowFlags: () => 512n,
    SDL_GetWindowSize: size,
    SDL_GetWindowSizeInPixels: size,
    SDL_GetCurrentRenderOutputSize: size,
    SDL_GetRendererName() {
      software ??= alloc(16);
      copy(software, "software");
      return software;
    },
    SDL_GetTicks: () => now() / 1000000n,
    SDL_GetCurrentThreadID: () => 1n,
    SDL_GetPerformanceCounter: now,
    SDL_GetPerformanceFrequency: () => 1000000000n,
    SDL_Delay: suspend(delay),
    SDL_SetAtomicInt(p, v) {
      const old = read(p);
      put(p, v);
      return old;
    },
    SDL_GetAtomicInt: read,
    SDL_GetKeyboardState(n) {
      keyboard ??= alloc(512);
      mem.fill(0, keyboard, keyboard + 512);
      for (const k of [...keys, ...tapped]) mem[keyboard + k] = 1;
      input = [...new Set([...keys, ...tapped])].join(",");
      if (direction) mem[keyboard + direction] = 1;
      if (n) put(n, 512);
      return keyboard;
    },
    SDL_CreateTexture(r, fmt, access, w, h) {
      const t = { w, h };
      const id = ++last;
      textures.set(id, t);
      return id;
    },
    SDL_DestroyTexture: (id) => textures.delete(id),
    SDL_UpdateTexture(id, rect, p, pitch) {
      const t = textures.get(id);
      if (rect || pitch !== 4 * t.w) throw Error("Unsupported partial texture");
      t.p = p;
      return 1;
    },
    SDL_RenderClear() {
      drawn.length = 0;
      return 1;
    },
    SDL_RenderTexture(r, id) {
      drawn.push(textures.get(id));
      return 1;
    },
    SDL_RenderPresent: present(false),
    webgl_lost: () => gpu === null,
    EidosDisplayPoll: () => 0,
    EidosDisplayBegin: () => 0,
    EidosDisplayEnd: () => 0,
    ...(gpu
      ? { ...gpu.api, SDL_GL_SwapWindow: present(true) }
      : { SDL_GL_CreateContext: () => 0 }),
  };
}

function fail(e) {
  postMessage({ fatal: String(e) });
  if (e.stack) log(e.stack);
  close();
}
async function boot(query) {
  if (!WebAssembly.Suspending || !WebAssembly.promising)
    throw Error("This browser lacks WebAssembly JSPI. Eidos cannot start.");
  const packaged = location.pathname === "/play/worker.js";
  const [index, ids, mods, version, mounts] = await (
    await fetch(packaged ? "files.json" : "/index")
  ).json();
  if (version) importScripts("library.js");
  const local = version ? await mountLibrary(version, mounts) : [];
  if (packaged) {
    // Preload the mod in one request instead of issuing synchronous reads over the network.
    const response = await fetch("mods.bin");
    if (!response.ok) throw Error("Missing K5 package");
    const stream = response.body.pipeThrough(new DecompressionStream("gzip"));
    const data = new Uint8Array(await new Response(stream).arrayBuffer());
    let offset = 0;
    for (const path of ids) {
      const size = index[path];
      local.set(path, { size, data: data.subarray(offset, offset + size) });
      offset += size;
    }
    if (offset !== data.length) throw Error("Invalid K5 package");
  }
  const args = [
    "eidos",
    "--window",
    "--windowed",
    "--layout",
    "one",
    "--profile-dir",
    "/profile",
    "--data-root",
    "/extract/data",
  ];
  const options = new URLSearchParams(query);
  if (!options.has("base")) args.push("--mod", mods.join(";"));
  log(args.join(" "));
  const module = await WebAssembly.compileStreaming(fetch("game.wasm"));
  const campaign = options.has("base") ? "black" : "kanto";
  const test = options.get("test");
  const prefix = test === null ? "" : test ? `test-${test}-` : "test-";
  const profile = await openProfile(prefix + campaign);
  const pallet = options.has("pallet") && !options.has("base");
  if (pallet && !profile.saved) {
    waypoint = 0;
    deadline = performance.now() + 240000;
  }
  const gpu = options.has("software")
    ? null
    : webGL(module, new OffscreenCanvas(768, 576), options.has("glcheck"));
  const { report, flush, ...system } = wasi(
    index,
    ids,
    args,
    pallet || options.has("walkthrough"),
    profile,
    gpu,
    local,
  );
  log(gpu ? "WebGL 2 ready" : "Using software renderer");
  const required = WebAssembly.Module.imports(module);
  const host = {
    wasi_snapshot_preview1: system,
    env: sdl(report, flush, gpu),
    eidos: eidosImports(required),
  };
  const imports = {},
    seen = new Set();
  for (const { module: m, name: n } of required) {
    const fn = host[m]?.[n];
    imports[m] ??= {};
    if (suspending.has(fn)) imports[m][n] = fn;
    else
      imports[m][n] = (...a) => {
        refresh();
        if (fn) return fn(...a);
        if (m !== "env" || !n.startsWith("SDL_"))
          throw Error("Unhandled import: " + m + "." + n);
        if (!seen.has(n)) {
          seen.add(n);
          log("Stub: " + m + "." + n);
        }
        return 0;
      };
  }
  game = (await WebAssembly.instantiate(module, imports)).exports;
  refresh();
  log("WASM ready · " + buffer.byteLength / 1048576 + " MiB");
  await WebAssembly.promising(game._start)();
  log("Engine returned");
}
onmessage = ({ data }) => {
  if (typeof data === "string") boot(data).catch(fail);
  else if (data.size) pendingSize = data.size;
  else if ("playing" in data) playing = data.playing;
  else if ("clipboardResult" in data) {
    clipboardReply?.(data.clipboardResult);
    clipboardReply = null;
  } else if (data.pointer) {
    const p = data.pointer;
    if (waypoint >= 0) {
      if (p.kind !== 0 || !position) return;
      waypoint = -1;
      direction = 0;
    }
    const last = pointers.at(-1);
    if (p.kind === 1 && last?.kind === 1 && last.id === p.id) pointers.pop();
    pointers.push(p);
  } else if (waypoint >= 0) return;
  else if (data.text) {
    if (textMode) textQueue.push(data.text);
  } else if (!data[0]) {
    keys.clear();
    tapped.clear();
    keyEvents.length = 0;
  } else {
    const [code, down] = data;
    if (keys.has(code) === down) return;
    keyEvents.push(data);
    if (down) {
      keys.add(code);
      tapped.add(code);
    } else keys.delete(code);
  }
};
