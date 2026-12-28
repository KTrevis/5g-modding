import { siDiscord } from "simple-icons";
import {
  AbsoluteFill,
  Audio,
  Img,
  OffthreadVideo,
  Sequence,
  staticFile,
  useCurrentFrame,
  useVideoConfig,
  Composition,
} from "remotion";
const src = (s: string) => staticFile("local/" + s);
const cyan = "#46baff",
  gold = "#ffca4c";
const center = {
  display: "flex",
  alignItems: "center",
  justifyContent: "center",
} as const;
const pixel = { imageRendering: "pixelated" } as const;
const row = (top: number) => ({
  ...center,
  position: "absolute" as const,
  top,
  left: 0,
  width: 1080,
});
const ends = [384, 300, 330, 330, 270, 450];
const names = ["Run", "Shiny", "Starter", "Gyms", "Arcade", "League"];
function Label({ id, h = 80 }: { id: string | number; h?: number }) {
  return (
    <Img
      src={src((typeof id === "string" ? id : "t" + id) + ".png")}
      style={{
        height: h,
        maxWidth: 900,
        objectFit: "contain",
        filter: "drop-shadow(0 6px 0 #020914)",
        ...pixel,
      }}
    />
  );
}
function Tag({
  id,
  y,
  h = 80,
}: {
  id: string | number;
  y: number;
  h?: number;
}) {
  return (
    <div style={row(y)}>
      <div
        style={{
          ...center,
          background:
            "repeating-linear-gradient(#0a1422 0 4px,#101e2b 4px 8px)",
          padding: "12px 50px 18px",
          borderBlock: "5px solid " + cyan,
          clipPath: "polygon(26px 0,100% 0,calc(100% - 26px) 100%,0 100%)",
        }}
      >
        <Label id={id} h={h} />
      </div>
    </div>
  );
}
function Video({
  name,
  start,
  frames,
  speed = 1,
  offset = 0,
  width = 2200,
  y = 940,
}: {
  name: string;
  start: number;
  frames: number;
  speed?: number;
  offset?: number;
  width?: number;
  y?: number;
}) {
  const { fps } = useVideoConfig();
  return (
    <Sequence from={start} durationInFrames={frames}>
      <OffthreadVideo
        muted
        src={src(name + ".mp4")}
        playbackRate={speed}
        trimBefore={Math.round(offset * fps)}
        style={{
          position: "absolute",
          width,
          height: (width * 9) / 16,
          top: y - (width * 9) / 32,
          left: (1080 - width) / 2,
        }}
      />
    </Sequence>
  );
}
function Colors() {
  const f = useCurrentFrame(),
    i = Math.floor(f / 60),
    n = Math.floor(f / 2) % 30;
  const [species, w, h] = [
    [25, 66, 60],
    [123, 70, 79],
    [59, 101, 84],
    [149, 92, 90],
    [94, 72, 65],
  ][i];
  const size = Math.floor(445 / Math.max(w, h)),
    width = w * size,
    height = h * size;
  return (
    <>
      {[0, 1].map((s) => (
        <div
          key={s}
          style={{
            ...row(322 + s * 586),
            height: 575,
            background:
              "radial-gradient(ellipse at 50% 60%," +
              (s ? "#125183" : "#454858") +
              ",transparent 70%)",
          }}
        >
          <div style={{ ...row(12) }}>
            <Label id={4 + s} h={68} />
          </div>
          <div
            style={{
              position: "relative",
              width,
              height,
              marginTop: 66,
              overflow: "hidden",
            }}
          >
            <Img
              src={src(species + "-" + s + ".png")}
              style={{
                position: "absolute",
                width: width * 6,
                height: height * 5,
                left: -width * (n % 6),
                top: -height * Math.floor(n / 6),
                ...pixel,
              }}
            />
          </div>
        </div>
      ))}
      <div
        style={{
          ...row(900),
          height: 4,
          background:
            "linear-gradient(90deg,transparent," + gold + ",transparent)",
        }}
      />
      <Tag id={6 + i} y={1470} h={72} />
    </>
  );
}
function Gym() {
  const f = useCurrentFrame(),
    i = Math.floor((f * 8) / 330),
    local = f - Math.ceil((i * 330) / 8);
  return (
    <>
      <div
        style={{
          ...row(370),
          height: 425,
          background: "linear-gradient(#6f1505,#ff6d17,#801400)",
          borderBlock: "12px solid white",
          overflow: "hidden",
        }}
      >
        <Img
          src={src("vs" + i + ".png")}
          style={{
            ...pixel,
            height: 425,
            transform: "translateX(" + Math.max(0, 6 - local) * 50 + "px)",
          }}
        />
      </div>
      <Tag id={36 + i} y={729} h={88} />
      <div
        style={{
          ...row(914),
          height: 430,
          background: "radial-gradient(ellipse,#1c456a,transparent 70%)",
        }}
      >
        <Img
          src={src("pose" + i + ".png")}
          style={{ ...pixel, height: 420, maxWidth: 660, objectFit: "contain" }}
        />
      </div>
      <div style={{ ...row(1340), gap: 30, height: 190 }}>
        <Img src={src("badge" + i + ".png")} style={{ ...pixel, width: 115 }} />
        <Label id={44 + i} h={72} />
      </div>
      <div style={{ ...row(1540), gap: 12 }}>
        {Array.from({ length: 8 }, (_, j) => (
          <div
            key={j}
            style={{
              width: 78,
              height: 10,
              background: j <= i ? gold : "#304356",
            }}
          />
        ))}
      </div>
    </>
  );
}
function Short({ index }: { index: number }) {
  const f = useCurrentFrame(),
    run = index === 0,
    starter = index === 2,
    arcade = index === 4,
    league = index === 5;
  const cuts = [0, 64, 128, 192, 248, 320, 384];
  const zone = cuts.findIndex((t) => t > f) - 1;
  const header = [
    "s20",
    "s3",
    f < 210 ? "s19" : "s4",
    "s7",
    "s9",
    f < 240 ? "s13" : "s14",
  ][index];
  return (
    <AbsoluteFill
      style={{
        background:
          "radial-gradient(ellipse at center,#1a3b58,#060d18 65%,#02060c)",
        overflow: "hidden",
      }}
    >
      <Audio src={src("short" + names[index] + ".wav")} />
      {run &&
        ["Pewter", "Route3", "Moon", "Route25", "Celadon", "Cinnabar"].map(
          (n, i) => (
            <Video
              key={n}
              name={"east" + n}
              start={cuts[i]}
              frames={cuts[i + 1] - cuts[i]}
              width={3000}
              y={1050}
            />
          ),
        )}
      {starter && (
        <>
          <Video
            name="choice"
            start={0}
            frames={210}
            speed={1.7}
            offset={0.3}
            width={f < 129 ? 1350 : 1080}
            y={906}
          />
          <Video name="lab" start={210} frames={45} offset={2.8} width={1080} />
          <Video
            name="lab"
            start={255}
            frames={75}
            offset={9.4}
            speed={1.4}
            width={1080}
          />
        </>
      )}
      {arcade && (
        <>
          <Video
            name="eastArcade"
            start={0}
            frames={105}
            speed={0.8}
            width={2170}
          />
          <Video
            name="jackpot"
            start={105}
            frames={75}
            offset={2.55}
            speed={1.7}
            width={1080}
          />
          <Video
            name="cash"
            start={180}
            frames={90}
            offset={3.25}
            speed={1.55}
            width={1080}
          />
        </>
      )}
      {league && (
        <>
          {[756, 757, 758, 759].map((n, i) => (
            <Video
              key={n}
              name={"league" + n}
              start={60 * i}
              frames={60}
              width={2100}
            />
          ))}
          <Video
            name="rival"
            start={240}
            frames={210}
            offset={10}
            speed={1.5}
            width={1080}
          />
        </>
      )}
      <AbsoluteFill
        style={{
          background:
            "linear-gradient(#030710 0%,#051020ec 13%,transparent 32%,transparent 64%,#030915f7 84%,#030710)",
        }}
      />
      {index === 1 && <Colors />}
      {index === 3 && <Gym />}
      <div style={{ ...row(123), gap: 24 }}>
        <div style={{ width: 90, height: 4, background: gold }} />
        <Label id="s0" h={56} />
        <div style={{ width: 90, height: 4, background: gold }} />
      </div>
      <div style={row(215)}>
        <Label id={header} h={96} />
      </div>
      {run && <Tag id={21 + zone} y={1364} />}
      {league && (
        <Tag id={f < 240 ? 54 + Math.floor(f / 60) : "s8"} y={1410} h={70} />
      )}
      {starter && (
        <Tag
          id={f < 130 ? "s5" : f < 210 ? "s6" : f < 286 ? "s2" : "s1"}
          y={1355}
        />
      )}
      {arcade && (
        <Tag
          id={
            f < 105
              ? "s17"
              : f < 151
                ? "s9"
                : f < 180
                  ? "s10"
                  : f < 238
                    ? "s11"
                    : "s12"
          }
          y={1370}
        />
      )}
      <div
        style={{
          ...row(index === 1 || index === 3 ? 1620 : 1548),
          opacity: 0.92,
        }}
      >
        <Label
          id={f < ends[index] - 85 ? 53 : 58}
          h={f < ends[index] - 85 ? 42 : 60}
        />
      </div>
    </AbsoluteFill>
  );
}
export function DiscordCard() {
  return (
    <AbsoluteFill
      style={{
        background:
          "radial-gradient(ellipse at 48% 45%,#153862,#06101f 58%,#02060d)",
        overflow: "hidden",
      }}
    >
      <AbsoluteFill
        style={{
          background:
            "repeating-linear-gradient(transparent 0 4px,#0002 4px 7px)",
        }}
      />
      <div style={{ ...row(220), gap: 26 }}>
        {[0, 1, 2].map((n) =>
          n === 1 ? (
            <Label key={n} id="s0" h={64} />
          ) : (
            <div key={n} style={{ width: 110, height: 4, background: gold }} />
          ),
        )}
      </div>
      <div style={row(350)}>
        <div
          style={{
            ...center,
            width: 182,
            height: 150,
            borderRadius: 48,
            background: "#" + siDiscord.hex,
            boxShadow: "0 9px #202967",
          }}
        >
          <svg viewBox="0 0 24 24" width="118" height="118" fill="white">
            <path d={siDiscord.path} />
          </svg>
        </div>
      </div>
      <div style={row(542)}>
        <Label id="s16" h={128} />
      </div>
      <div style={row(736)}>
        <div
          style={{
            padding: 14,
            display: "flex",
            background: "#071526",
            border: "5px solid " + cyan,
            boxShadow: "0 0 52px #138fee45",
          }}
        >
          <Img
            src={src("discord-qr.png")}
            style={{ ...pixel, width: 518, height: 518 }}
          />
        </div>
      </div>
      <Tag id={58} y={1372} h={80} />
    </AbsoluteFill>
  );
}

