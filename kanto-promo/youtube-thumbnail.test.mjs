import test from "node:test";
import assert from "node:assert/strict";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { chromium } from "playwright";
import { PNG } from "pngjs";
import { attachThumbnail, thumbnailPath } from "./youtube-thumbnail.mjs";

test("Miniature et reprise dans une simulation locale de Studio", async (t) => {
  const dir = mkdtempSync(join(tmpdir(), "youtube-test-"));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const manifest = join(dir, "youtube.json");
  const file = join(dir, "test.mp4");
  const thumbnail = join(dir, "test-thumbnail.png");
  assert.throws(() => thumbnailPath(manifest, file), /ENOENT/);
  writeFileSync(thumbnail, "invalide");
  assert.throws(() => thumbnailPath(manifest, file));
  writeFileSync(
    thumbnail,
    PNG.sync.write(new PNG({ width: 640, height: 360 })),
  );
  assert.equal(thumbnailPath(manifest, file), thumbnail);
  assert.equal(
    thumbnailPath(manifest, "other.mp4", "test-thumbnail.png"),
    thumbnail,
  );
  const browser = await chromium.launch({ channel: "chrome" });
  t.after(() => browser.close());
  const p = await browser.newPage();
  p.setDefaultTimeout(3000);
  const id = "test1234567",
    title = "Test";
  const item = { record: file + ".youtube.json", thumbnail, title };
  const record = {
    id,
    title,
    link: "https://youtu.be/" + id,
    thumbnail,
    status: "thumbnail_pending",
  };
  writeFileSync(item.record, JSON.stringify(record));
  let refuse = true;
  await p.route("**/*", (route) => {
    if (route.request().url().endsWith("/metadata_update"))
      return route.fulfill({ json: refuse ? { error: true } : {} });
    return route.fulfill({
      contentType: "text/html",
      body: `
      <button disabled id="save">Enregistrer</button>
      <input id="thumbnail" type=file hidden accept="image/png" onchange="save.disabled=false">
      <script>save.onclick=async()=>{
        await fetch('/metadata_update',{method:'POST',body:'${id}'});
        save.disabled=true;
      }</script>`,
    });
  });
  const attach = () => attachThumbnail(p, item, record, [{ id, title }]);
  await assert.rejects(attach(), /Échec/);
  assert.equal(
    JSON.parse(readFileSync(item.record)).status,
    "thumbnail_pending",
  );
  refuse = false;
  await attach();
  assert.equal(
    await p.locator("input").evaluate((e) => e.files[0].name),
    "test-thumbnail.png",
  );
  assert.equal(JSON.parse(readFileSync(item.record)).status, "confirmed");
});
