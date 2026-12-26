import assert from "node:assert/strict";
import { chromium } from "playwright";
import { spawn } from "node:child_process";
import { mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { homedir } from "node:os";
import { setTimeout as delay } from "node:timers/promises";
export const channel = "UCaH2GrKj5Zk8gvjpV0vm3fQ";
export const url = "https://studio.youtube.com/channel/" + channel;
const profile = homedir() + "/Library/Application Support/Kanto-Shorts-Login";
mkdirSync(profile, { recursive: true, mode: 0o700 });
// Un seul agent à la fois sur le profil, tous worktrees confondus.
export function lock() {
  const file = profile + "/agent.lock";
  try {
    const owner = Number(readFileSync(file, "utf8"));
    process.kill(owner, 0);
    throw Error("Studio déjà utilisé par le processus " + owner);
  } catch (error) {
    if (!["ENOENT", "ESRCH"].includes(error.code)) throw error;
    rmSync(file, { force: true });
  }
  writeFileSync(file, String(process.pid), { flag: "wx" });
  return () => rmSync(file, { force: true });
}

async function connect() {
  const port = Number(
    readFileSync(profile + "/DevToolsActivePort", "utf8").split("\n")[0],
  );
  const b = await chromium.connectOverCDP("http://127.0.0.1:" + port, {
    timeout: 3000,
  });
  if (
    !(
      await b
        .newBrowserCDPSession()
        .then((c) => c.send("Browser.getBrowserCommandLine"))
    ).arguments.includes("--user-data-dir=" + profile)
  )
    throw Error("Profil incorrect");
  return b;
}
export async function studio() {
  let b;
  try {
    b = await connect();
  } catch {
    const proc = spawn(
      "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
      [
        "--user-data-dir=" + profile,
        "--remote-debugging-port=0",
        "--enable-automation",
        "--no-first-run",
        "--no-default-browser-check",
        url,
      ],
      { detached: true, stdio: "ignore" },
    );
    proc.unref();
    for (let i = 0; i < 40 && !b; i++) {
      await delay(500);
      try {
        b = await connect();
      } catch {}
    }
  }
  if (!b) throw Error("Chrome indisponible");
  const ctx = b.contexts()[0];
  const p =
    ctx
      .pages()
      .find(
        (p) =>
          p.url().startsWith("https://studio.youtube.com/") ||
          p.url().startsWith("https://accounts.google.com/"),
      ) ?? (await ctx.newPage());
  // Une fenêtre étroite replie le menu et masque le nom de la chaîne.
  await p.setViewportSize({ width: 1600, height: 1000 });
  if (p.url() === "about:blank") await p.goto(url);
  await p.waitForLoadState("domcontentloaded");
  if (p.url().startsWith("https://accounts.google.com/"))
    throw Error(
      "Connexion Google requise : voir .agents/skills/youtube-upload/SKILL.md",
    );
  return { p, b };
}

export async function verify(p) {
  assert(
    [url, url + "/"].includes(p.url().split(/[?#]/)[0]) ||
      p.url().startsWith(url + "/"),
  );
  await p
    .getByText("Nikev", { exact: true })
    .first()
    .waitFor({ timeout: 30000 });
  assert.equal(
    await p.evaluate(() => Intl.DateTimeFormat().resolvedOptions().timeZone),
    "Europe/Paris",
  );
}
