import assert from "node:assert/strict";
import { readFileSync, statSync, writeFileSync } from "node:fs";
import { dirname, extname, resolve } from "node:path";
import { PNG } from "pngjs";

export function thumbnailPath(manifest, file, custom) {
  const path =
    custom === undefined
      ? file.slice(0, file.length - extname(file).length) + "-thumbnail.png"
      : resolve(dirname(manifest), custom);
  assert(
    statSync(path).size <= 50_000_000,
    "Miniature supérieure à 50 Mo : " + path,
  );
  const { width, height } = PNG.sync.read(readFileSync(path));
  assert(Math.max(width, height) >= 640, "Miniature trop petite : " + path);
  return path;
}

// Le journal distingue un échec de miniature d'un envoi vidéo incertain.
export async function attachThumbnail(p, item, record, rows, dryRun = false) {
  const { id, thumbnail } = record;
  assert(
    /^[\w-]{11}$/.test(id) &&
      rows.some((r) => r.id === id && r.title === item.title),
    "Vidéo à vérifier dans Studio : " + id,
  );
  assert.equal(thumbnail, item.thumbnail, "Miniature différente du journal");
  const edit = "https://studio.youtube.com/video/" + id + "/edit";
  await p.goto(edit);
  const save = p.getByRole("button", { name: "Enregistrer", exact: true });
  await save.waitFor({ state: "attached", timeout: 45000 });
  assert.equal(p.url().split(/[?#]/)[0], edit);
  if (dryRun) {
    await p
      .locator('input#file-loader[accept*="image/png"]')
      .waitFor({ state: "attached" });
    console.log(
      id,
      rows.find((r) => r.id === id).date,
      thumbnail,
      (await p.locator("body").ariaSnapshot())
        .split("\n")
        .filter((l) =>
          /miniature|Importer un fichier|personnalisée|Options de l.image/i.test(
            l,
          ),
        )
        .join("\n"),
    );
    return;
  }
  assert(await save.isDisabled(), "Modifications déjà en attente dans Studio");
  const input = p.locator(
    'input#file-loader[accept*="image/png"], ytcp-video-thumbnail-editor input[type=file], ytcp-thumbnail-uploader input[type=file], [id*="thumbnail"] input[type=file], input[type=file][id*="thumbnail"]',
  );
  const upload = p.getByText(
    /^(Importer un fichier|Importer une miniature|Ajouter une miniature|Mettre en ligne une miniature)$/i,
  );
  await input.or(upload).first().waitFor({ state: "attached" });
  if ((await input.count()) === 1) {
    await input.setInputFiles(thumbnail);
  } else {
    const [chooser] = await Promise.all([
      p.waitForEvent("filechooser"),
      upload.click(),
    ]);
    await chooser.setFiles(thumbnail);
  }
  console.log("Import", id);
  const [response] = await Promise.all([
    p.waitForResponse(
      (r) =>
        r.url().includes("/metadata_update") &&
        r.request().method() === "POST" &&
        r.request().postData()?.includes(id),
      { timeout: 60000 },
    ),
    save.click({ timeout: 60000 }),
  ]);
  assert(response.ok(), "Miniature refusée : " + response.status());
  const result = await response.json();
  assert(!result.error, "Échec de l’enregistrement de la miniature");
  await p
    .getByRole("button", { name: "Enregistrer", exact: true, disabled: true })
    .waitFor({ state: "attached" });
  writeFileSync(
    item.record,
    JSON.stringify({ ...record, status: "confirmed" }),
  );
  console.log("Miniature enregistrée", record.link, "|", thumbnail);
}
