// The ROM library has a separate lifetime from the player's saves.
async function openLibrary() {
  const request = indexedDB.open("k5-cartridges", 1);
  request.onupgradeneeded = () => request.result.createObjectStore("files");
  return new Promise((resolve, reject) => {
    request.onsuccess = () => resolve(request.result);
    request.onerror = () => reject(request.error);
  });
}

function readLibrary(db, ...keys) {
  const store = db.transaction("files").objectStore("files");
  return Promise.all(
    keys.map(
      (key) =>
        new Promise((resolve, reject) => {
          const req = store.get(key);
          req.onsuccess = () => resolve(req.result);
          req.onerror = () => reject(req.error);
        }),
    ),
  );
}

async function mountLibrary(version) {
  const db = await openLibrary();
  try {
    const [state, black, assets] = await readLibrary(
      db,
      "state",
      "black",
      "assets",
    );
    if (state?.version !== version || !black || !assets)
      throw Error("Game files are missing. Reload Play to finish importing.");
    const files = new Map();
    function mount(path, blob) {
      files.set(path, { blob, size: blob.size });
      while (path.includes("/")) {
        path = path.slice(0, path.lastIndexOf("/"));
        if (files.has(path)) break;
        files.set(path, { dir: true });
      }
    }
    for (const [name, blob] of black) mount("extract/" + name, blob);
    for (const [name, blob] of assets)
      mount(
        (name === "kanto.followers" ? "mods/followers/" : "mods/kanto/") + name,
        blob,
      );
    return files;
  } finally {
    db.close();
  }
}
