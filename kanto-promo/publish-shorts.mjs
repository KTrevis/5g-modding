import { studio, url } from "./studio.mjs";
import {
  queue,
  verify,
  upload,
  details,
  schedule,
  confirm,
  finish,
} from "./queue.mjs";
import { existsSync, readFileSync } from "node:fs";
import assert from "node:assert/strict";
const { p, b } = await studio();
try {
  p.setDefaultTimeout(12000);
  const d = p.locator("[role=dialog]:visible").last();
  for (const item of queue) {
    if (existsSync(item.record)) {
      const record = JSON.parse(readFileSync(item.record));
      if (
        record.status === "confirmed" &&
        record.title === item.title &&
        record.date === item.date
      )
        continue;
      throw Error("Vérifier le brouillon existant : " + item.title);
    }
    assert.equal(await d.count(), 0);
    if (p.url() !== url)
      await p
        .getByRole("menuitem", { name: "Tableau de bord", exact: true })
        .click();
    await verify(p);
    await upload(p, item);
    await details(d, item);
    await schedule(p, d, item);
    await confirm(p, d, item);
    await finish(p, item);
    await d.waitFor({ state: "hidden" });
  }
} finally {
  await b.close();
}