function ShinyFollowers() {
  const frame = useCurrentFrame();
  const shiny = frame >= 386;
  const shot = [154, 328, 450, 592].filter((cut) => frame >= cut).length;
  const accent = shiny ? gold : cyan;
  const reveal = frame - 386;
  return (
    <AbsoluteFill
      style={{
        background:
          "radial-gradient(ellipse at 50% 30%, #19385a, #071424 68%, #030c18)",
      }}
    >
      <AbsoluteFill
        style={{
          background:
            "repeating-linear-gradient(transparent 0 4px,#0002 4px 7px)",
        }}
      />
      <div style={{ ...row(42), gap: 26 }}>
        <div style={{ width: 140, height: 4, background: accent }} />
        <Label id="s0" h={56} />
        <div style={{ width: 140, height: 4, background: accent }} />
      </div>
      <div style={row(104)}>
        <Label id={shiny ? "walk2" : "walk0"} h={112} />
      </div>
      <div style={row(208)}>
        <Label id={shiny ? "walk3" : "walk1"} h={112} />
      </div>
      <div
        style={{ position: "absolute", top: 338, width: 1080, height: 1350 }}
      >
        <OffthreadVideo
          muted
          src={src("pallet-walk.mp4")}
          style={{ width: 1080, height: 1350 }}
        />
        <AbsoluteFill
          style={{
            borderTop: "6px solid " + accent,
            background:
              "linear-gradient(180deg,#07122244,transparent 16%,transparent 73%,#061122)",
          }}
        />
        {reveal >= 0 &&
          reveal < 36 &&
          [
            [146, 530],
            [302, 318],
            [582, 440],
            [240, 776],
            [490, 715],
          ].map(([x, y], i) => {
            const p = Math.max(0, Math.min(1, (reveal - i * 2) / 25));
            return (
              <div
                key={i}
                style={{
                  position: "absolute",
                  left: x,
                  top: y - 60 * p,
                  width: 64,
                  height: 80,
                  transform: "scale(" + Math.sin(p * Math.PI) + ")",
                  background: "#fff8b6",
                  filter: "drop-shadow(0 0 10px #f7ae28)",
                  clipPath:
                    "polygon(43% 0,57% 0,57% 24%,69% 24%,69% 40%,100% 40%,100% 60%,69% 60%,69% 76%,57% 76%,57% 100%,43% 100%,43% 76%,31% 76%,31% 60%,0 60%,0 40%,31% 40%,31% 24%,43% 24%)",
                }}
              />
            );
          })}
      </div>
      <div style={row(1494)}>
        <div
          style={{
            ...center,
            padding: "12px 78px 16px",
            background: "#091729ef",
            borderBlock: "5px solid " + accent,
            clipPath: "polygon(28px 0,100% 0,calc(100% - 28px) 100%,0 100%)",
          }}
        >
          <Label id={"walk" + (shot + 4)} h={96} />
        </div>
      </div>
      <div style={{ ...row(1682), gap: 14 }}>
        {[0, 1, 2, 3, 4].map((n) => (
          <div
            key={n}
            style={{
              background: n <= shot ? accent : "#34485e",
              width: 64,
              height: 10,
              transform: "skewX(-23deg)",
            }}
          />
        ))}
      </div>
    </AbsoluteFill>
  );
}

export const Shorts = () => (
  <>
    <Composition
      id="ShortFollowers"
      component={ShinyFollowers}
      width={1080}
      height={1920}
      fps={60}
      durationInFrames={720}
    />
    <Composition
      id="DiscordCard"
      component={DiscordCard}
      width={1080}
      height={1920}
      fps={30}
      durationInFrames={120}
    />
    {names.map((n, index) => (
      <Composition
        key={n}
        id={"Short" + n}
        component={Short}
        defaultProps={{ index }}
        width={1080}
        height={1920}
        fps={30}
        durationInFrames={ends[index]}
      />
    ))}
  </>
);
