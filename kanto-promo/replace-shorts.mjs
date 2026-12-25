import { studio, url } from "./studio.mjs";
import {
  queue,
  verify,
  upload,
  details,
  schedule,
  confirm,
  finish,
  label,
} from "./queue.mjs";
import { readFileSync, existsSync } from "node:fs";
import assert from "node:assert/strict";
const { p, b } = await studio();
p.setDefaultTimeout(15000);
const dialog = p.locator("[role=dialog]:visible").last();
const row = (id) =>
  p
    .getByRole("row")
    .filter({ has: p.locator('a[href="/video/' + id + '/edit"]') });
const read = (f) => JSON.parse(readFileSync(f));
const idOf = (f) => read(f).link.split("/").pop();
async function list() {
  await verify(p);
  await p.getByRole("menuitem", { name: "Contenus", exact: true }).click();
  await p.getByRole("tab", { name: "Shorts", exact: true }).click();
  await row("YSlUhNcurwo")
    .getByRole("cell", { name: "Publique", exact: true })
    .waitFor();
}
try {
  await verify(p);
  assert.equal(await dialog.count(), 0);
  for (const old of queue) {
    const file = old.file
      .replace("/shorts/", "/discord/")
      .replace(".mp4", "-Discord.mp4");
    const item = { ...old, file, record: file + ".json" };
    const id = idOf(old.record);
    assert(id !== "YSlUhNcurwo" && read(old.record).title === old.title);
    await list();
    const orig = row(id);
    const info = await orig.innerText();
    assert(info.includes(old.title));
    if (!existsSync(item.record)) {
      assert(info.includes("Programmée") && info.includes(label(old)), info);
      await p
        .getByRole("menuitem", { name: "Tableau de bord", exact: true })
        .click();
      await upload(p, item);
      await details(dialog, item);
      await schedule(p, dialog, item);
      await confirm(p, dialog, item);
      await finish(p, item);
      await dialog.waitFor({ state: "hidden" });
      await list();
    }
    const rec = read(item.record);
    assert(
      rec.status === "confirmed" &&
        rec.date === old.date &&
        rec.title === old.title,
    );
    const replacement = row(idOf(item.record));
    const check = await replacement.innerText();
    assert(
      check.includes("Programmée") &&
        check.includes(label(old)) &&
        check.includes(old.title) &&
        id !== idOf(item.record),
      check,
    );
    console.log("Confirmed", rec.link);
    if ((await orig.innerText()).includes("Privée")) continue;
    const cell = orig.getByRole("cell", { name: "Programmée", exact: true });
    await cell.hover();
    await cell.getByRole("button").click();
    const popup = p.getByRole("dialog", {
      name: /Sélectionnez les paramètres de confidentialité/,
    });
    await popup
      .getByRole("button", { name: label(old) })
      .last()
      .waitFor();
    assert.equal(await popup.getByRole("textbox").inputValue(), "17:45");
    await popup.getByRole("button", { name: "Click to expand" }).click();
    const priv = popup.getByRole("radio", { name: "Privée", exact: true });
    if (!(await priv.isChecked())) await priv.click();
    assert(await priv.isChecked());
    await popup
      .getByRole("button", { name: "Enregistrer", exact: true })
      .click();
    await popup.waitFor({ state: "hidden" });
    await orig.getByRole("cell", { name: "Privée", exact: true }).waitFor();
    console.log("Private", id);
  }
} finally {
  await b.close();
}
