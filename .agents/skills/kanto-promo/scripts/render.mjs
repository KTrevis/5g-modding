import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, mkdtempSync } from "node:fs";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { appendCard, cuts } from "../../../../kanto-promo/discord-shorts.mjs";

const project = fileURLToPath(
  new URL("../../../../kanto-promo/", import.meta.url),
);
const [name, audio, offset, ...extra] = process.argv.slice(2);
const mix = resolve(audio ?? project + "out/Kanto-5G-v13.mp4");
const short = name?.startsWith("Short") && /^Short[A-Za-z0-9-]+$/.test(name);
const key = short ? name.slice(5) : "";
const start = Number(offset ?? cuts[key]?.[0]);
if (
  extra.length ||
  (!short && !["Kanto5G", "DiscordCard", "TrailerThumbnail"].includes(name)) ||
  (!short && audio) ||
  (short && !(Number.isFinite(start) && start >= 0))
) {
  throw Error(
    "render.mjs Kanto5G | TrailerThumbnail | DiscordCard | ShortNom [mix-local début-en-secondes]",
  );
}
process.chdir(project);
for (const f of [
  "node_modules/.bin/remotion",
  ...(name === "TrailerThumbnail"
    ? [
        "eastPallet.mp4",
        "prof-oak.png",
        "t12.png",
        "t13.png",
        "t59.png",
        "t60.png",
      ]
    : name === "Kanto5G"
      ? ["discord-qr.png", "t58.png"]
      : ["discord-qr.png", "s0.png", "s16.png", "t58.png"]
  ).map((file) => "public/local/" + file),
  ...(short ? [mix] : []),
]) {
  if (!existsSync(f)) throw Error("Fichier requis manquant : " + f);
}
const root = resolve("out/previews");
mkdirSync(root, { recursive: true });
const dir = mkdtempSync(root + "/" + name + "-");
console.log(dir);
const render = (...args) =>
  execFileSync("node_modules/.bin/remotion", args, { stdio: "inherit" });
if (name === "TrailerThumbnail") {
  render("still", name, dir + "/thumbnail.png", "--frame=0");
} else if (name === "Kanto5G") {
  render(
    "render",
    name,
    dir + "/Kanto5G.mp4",
    "--concurrency=5",
    "--crf=16",
    "--jpeg-quality=95",
  );
} else {
  const card = dir + "/card.png";
  render("still", "DiscordCard", card, "--frame=0");
  if (short) {
    const video = dir + "/" + key + ".mp4";
    render(
      "render",
      name,
      video,
      "--concurrency=4",
      "--crf=15",
      "--jpeg-quality=96",
    );
    const [v] = JSON.parse(
      execFileSync("ffprobe", [
        "-v",
        "error",
        "-select_streams",
        "v:0",
        "-show_streams",
        "-of",
        "json",
        video,
      ]),
    ).streams;
    if (
      v.width !== 1080 ||
      v.height !== 1920 ||
      v.avg_frame_rate !== "30/1" ||
      !(Number(v.nb_frames) > 0)
    )
      throw Error("Format attendu 1080 × 1920 à 30 i/s");
    appendCard({
      name: key,
      start,
      length: Number(v.nb_frames) / 30,
      video,
      card,
      mix,
      file: dir + "/" + key + "-Discord.mp4",
    });
  }
}
console.log(dir);
