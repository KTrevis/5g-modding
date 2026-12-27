// Envoie, programme et liste les vidéos et Shorts de la chaîne. Voir
// ../.agents/skills/youtube-upload/SKILL.md
//   node youtube.mjs list
//   node youtube.mjs upload manifeste.json [--dry-run]
//   node youtube.mjs reschedule dates.json [--dry-run]
import assert from "node:assert/strict";
import { accessSync, existsSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { attachThumbnail, thumbnailPath } from "./youtube-thumbnail.mjs";
import { lock, studio, url, verify } from "./studio.mjs";

const zone = "Europe/Paris";
const check =
  "node youtube.mjs upload|reschedule|thumbnails fichier.json [--dry-run]";
// Libellés de Studio : état dans la liste et bouton final.
const modes = {
  private: { radio: "Privée", state: "Privée", button: "Enregistrer" },
  unlisted: {
    radio: "Non répertoriée",
    state: "Non répertoriée",
    button: "Enregistrer",
  },
  public: { radio: "Publique", state: "Publique", button: "Publier" },
  scheduled: { state: "Programmée", button: "Programmer" },
};
const french = (date, month) =>
  new Date(date).toLocaleDateString("fr-FR", {
    timeZone: zone,
    day: "numeric",
    month,
    year: "numeric",
  });

// Manifeste : un objet ou un tableau {file, title, description} avec soit
// "date" (programmation), soit "visibility" : private, unlisted ou public. La
// date porte le décalage de Paris, par exemple 2027-01-11T17:45+01:00.
// "replaces" : id de l'ancienne version, qui peut porter le même titre.
function load(path) {
  const items = [JSON.parse(readFileSync(path))].flat();
  return items.map((item) => {
    const { title, description, date, visibility, replaces } = item;
    const file = resolve(dirname(path), item.file);
    accessSync(file);
    assert(title && title.length <= 100, "Titre absent ou trop long");
    assert(description.length <= 5000, "Description trop longue");
    for (const text of ["discord.gg/JbwcPaezHH", "Project Holon"])
      assert(description.includes(text), "Description sans " + text);
    assert(
      !/2027/.test(title + description),
      "Aucune année de sortie dans les vidéos : retirer 2027",
    );
    assert(
      date
        ? !visibility
        : ["private", "unlisted", "public"].includes(visibility),
      'Indiquer "date" ou "visibility" (private, unlisted, public)',
    );
    const record = file + ".youtube.json";
    const status =
      existsSync(record) && JSON.parse(readFileSync(record)).status;
    const base = {
      file,
      thumbnail:
        status === "confirmed"
          ? undefined
          : thumbnailPath(path, file, item.thumbnail),
      title,
      description,
      replaces,
      mode: date ? "scheduled" : visibility,
      record,
    };
    // Une reprise peut avoir lieu après la date de publication.
    if (status === "thumbnail_pending" || status === "confirmed")
      return { ...base, date };
    return date ? { ...base, ...slot(date) } : base;
  });
}

function slot(date) {
  const [, clock, offset] =
    date.match(/^\d{4}-\d\d-\d\dT(\d\d:\d\d)(?::00)?([+-]\d\d:\d\d)$/) ?? [];
  assert(clock, "Date attendue : AAAA-MM-JJTHH:MM+01:00");
  assert(Date.parse(date) > Date.now(), "Date passée : " + date);
  const local = new Intl.DateTimeFormat("fr-FR", {
    timeZone: zone,
    hour: "2-digit",
    minute: "2-digit",
  }).format(new Date(date));
  assert.equal(local, clock, "Décalage " + offset + " faux pour Paris");
  return { date, clock, gmt: "GMT" + offset.replace(":", "") };
}

// Déplace des vidéos déjà programmées : tableau de {id, date}.
function moves(path) {
  return [JSON.parse(readFileSync(path))]
    .flat()
    .map(({ id, date }) => ({ id, ...slot(date) }));
}

async function list(p) {
  const rows = [];
  for (const [type, tab] of [
    ["short", "Shorts"],
    ["video", "Vidéos"],
  ]) {
    await home(p);
    await p.getByRole("menuitem", { name: "Contenus", exact: true }).click();
    await p.getByRole("tab", { name: tab, exact: true }).click();
    await p.waitForURL(
      new RegExp("/videos/" + (type === "short" ? "short" : "upload")),
    );
    // Un onglet vide n'a aucun lien.
    await p
      .locator('a[href^="/video/"]')
      .first()
      .waitFor({ timeout: 10000 })
      .catch(() => {});
    for (const row of await p.getByRole("row").all()) {
      const link = row.locator('a[href^="/video/"]:visible').first();
      if (!(await link.count())) continue;
      const lines = (await row.innerText()).split("\n").map((l) => l.trim());
      const text = lines.join(" ").replace(/\s+/g, " ");
      rows.push({
        type,
        id: (await link.getAttribute("href")).split("/")[2],
        // La première ligne est la durée.
        title: lines.filter(Boolean)[1],
        visibility: text.match(
          /(Programmée|Publique|Privée|Non répertoriée|Brouillon)/g,
        )?.[0],
        date: text.match(/\d{1,2} [a-zéû]+\.? \d{4}/g)?.at(-1),
      });
    }
  }
  return rows;
}

// Studio ne charge qu'une page de chaque liste (30 lignes).
async function home(p) {
  if (p.url().split(/[?#]/)[0].replace(/\/$/, "") !== url) await p.goto(url);
  await verify(p);
}

async function upload(p, d, item) {
  await home(p);
  await p
    .getByRole("button", { name: /^(Importer des vidéos|Upload videos)$/i })
    .first()
    .click();
  await p
    .getByText("Sélectionner des fichiers", { exact: true })
    .first()
    .waitFor();
  // Journal écrit avant l'envoi : une reprise ne renvoie jamais le fichier.
  writeFileSync(
    item.record,
    JSON.stringify({ status: "started", title: item.title }),
    { flag: "wx" },
  );
  // Playwright refuse plus de 50 Mo via CDP. Chrome tourne sur ce Mac : lui
  // donner le chemin local.
  await p.locator("input[type=file]").evaluate((e) => (window.kantoFile = e));
  const cdp = await p.context().newCDPSession(p);
  const { result } = await cdp.send("Runtime.evaluate", {
    expression: "window.kantoFile",
  });
  await cdp.send("DOM.setFileInputFiles", {
    files: [item.file],
    objectId: result.objectId,
  });
  await cdp.detach();
  await d
    .getByText(item.file.split("/").pop(), { exact: true })
    .first()
    .waitFor({ timeout: 60000 });
}

async function details(d, item) {
  const boxes = d.locator("[contenteditable=true]:visible");
  assert.equal(await boxes.count(), 2);
  await boxes.first().fill(item.title);
  await boxes.last().fill(item.description);
  await d.getByRole("radio", { name: /^Non, elle/ }).click();
  assert.equal(await boxes.first().innerText(), item.title);
  assert((await boxes.last().innerText()).includes("discord.gg/JbwcPaezHH"));
  await d.getByRole("tab", { name: "Visibilité" }).click();
}

async function pick(p, d, item) {
  const label = french(item.date, "short");
  await d
    .getByRole("button", {
      name: /^\d{1,2} (janv|févr|mars|avr|mai|juin|juil|août|sept|oct|nov|déc)/,
    })
    .last()
    .click();
  const date = p.getByRole("textbox", { name: "Saisir une date" });
  await date.fill(label);
  await date.press("Enter");
  await date.waitFor({ state: "hidden" });
  await d.getByRole("button", { name: label }).last().waitFor();
  const time = d.locator("input:visible");
  await time.fill(item.clock);
  await time.press("Enter");
}

async function schedule(p, d, item) {
  await d.getByRole("button", { name: "Click to expand" }).click();
  await pick(p, d, item);
  await d.getByText("Programmer comme publique", { exact: true }).click();
}

async function reschedule(p, item) {
  await home(p);
  await p.getByRole("menuitem", { name: "Contenus", exact: true }).click();
  await p
    .getByRole("tab", {
      name: item.type === "short" ? "Shorts" : "Vidéos",
      exact: true,
    })
    .click();
  const row = p
    .getByRole("row")
    .filter({ has: p.locator('a[href="/video/' + item.id + '/edit"]') });
  const popup = p.getByRole("dialog", {
    name: /Sélectionnez les paramètres de confidentialité/,
  });
  const open = async () => {
    const cell = row.getByRole("cell", { name: "Programmée", exact: true });
    await cell.hover();
    await cell.getByRole("button").click();
    await popup.getByRole("textbox").waitFor();
  };
  await open();
  await pick(p, popup, item);
  // Recharger avant la réponse de Studio annulerait l'enregistrement.
  const [saved] = await Promise.all([
    p.waitForResponse((r) => r.url().includes("/metadata_update"), {
      timeout: 60000,
    }),
    popup.getByRole("button", { name: "Programmer", exact: true }).click(),
  ]);
  assert(saved.ok(), "Enregistrement refusé : " + saved.status());
  await popup.waitFor({ state: "hidden" });
  await row
    .filter({ hasText: french(item.date, "short") })
    .waitFor({ timeout: 60000 });
  // Relit la programmation enregistrée, heure comprise.
  await p.reload();
  await open();
  assert.equal(await popup.getByRole("textbox").inputValue(), item.clock);
  await popup
    .getByRole("button", { name: french(item.date, "short") })
    .last()
    .waitFor();
  await popup.getByRole("button", { name: "Annuler" }).click();
  await popup.waitFor({ state: "hidden" });
}

async function confirm(p, d, item) {
  await verify(p);
  // Attend aussi la fin de l'envoi, long pour une grande vidéo.
  await d
    .getByText(/Vérifications terminées. Aucun problème détecté/)
    .first()
    .waitFor({ timeout: 3600000 });
  const view = await d.ariaSnapshot();
  const expected = [item.title];
  if (item.mode === "scheduled")
    expected.push(
      french(item.date, "short"),
      "textbox: " + item.clock,
      item.gmt,
      "Programmer comme publique",
    );
  for (const text of expected)
    assert(view.includes(text), "Fenêtre sans " + text);
  const [link, id] =
    view.match(/https:\/\/(?:youtube\.com\/shorts\/|youtu\.be\/)([\w-]{11})/) ??
    [];
  assert(id, "Lien de la vidéo introuvable");
  const record = { title: item.title, date: item.date, mode: item.mode, link };
  writeFileSync(item.record, JSON.stringify({ ...record, status: "pending" }));
  const { button } = modes[item.mode];
  await d.getByRole("button", { name: button, exact: true }).click();
  await p.waitForTimeout(5000);
  await p.reload();
  return { id, record };
}

const [command, manifest, flag] = process.argv.slice(2);
assert(
  command === "list" ||
    (["upload", "reschedule", "thumbnails"].includes(command) && manifest),
  "node youtube.mjs list | " + check,
);
assert(!flag || flag === "--dry-run", check);
const items = command === "upload" ? load(manifest) : [];
const changes = command === "reschedule" ? moves(manifest) : [];
const unlock = lock();
const { p, b } = await studio();
let done = false;
try {
  p.setDefaultTimeout(20000);
  const d = p.locator("[role=dialog]:visible").last();
  await p.waitForLoadState("domcontentloaded");
  await home(p);
  assert.equal(await d.count(), 0, "Fermer la fenêtre ouverte dans Studio");
  const rows = await list(p);
  if (command === "list") console.table(rows);
  if (command === "thumbnails") {
    const targets = JSON.parse(readFileSync(manifest)).map(
      ({ id, title, thumbnail }) => {
        const row = rows.find(
          (r) =>
            r.id === id && r.type === "short" && r.visibility === "Programmée",
        );
        assert(
          row && row.title === title && id !== "YSlUhNcurwo",
          "Short non programmé ou titre différent : " + id,
        );
        assert(thumbnail, "PNG obligatoire");
        return {
          id,
          title,
          link: "https://youtube.com/shorts/" + id,
          thumbnail: thumbnailPath(manifest, "", thumbnail),
          record: resolve(dirname(manifest), id + ".thumbnail.json"),
        };
      },
    );
    for (const target of targets) {
      if (!flag && existsSync(target.record)) {
        console.log("Déjà traité", target.id);
        continue;
      }
      await attachThumbnail(p, target, target, rows, Boolean(flag));
    }
  }
  for (const change of changes) {
    const row = rows.find((r) => r.id === change.id);
    assert(
      row?.visibility === "Programmée",
      "Vidéo non programmée : " + change.id,
    );
    const label = french(change.date, "short");
    const taken = rows.find(
      (r) =>
        r.visibility === "Programmée" &&
        r.date === label &&
        !changes.some((c) => c.id === r.id),
    );
    assert(!taken, "Jour déjà pris par : " + taken?.title);
    if (row.date === label) {
      // Studio refuse d'enregistrer une date inchangée.
      console.log("Déjà au", label, ":", row.title);
      continue;
    }
    const when = row.date + " -> " + label + " " + change.clock;
    if (flag) console.log("Prêt :", row.title, "|", when);
    else {
      await reschedule(p, { ...change, type: row.type });
      console.log("Déplacé :", row.title, "|", when);
    }
  }
  for (const item of items) {
    const label = item.date && french(item.date, "short");
    if (existsSync(item.record)) {
      const record = JSON.parse(readFileSync(item.record));
      if (record.status === "thumbnail_pending") {
        assert(
          record.title === item.title &&
            record.date === item.date &&
            record.mode === item.mode,
          "Manifeste différent du journal : " + item.record,
        );
        if (flag)
          console.log("Miniature à reprendre", record.link, item.thumbnail);
        else await attachThumbnail(p, item, record, rows);
        continue;
      }
      assert(
        record.status === "confirmed" && record.date === item.date,
        "Vérifier le brouillon dans Studio puis " + item.record,
      );
      console.log("Déjà envoyé", record.link);
      continue;
    }
    assert(
      !rows.some((r) => r.title === item.title && r.id !== item.replaces),
      "Titre déjà présent sur la chaîne : " + item.title,
    );
    const taken =
      label &&
      rows.find((r) => r.visibility === "Programmée" && r.date === label);
    assert(!taken, "Jour déjà pris par : " + taken?.title);
    const when = label ? label + " " + item.clock : item.mode;
    if (flag) {
      console.log(
        "Prêt :",
        item.title,
        "|",
        when,
        "|",
        item.file,
        "|",
        item.thumbnail,
      );
      continue;
    }
    await upload(p, d, item);
    await details(d, item);
    if (item.mode === "scheduled") await schedule(p, d, item);
    else
      await d
        .getByRole("radio", { name: modes[item.mode].radio, exact: true })
        .click();
    const { id, record } = await confirm(p, d, item);
    const updated = await list(p);
    const row = updated.find((r) => r.id === id);
    assert(
      row?.visibility === modes[item.mode].state &&
        (!label || row.date === label),
      "Vidéo absente de la liste : " + JSON.stringify(row),
    );
    const pending = {
      ...record,
      id,
      thumbnail: item.thumbnail,
      status: "thumbnail_pending",
    };
    writeFileSync(item.record, JSON.stringify(pending));
    await attachThumbnail(p, item, pending, updated);
    console.log("Envoyé", record.link, "|", when);
  }
  done = true;
} finally {
  // Après un échec, la fenêtre reste ouverte pour inspecter le brouillon.
  if (done)
    await b
      .newBrowserCDPSession()
      .then((c) => c.send("Browser.close"))
      .catch(() => {});
  await b.close();
  unlock();
}
