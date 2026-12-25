import { parse } from "csv-parse/sync";
import { readFileSync, accessSync, writeFileSync, existsSync } from "node:fs";
import { resolve } from "node:path";
import { verify } from "./studio.mjs";
export { verify };
import assert from "node:assert/strict";
const dir = resolve("out/shorts");
const rows = parse(readFileSync(dir + "/planning.csv"), {
  bom: true,
  from_line: 2,
});
const names = ["Run", "Shiny", "Starter", "Gyms", "Arcade", "League"];
assert.equal(rows.length, names.length);
export const queue = rows
  .map(([file, date, title, description], i) => {
    assert.equal(file, names[i] + ".mp4");
    assert.equal(
      Date.parse(date),
      Date.parse("2026-12-24T17:45+01:00") + i * 259200000,
    );
    assert(
      description.includes("watch?v=_AeBc94_r1w") &&
        description.includes("Project Holon"),
    );
    assert(title.length <= 100 && description.length <= 5000);
    accessSync(dir + "/" + file);
    return {
      file: dir + "/" + file,
      date,
      title,
      description,
      record: dir + "/" + file + ".json",
    };
  })
  .slice(1);
export async function upload(p, item) {
  await verify(p);
  assert(!existsSync(item.record), "Déjà commencé");
  assert(Date.parse(item.date) > Date.now());
  await p
    .getByRole("button", { name: /^(Importer des vidéos|Upload videos)$/i })
    .first()
    .click();
  await p
    .getByText("Sélectionner des fichiers", { exact: true })
    .first()
    .waitFor();
  writeFileSync(
    item.record,
    JSON.stringify({ status: "started", title: item.title }),
    { flag: "wx" },
  );
  await p.locator("input[type=file]").setInputFiles(item.file);
}
export async function details(d, item) {
  await d
    .getByText(item.file.split("/").pop(), { exact: true })
    .first()
    .waitFor({ timeout: 20000 });
  const boxes = d.locator("[contenteditable=true]:visible");
  assert.equal(await boxes.count(), 2);
  await boxes.first().fill(item.title);
  await boxes.last().fill(item.description);
  await d.getByRole("radio", { name: /^Non, elle/ }).click();
  assert.equal(await boxes.first().innerText(), item.title);
  assert((await boxes.last().innerText()).includes("discord.gg/JbwcPaezHH"));
  await d.getByRole("tab", { name: "Visibilité" }).click();
}
export const label = (item) =>
  new Date(item.date).toLocaleDateString("fr-FR", {
    timeZone: "Europe/Paris",
    day: "numeric",
    month: "short",
    year: "numeric",
  });
export async function schedule(p, d, item, opened = false) {
  if (!opened) {
    await d.getByRole("button", { name: "Click to expand" }).click();
    await d
      .getByRole("button", { name: /^\d+ (déc|janv)/ })
      .last()
      .click();
  }
  const date = p.getByRole("textbox", { name: "Saisir une date" });
  await date.fill(label(item));
  await date.press("Enter");
  await date.waitFor({ state: "hidden" });
  await d
    .getByRole("button", { name: label(item) })
    .last()
    .waitFor();
  const time = d.locator("input:visible");
  await time.fill(item.date.slice(11, 16));
  await time.press("Enter");
  await d.getByText("Programmer comme publique", { exact: true }).click();
}
export async function confirm(p, d, item) {
  await verify(p);
  await d
    .getByText(/Vérifications terminées. Aucun problème détecté/)
    .first()
    .waitFor({ timeout: 480000 });
  const view = await d.ariaSnapshot();
  for (const t of [
    item.title,
    label(item),
    "textbox: 17:45",
    "GMT+0100",
    "Programmer comme publique",
  ])
    assert(view.includes(t), t);
  const link = view.match(/https:\/\/youtube.com\/shorts\/[\w-]{11}/)?.[0];
  assert(link && !link.endsWith("YSlUhNcurwo"));
  const record = {
    title: item.title,
    date: item.date,
    link,
    status: "pending",
  };
  writeFileSync(item.record, JSON.stringify(record));
  console.log(record);
  await d.getByRole("button", { name: "Programmer", exact: true }).click();
}
export async function finish(p, item) {
  const rec = JSON.parse(readFileSync(item.record));
  const expected = new Date(item.date).toLocaleDateString("fr-FR", {
    dateStyle: "long",
    timeZone: "Europe/Paris",
  });
  const modal = p
    .getByRole("dialog")
    .filter({ hasText: "Vidéo programmée" })
    .last();
  await modal.waitFor({ timeout: 15000 });
  const text = (await modal.innerText()).replace(/\s+/g, " ");
  assert(
    text.includes(expected) &&
      text.includes("17:45") &&
      text.includes(item.title) &&
      text.includes(rec.link),
    text,
  );
  writeFileSync(item.record, JSON.stringify({ ...rec, status: "confirmed" }));
  await modal
    .getByRole("button", { name: "Fermer", exact: true })
    .last()
    .click();
  await modal.waitFor({ state: "hidden" });
}
