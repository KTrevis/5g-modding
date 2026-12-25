import { studio } from "./studio.mjs";
import { queue, verify, label } from "./queue.mjs";
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";
const { p, b } = await studio();
try {
  await verify(p);
  p.setDefaultTimeout(10000);
  await p.reload();
  await verify(p);
  const row = (id) =>
    p
      .getByRole("row")
      .filter({ has: p.locator('a[href="/video/' + id + '/edit"]') });
  const read = (f) => JSON.parse(readFileSync(f));
  const idOf = (f) => read(f).link.split("/").pop();
  await row("YSlUhNcurwo")
    .getByRole("cell", { name: "Publique", exact: true })
    .waitFor();
  for (const item of queue) {
    const file = item.record
      .replace("/shorts/", "/discord/")
      .replace(".mp4", "-Discord.mp4");
    const orig = row(idOf(item.record)),
      next = row(idOf(file));
    await orig.getByRole("cell", { name: "Privée", exact: true }).waitFor();
    const text = (await next.innerText()).replace(/\s+/g, " ");
    assert(
      text.includes(item.title) &&
        text.includes(label(item)) &&
        text.includes("JbwcPaezHH") &&
        text.includes("Project Holon"),
      text,
    );
    const cell = next.getByRole("cell", { name: "Programmée", exact: true });
    await cell.hover();
    await cell.getByRole("button").click();
    const popup = p.getByRole("dialog", {
      name: /Sélectionnez les paramètres de confidentialité/,
    });
    await popup
      .getByRole("button", { name: label(item) })
      .last()
      .waitFor();
    assert.equal(await popup.getByRole("textbox").inputValue(), "17:45");
    await popup.getByRole("button", { name: "Annuler" }).click();
    await popup.waitFor({ state: "hidden" });
    console.log(
      idOf(file),
      label(item),
      "17:45 OK",
      idOf(item.record),
      "private",
    );
  }
  assert.equal(
    await p.getByRole("cell", { name: "Programmée", exact: true }).count(),
    5,
  );
  console.log("5 scheduled, original public");
} finally {
  await b.close();
}
