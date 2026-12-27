// Ajoute la carte « AI-Assisted » à la toute fin d'un MP4 déjà monté.
//   node ai-card.mjs entrée.mp4 [sortie.mp4]
import assert from "node:assert/strict";
import { execFileSync as run } from "node:child_process";
import { existsSync } from "node:fs";
import { fileURLToPath, pathToFileURL } from "node:url";

const seconds = 4;
const ff = (...args) =>
  run("ffmpeg", ["-v", "error", "-n", ...args], { maxBuffer: 1e7 });

function probe(file) {
  const { streams } = JSON.parse(
    run("ffprobe", ["-v", "error", "-show_streams", "-of", "json", file]),
  );
  const video = streams.find((s) => s.codec_type === "video");
  assert(video, "Aucune image dans " + file);
  const size = video.width + "x" + video.height;
  const name = { "1920x1080": "16x9", "1080x1920": "9x16" }[size];
  assert(name, "Format attendu 1920x1080 ou 1080x1920 : " + size);
  return {
    video,
    audio: streams.some((s) => s.codec_type === "audio"),
    card: fileURLToPath(
      new URL("public/AI-Card-" + name + ".png", import.meta.url),
    ),
  };
}

// Compare la dernière image à la carte, en gris et en réduction.
export function hasCard(file) {
  const { video, card } = probe(file);
  const pixels = (...input) =>
    ff(
      ...input,
      ...["-an", "-frames:v", "1", "-vf", "scale=180:180,format=gray"],
      ...["-f", "rawvideo", "-"],
    );
  const a = pixels("-ss", String(video.duration - 0.2), "-i", file);
  const b = pixels("-i", card);
  assert.equal(a.length, b.length, "Dernière image illisible : " + file);
  return a.reduce((sum, v, i) => sum + Math.abs(v - b[i]), 0) / a.length < 4;
}

export function addCard(file, output) {
  assert(!existsSync(output), "Fichier déjà présent : " + output);
  assert(!hasCard(file), "Carte déjà présente : " + file);
  const { video, audio, card } = probe(file);
  const fps = video.avg_frame_rate;
  const length = Number(video.duration) + seconds;
  ff(
    ...["-i", file, "-loop", "1", "-framerate", fps, "-t", String(seconds)],
    ...["-i", card, "-filter_complex"],
    `[0:v]setsar=1,format=yuv420p[v];` +
      `[1:v]setsar=1,format=yuv420p,fade=t=in:d=0.25[c];` +
      `[v][c]concat=n=2:v=1:a=0[out]` +
      (audio ? `;[0:a:0]apad[a]` : ""),
    ...["-map", "[out]", ...(audio ? ["-map", "[a]"] : [])],
    ...["-c:v", "libx264", "-preset", "medium", "-crf", "14"],
    ...["-c:a", "aac", "-b:a", "256k", "-t", String(length)],
    ...["-movflags", "+faststart", output],
  );
  const result = probe(output);
  assert(Math.abs(result.video.duration - length) < 0.1, "Durée inattendue");
  assert.equal(result.video.avg_frame_rate, fps);
  assert.equal(result.audio, audio);
  assert(hasCard(output), "Carte absente du rendu");
}

if (
  process.argv[1] &&
  import.meta.url === pathToFileURL(process.argv[1]).href
) {
  const [file, output = file?.replace(/\.mp4$/i, "-AI.mp4")] =
    process.argv.slice(2);
  assert(file && output !== file, "node ai-card.mjs entrée.mp4 [sortie.mp4]");
  addCard(file, output);
  console.log(output);
}
