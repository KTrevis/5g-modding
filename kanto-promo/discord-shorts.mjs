import cuts from "./shorts-v13.json" with { type: "json" };
import { execFileSync as run } from "node:child_process";
import assert from "node:assert/strict";
import { pathToFileURL } from "node:url";
import jsQR from "jsqr";
import { PNG } from "pngjs";
export { cuts };
const ff = (...args) =>
  run("ffmpeg", ["-v", "error", "-y", ...args], { maxBuffer: 10000000 });
export function appendCard({ name, start, video, card, mix, file }) {
  const [v] = JSON.parse(
    run("ffprobe", [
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
  assert(
    v && v.width === 1080 && v.height === 1920 && Number(v.nb_frames) > 0,
    "Expected portrait 1080x1920",
  );
  assert(["30/1", "60/1"].includes(v.avg_frame_rate), "Expected 30 or 60 fps");
  const fps = parseInt(v.avg_frame_rate, 10);
  const length = Number(v.nb_frames) / fps;
  assert(Number.isFinite(start) && start >= 0);

  ff(
    "-i",
    video,
    "-loop",
    "1",
    "-framerate",
    String(fps),
    "-t",
    "4",
    "-i",
    card,
    "-ss",
    String(start),
    "-t",
    String(length + 4),
    "-i",
    mix,
    "-filter_complex",
    `[0:v]setsar=1,fps=${fps}[v];[1:v]setsar=1,format=yuv420p[c];[v][c]concat=n=2:v=1:a=0[out]`,
    "-map",
    "[out]",
    "-map",
    "2:a:0",
    "-af",
    "afade=t=in:d=0.07,afade=t=out:st=" + (length + 3.3) + ":d=0.7",
    "-c:a",
    "aac",
    "-b:a",
    "192k",
    "-c:v",
    "libx264",
    "-threads",
    "6",
    "-preset",
    "veryfast",
    "-crf",
    "14",
    "-pix_fmt",
    "yuv420p",
    "-movflags",
    "+faststart",
    file,
  );
  const streams = JSON.parse(
    run("ffprobe", ["-v", "error", "-show_streams", "-of", "json", file]),
  ).streams;
  assert(
    streams.length === 2 &&
      streams.every((s) => Math.abs(+s.duration - length - 4) < 0.05),
  );
  assert.equal(streams[0].avg_frame_rate, v.avg_frame_rate);
  assert.equal(+streams[0].nb_frames, Number(v.nb_frames) + 4 * fps);
  for (const [offset, width] of [
    [0.1, 1080],
    [2, 360],
    [3.9, 540],
  ]) {
    const im = PNG.sync.read(
      ff(
        "-ss",
        String(length + offset),
        "-i",
        file,
        "-frames:v",
        "1",
        "-vf",
        "scale=" + width + ":-1",
        "-f",
        "image2pipe",
        "-c:v",
        "png",
        "-",
      ),
    );
    assert.equal(
      jsQR(new Uint8ClampedArray(im.data), im.width, im.height)?.data,
      "https://discord.gg/JbwcPaezHH",
    );
  }
  console.log(name, streams[0].duration, "QR OK");
}

if (
  process.argv[1] &&
  import.meta.url === pathToFileURL(process.argv[1]).href
) {
  for (const [name, [start]] of Object.entries(cuts)) {
    if (name === "Run") continue;
    appendCard({
      name,
      start,
      video: "out/shorts/" + name + ".mp4",
      card: "out/discord/card.png",
      mix: "out/Kanto-5G-v13.mp4",
      file: "out/discord/" + name + "-Discord.mp4",
    });
  }
}
