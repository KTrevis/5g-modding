// Run after building the HTML. Playwright is a test-only dependency.
const { chromium } = require("playwright");
const assert = require("node:assert/strict");
const fs = require("node:fs/promises");
const { pathToFileURL } = require("node:url");

async function test(browser) {
  const page = await browser.newPage({ offline: true });
  page.setDefaultTimeout(5000);
  page.on("dialog", dialog => dialog.accept());
  page.on("pageerror", error => { throw error; });
  await page.goto(pathToFileURL(__dirname + "/dist/index.html").href);
  const field = page.getByLabel("safari.ball", {exact:true});
  await field.fill("Balle Safari");
  const rows = page.locator("#rows textarea");
  const initial = await rows.count();
  for (let i = 1; i <= 2; i++) {
    await page.locator("#end").scrollIntoViewIfNeeded();
    await rows.nth(initial * i).waitFor({state:"attached"});
  }
  assert.equal(await field.inputValue(), "Balle Safari");
  await page.fill("#search", "safari.ball");
  assert.equal(await rows.count(), 1);
  await page.check("#todo");
  assert.equal(await rows.count(), 0);
  await page.uncheck("#todo");
  await page.fill("#search", "");
  assert.equal(await rows.count(), initial);
  await page.reload();
  assert.equal(await field.inputValue(), "Balle Safari");
  async function load(name, file, text) {
    await page.click("#import");
    const chooser = page.waitForEvent("filechooser");
    await page.locator("#options button").filter({hasText:name}).click();
    await (await chooser).setFiles({name:file, mimeType:"text/plain", buffer:Buffer.from(text)});
    await page.locator("#notice").filter({hasText:file}).waitFor();
  }
  async function download(label) {
    await page.click("#export");
    await page.locator("#options button").filter({hasText:"French"}).click();
    const event = page.waitForEvent("download");
    await page.locator("#options button").filter({hasText:label}).click();
    return fs.readFile(await (await event).path(), "utf8");
  }
  await page.fill("#search", "msg.44.33");
  await page.getByLabel("msg.44.33", {exact:true}).fill("Bonjour !{BE01}");
  const game = await download("Game file");
  assert.equal(game, "safari.ball = Balle Safari\nmsg.44.33 = Bonjour !{BE01}\n");
  if (process.env.GAME_OUTPUT) await fs.writeFile(process.env.GAME_OUTPUT, game);
  const project = await download("Translation project");
  assert.equal(JSON.parse(project).entries["safari.ball"].source, "SAFARI BALL");
  await load("English", "new.txt", "safari.ball = Ball!\nitem = Take {1}\nmsg.176.105 = {BE01}{0100:0}");
  await load("French", "old.json", project);
  await page.check("#todo");
  assert.equal(await page.locator("textarea").count(), 3);
  await page.waitForFunction(() => document.querySelector(".changed del")?.innerText);
  assert.equal(await page.locator(".changed del").innerText(), "SAFARI BALL");
  assert.equal(await page.locator(".changed .source").innerText(), "Ball!");
  assert.equal(await field.inputValue(), "Balle Safari");
  assert.equal((await download("Game file")).trim(), "");
  assert.equal(JSON.parse(await download("Translation project")).entries["safari.ball"].source, "SAFARI BALL");
  await page.getByText("Mark as reviewed").click();
  assert.equal(await field.count(), 0);
  await page.uncheck("#todo");
  assert.equal(await page.locator(".changed").count(), 0);
  assert.equal(await field.count(), 1);
  await page.check("#todo");
  await page.getByLabel("item", {exact:true}).fill("Prends");
  await page.getByLabel("msg.176.105").fill("{0100:0}{BE01}");
  assert.equal(await page.locator(".error").count(), 2);
  assert.equal(await page.locator("textarea").count(), 2);
  assert.equal(await download("Game file"), "safari.ball = Balle Safari\n");
  await page.getByLabel("item", {exact:true}).fill("Prends {1}");
  assert.match(await download("Game file"), /item = Prends \{1\}/);
  await page.selectOption("#language", "de");
  assert.equal(await page.locator("textarea").count(), 3);
  assert.equal(await field.inputValue(), "");
  await page.setViewportSize({width:375,height:720});
  assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
}

(async () => {
  const browser = await chromium.launch({executablePath:process.env.CHROMIUM});
  try { await test(browser); } finally { await browser.close(); }
})();
