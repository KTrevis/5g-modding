import {
  AbsoluteFill,
  Audio,
  Img,
  OffthreadVideo,
  Sequence,
  staticFile,
  useCurrentFrame,
  useVideoConfig,
  interpolate,
} from "remotion";
const local = (file: string) => staticFile("local/" + file);
const useTime = () => useCurrentFrame() / useVideoConfig().fps;
const ramp = (t: number, a: number, b: number) =>
  interpolate(t, [a, b], [0, 1], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
const center = { justifyContent: "center", alignItems: "center" } as const;
const blue = "#38b0ff",
  gold = "#ffc843";
function Text({ id, h = 96 }: { id: number; h?: number }) {
  return (
    <Img
      src={local("t" + id + ".png")}
      style={{
        height: h,
        imageRendering: "pixelated",
        filter: "drop-shadow(0 5px 0 #07101f)",
      }}
    />
  );
}
function Panel({ id, zone = false }: { id: number; zone?: boolean }) {
  const t = useTime();
  const shape = "polygon(20px 0,100% 0,calc(100% - 20px) 100%,0 100%)";
  return (
    <div style={{ background: "#07101f", padding: 5, clipPath: shape }}>
      <div
        style={{
          display: "flex",
          alignItems: "center",
          gap: 22,
          padding: zone ? "7px 40px" : "13px 60px",
          background:
            "repeating-linear-gradient(0deg,#12161c 0 3px,#1b232e 3px 6px)",
          clipPath: shape,
          borderTop: "4px solid #eef5fc",
          borderBottom: "5px solid " + blue,
        }}
      >
        {zone && (
          <div
            style={{
              width: 30,
              height: 30,
              transform: "rotate(45deg)",
              border: "5px solid " + gold,
              display: "grid",
              placeItems: "center",
            }}
          >
            <div style={{ width: 12, height: 12, background: gold }} />
          </div>
        )}
        <div
          style={{
            display: "flex",
            clipPath: zone
              ? undefined
              : "inset(0 " + (100 - 100 * ramp(t, 0, 0.32)) + "% -8px 0)",
          }}
        >
          <Text id={id} h={zone ? 64 : 80} />
        </div>
        {!zone && (
          <div
            style={{
              borderTop: "16px solid " + gold,
              borderInline: "13px solid transparent",
              opacity: t > 0.32 ? 1 : 0,
              translate: "0 " + Math.round(9 + 4 * Math.sin(t * 7)) + "px",
            }}
          />
        )}
      </div>
    </div>
  );
}

function Caption({
  id,
  at,
  end,
  top = 850,
}: {
  id: number;
  at: number;
  end: number;
  top?: number;
}) {
  const { fps } = useVideoConfig();
  return (
    <Sequence
      name={"Caption " + id}
      from={Math.round(at * fps)}
      durationInFrames={Math.round((end - at) * fps)}
    >
      <div
        style={{
          position: "absolute",
          top,
          width: "100%",
          display: "flex",
          justifyContent: "center",
        }}
      >
        <Panel id={id} />
      </div>
    </Sequence>
  );
}
function Shot({
  zone,
  name,
  at,
  len,
  offset = 0,
  speed = 1,
}: {
  zone?: number;
  name: string;
  at: number;
  len: number;
  offset?: number;
  speed?: number;
}) {
  const { fps } = useVideoConfig();
  return (
    <Sequence
      name={name}
      from={Math.round(at * fps)}
      durationInFrames={Math.round(len * fps)}
    >
      <OffthreadVideo
        muted
        src={local(name + ".mp4")}
        trimBefore={Math.round(offset * fps)}
        playbackRate={speed}
        style={{
          width: "100%",
          height: "100%",
        }}
      />
      {zone && (
        <div style={{ position: "absolute", left: 58, top: 48 }}>
          <Panel id={zone} zone />
        </div>
      )}
    </Sequence>
  );
}
function Cue({
  id,
  at,
  len,
  offset = 0,
  volume = 0.89,
}: {
  id: number;
  at: number;
  len: number;
  offset?: number;
  volume?: number;
}) {
  const { fps } = useVideoConfig();
  return (
    <Sequence
      name={"HGSS " + id}
      from={Math.round(at * fps)}
      durationInFrames={Math.round(len * fps)}
    >
      <Audio
        src={local("hg-" + id + ".wav")}
        trimBefore={Math.round(offset * fps)}
        volume={(f) =>
          volume *
          Math.min(ramp(f / fps, 0, 0.24), 1 - ramp(f / fps, len - 0.54, len))
        }
      />
    </Sequence>
  );
}
function Card({ id, len }: { id: number; len: number }) {
  const t = useTime(),
    reveal = ramp(t, 0, id === 0 ? 2.45 : 0.62);
  return (
    <AbsoluteFill
      style={{
        ...center,
        background:
          "radial-gradient(ellipse at center,#112334,#060910 63%,#010204)",
        opacity: 1 - ramp(t, len - 0.32, len),
      }}
    >
      <div
        style={{
          width: 1660,
          height: 205,
          display: "flex",
          ...center,
          background:
            "repeating-linear-gradient(0deg,#12161cf0 0 3px,#1b2028f0 3px 6px)",
          borderBlock: "5px solid #eef5fc",
          boxShadow: "0 10px 0 #0009",
          clipPath: "polygon(3% 0,100% 0,97% 100%,0 100%)",
        }}
      >
        <div style={{ clipPath: "inset(0 " + (100 - reveal * 100) + "% 0 0)" }}>
          <Text id={id} h={id === 0 ? 96 : 112} />
        </div>
        <div
          style={{
            position: "absolute",
            right: 212,
            bottom: 465 + Math.round(5 * Math.sin(t * 7)),
            borderTop: "19px solid " + gold,
            borderInline: "16px solid transparent",
            opacity: reveal === 1 ? 1 : 0,
          }}
        />
      </div>
      <div
        style={{
          height: 6,
          width: 1370 * reveal,
          background:
            "linear-gradient(90deg,transparent," + blue + ",transparent)",
        }}
      />
    </AbsoluteFill>
  );
}
function Shiny({ species, label }: { species: number; label: number }) {
  const [w, h] = [
    [66, 60],
    [70, 79],
    [101, 84],
    [92, 90],
    [72, 65],
  ][label - 6];
  const size = Math.floor(620 / Math.max(w, h)),
    width = w * size,
    height = h * size;
  const t = useTime(),
    frame = Math.floor(t * 15) % 30;
  return (
    <AbsoluteFill
      style={{
        background:
          "repeating-linear-gradient(0deg,#111924 0 4px,#141e2b 4px 8px)",
      }}
    >
      {[0, 1].map((side) => (
        <div
          key={side}
          style={{
            position: "absolute",
            inset: "0 auto 0 " + side * 50 + "%",
            width: "50%",
            display: "flex",
            flexDirection: "column",
            ...center,
            background:
              "radial-gradient(ellipse at 50% 49%," +
              (side ? "#20517c" : "#434855") +
              ",transparent 72%)",
          }}
        >
          <div
            style={{
              position: "absolute",
              top: 87,
              borderBottom: "6px solid " + (side ? blue : gold),
              padding: "0 55px 12px",
            }}
          >
            <Text id={4 + side} h={80} />
          </div>
          <div
            style={{
              width,
              height,
              overflow: "hidden",
              position: "relative",
              marginTop: 30,
            }}
          >
            <Img
              src={local(species + "-" + side + ".png")}
              style={{
                position: "absolute",
                width: "600%",
                height: "500%",
                left: -width * (frame % 6),
                top: -height * Math.floor(frame / 6),
                imageRendering: "pixelated",
              }}
            />
          </div>
        </div>
      ))}
      <div
        style={{
          position: "absolute",
          left: 957,
          top: 50,
          bottom: 100,
          width: 6,
          background: "linear-gradient(transparent," + blue + ",transparent)",
        }}
      />
      <AbsoluteFill style={{ ...center, top: 826, height: 152 }}>
        <div
          style={{
            padding: "14px 120px",
            background: "#0a1018",
            borderBlock: "5px solid " + blue,
            transform: "skew(-14deg)",
          }}
        >
          <div style={{ transform: "skew(14deg)" }}>
            <Text id={label} h={80} />
          </div>
        </div>
      </AbsoluteFill>
      <AbsoluteFill
        style={{ background: "white", opacity: 0.65 * (1 - ramp(t, 0, 0.14)) }}
      />
    </AbsoluteFill>
  );
}
function Leaders() {
  const frame = useCurrentFrame();
  const i = Math.min(7, Math.floor((frame * 8) / 660));
  const f = frame - Math.ceil((i * 660) / 8);
  const enter = 1 - Math.pow(1 - ramp(f, 0, 9), 3);
  const color = [
    "#bd8b51",
    "#219eee",
    "#ebba28",
    "#52c767",
    "#a460cb",
    "#fa6591",
    "#ef5728",
    "#65b754",
  ][i];
  const pixel = { imageRendering: "pixelated" } as const;
  const badge = (j: number, size: number) => (
    <div style={{ width: size, height: size, overflow: "hidden" }}>
      <Img
        src={local("badge" + j + ".png")}
        style={{
          ...pixel,
          width: size,
          marginTop: -size / 2,
          transform: "scale(" + [1, 0.71, 1, 1, 1, 1, 0.85, 0.58][j] + ")",
        }}
      />
    </div>
  );
  return (
    <AbsoluteFill
      style={{
        background:
          "radial-gradient(ellipse at 75% 63%," +
          color +
          "55,transparent 41%),linear-gradient(112deg,#061428,#0c1724 50%,#060a10)",
      }}
    >
      <AbsoluteFill
        style={{
          background:
            "repeating-linear-gradient(0deg,#0002 0 2px,transparent 2px 6px)",
        }}
      />
      <div
        style={{
          position: "absolute",
          top: 42,
          width: "100%",
          height: 382,
          borderBlock: "16px solid white",
          background:
            "linear-gradient(90deg,#0065a3 0%,#008dd5 45%,transparent 45%),linear-gradient(#661000,#ff6711 53%,#661000)",
          overflow: "hidden",
        }}
      >
        {Array.from({ length: 18 }, (_, j) => (
          <div
            key={j}
            style={{
              position: "absolute",
              top: 10 + j * 19,
              left: ((j * 301 + frame * (13 + (j % 6))) % 2400) - 400,
              height: 4 + (j % 5),
              width: 380,
              background:
                "linear-gradient(90deg,transparent,#fff8,transparent)",
            }}
          />
        ))}
        <Img
          src={local("vs" + i + ".png")}
          style={{
            position: "absolute",
            bottom: 0,
            height: 350,
            left: 1480,
            transform:
              "translateX(-50%) translateX(" +
              Math.round(380 * (1 - enter)) +
              "px)",
            ...pixel,
          }}
        />
      </div>
      <div
        style={{
          position: "absolute",
          top: 58,
          left: 0,
          width: 194,
          height: 366,
          overflow: "hidden",
        }}
      >
        <Img
          src={local("introFrame.png")}
          style={{
            width: 1536,
            marginTop: -66,
            transformOrigin: "top left",
            transform: "scaleX(6)",
          }}
        />
      </div>
      <Img
        src={local("introFrame.png")}
        style={{
          position: "absolute",
          top: -8,
          left: 192,
          width: 1536,
          clipPath:
            "polygon(0 7.7%,51.6% 7.7%,46% 13%,54% 20.5%,46% 28%,54% 35%,55% 40%,57% 39%,60% 41%,61% 45%,61% 61%,59% 66%,56% 68.5%,52% 68.5%,49% 62%,47% 62%,40% 62%,39% 57%,38% 50%,0 50%)",
        }}
      />
      <div
        style={{
          position: "absolute",
          top: 452,
          left: 0,
          width: 900,
          display: "flex",
          ...center,
        }}
      >
        <Text id={36 + i} h={112} />
      </div>
      <div
        style={{
          position: "absolute",
          top: 600,
          left: 124,
          display: "flex",
          alignItems: "center",
          gap: 25,
        }}
      >
        <div style={{ width: 192, height: 192, overflow: "hidden" }}>
          <Img
            src={local("walk" + i + ".png")}
            style={{
              ...pixel,
              width: 576,
              marginLeft: -384,
              marginTop: -192 * [2, 1, 2, 3][Math.floor(f / 9) % 4],
            }}
          />
        </div>
        <div style={{ width: 5, height: 140, background: color }} />
        {badge(i, 162)}
        <Text id={44 + i} h={72} />
      </div>
      <div
        style={{
          position: "absolute",
          top: 445,
          width: 700,
          left: 1130,
          display: "flex",
          ...center,
          height: 400,
        }}
      >
        <div
          style={{
            position: "absolute",
            bottom: 0,
            width: 545,
            height: 72,
            borderRadius: "50%",
            background: "#0007",
            border: "5px solid " + color,
          }}
        />
        <Img
          src={local("pose" + i + ".png")}
          style={{
            ...pixel,
            height: 380,
            maxWidth: 560,
            objectFit: "contain",
            transform: "translateY(" + Math.round((1 - enter) * -40) + "px)",
            filter: "drop-shadow(10px 12px 0 #0007)",
          }}
        />
      </div>
      <div
        style={{
          position: "absolute",
          top: 887,
          left: 115,
          right: 115,
          height: 158,
          display: "flex",
          alignItems: "center",
          justifyContent: "space-evenly",
          background: "#030812cc",
          borderTop: "5px solid " + color,
          clipPath: "polygon(2% 0,100% 0,98% 100%,0 100%)",
        }}
      >
        {Array.from({ length: 8 }, (_, j) => (
          <div
            key={j}
            style={{
              filter:
                j > i
                  ? "grayscale(1) brightness(.36)"
                  : j === i
                    ? "drop-shadow(0 0 13px " + color + ")"
                    : "none",
              transform: "scale(" + (i === j ? 1.18 : 1) + ")",
            }}
          >
            {badge(j, 112)}
          </div>
        ))}
      </div>
    </AbsoluteFill>
  );
}

function Year() {
  const t = useTime();
  return (
    <AbsoluteFill style={{ ...center, background: "black" }}>
      <div style={{ opacity: ramp(t, 0, 0.25) * (1 - ramp(t, 1.7, 2)) }}>
        <Text id={52} h={240} />
      </div>
    </AbsoluteFill>
  );
}

function Logo() {
  const t = useTime();
  return (
    <AbsoluteFill
      style={{
        ...center,
        background:
          "radial-gradient(ellipse at 50% 47%,#143355,#070f1c 53%,black)",
        opacity: ramp(t, 0, 0.24) * (1 - ramp(t, 3.55, 4)),
      }}
    >
      <div
        style={{
          display: "flex",
          flexDirection: "column",
          ...center,
          transform:
            "translateY(-76px) scale(" + (1 + 0.05 * ramp(t, 0, 4)) + ")",
        }}
      >
        <Text id={12} h={144} />
        <div style={{ display: "flex", alignItems: "center", gap: 34 }}>
          <Text id={13} h={320} />
          <div
            style={{
              background: "#1173bf",
              border: "9px solid " + blue,
              padding: "12px 35px",
              transform: "skew(-10deg)",
            }}
          >
            <Text id={14} h={192} />
          </div>
        </div>
        <div
          style={{
            width: 1300 * ramp(t, 0, 0.7),
            height: 6,
            background:
              "linear-gradient(90deg,transparent," + gold + ",transparent)",
            marginBottom: 52,
          }}
        />
        <div style={{ opacity: ramp(t, 0.55, 1.3) }}>
          <Text id={15} h={80} />
        </div>
      </div>
      <div
        style={{
          position: "absolute",
          bottom: 182,
          display: "flex",
          opacity: ramp(t, 0.12, 0.42),
        }}
      >
        <Text id={58} h={96} />
      </div>
      <Img
        src={local("discord-qr.png")}
        alt="Join the Kanto 5G Discord"
        style={{
          position: "absolute",
          right: 108,
          bottom: 90,
          imageRendering: "pixelated",
        }}
      />
      <div
        style={{
          position: "absolute",
          bottom: 68,
          display: "flex",
          opacity: ramp(t, 0.24, 0.62),
        }}
      >
        <Text id={53} h={64} />
      </div>
    </AbsoluteFill>
  );
}
function Light() {
  const t = useTime();
  const flash = Math.max(
    ...[14, 21, 53, 65, 74, 86, 94, 98, 107].map((s) =>
      Math.max(0, 1 - Math.abs(t - s) * 7),
    ),
  );
  return <AbsoluteFill style={{ background: "#fff", opacity: flash * 0.82 }} />;
}
export function Trailer() {
  const { fps } = useVideoConfig();
  return (
    <AbsoluteFill
      style={{
        background: "#030508",
        translate: "-1px 0px",
      }}
    >
      <Sequence durationInFrames={4 * fps}>
        <Card id={0} len={4} />
      </Sequence>
      <Shot name="eastPallet" at={4} len={2.5} />
      <Shot name="fromHome" at={6.5} len={4.6} offset={2.5} />
      <Shot name="oak" at={11.1} len={2.9} offset={4.12} />
      <Shot name="choice" at={14} len={7} offset={0.3} speed={1.7} />
      <Shot name="lab" at={21} len={1.5} offset={2.8} />
      <Shot name="lab" at={22.5} len={2.5} offset={9.4} speed={1.4} />
      <Sequence from={25 * fps} durationInFrames={Math.round(2.2 * fps)}>
        <Card id={1} len={2.2} />
      </Sequence>
      {/* Each clip starts in stride. At 60 fps one full running cycle takes 16 frames. */}
      <Shot name="eastPewter" zone={21} at={1632 / fps} len={128 / fps} />
      <Shot name="eastRoute3" zone={22} at={1760 / fps} len={128 / fps} />
      <Shot name="eastMoon" zone={23} at={1888 / fps} len={128 / fps} />
      <Shot name="eastRoute25" zone={24} at={2016 / fps} len={112 / fps} />
      <Shot name="eastCeladon" zone={25} at={2128 / fps} len={144 / fps} />
      <Shot name="eastCinnabar" zone={26} at={2272 / fps} len={128 / fps} />
      <Sequence from={40 * fps} durationInFrames={2 * fps}>
        <Card id={2} len={2} />
      </Sequence>
      <Sequence from={42 * fps} durationInFrames={11 * fps}>
        <Leaders />
      </Sequence>
      <Sequence from={53 * fps} durationInFrames={2 * fps}>
        <Card id={3} len={2} />
      </Sequence>
      <Sequence from={55 * fps} durationInFrames={2 * fps}>
        <Shiny species={25} label={6} />
      </Sequence>
      <Sequence from={57 * fps} durationInFrames={2 * fps}>
        <Shiny species={123} label={7} />
      </Sequence>
      <Sequence from={59 * fps} durationInFrames={2 * fps}>
        <Shiny species={59} label={8} />
      </Sequence>
      <Sequence from={61 * fps} durationInFrames={2 * fps}>
        <Shiny species={149} label={9} />
      </Sequence>
      <Sequence from={63 * fps} durationInFrames={2 * fps}>
        <Shiny species={94} label={10} />
      </Sequence>
      <Shot name="eastArcade" at={65} len={3.5} speed={0.8} />
      <Shot name="jackpot" at={68.5} offset={2.55} len={2.5} speed={1.7} />
      <Shot name="cash" at={71} len={3} offset={3.25} speed={1.55} />
      <Shot name="safari" at={74} len={2} offset={6.8} />
      <Shot name="safari" at={76} len={3} offset={12.5} speed={2.25} />
      <Shot name="bird" at={79} len={2} />
      <Shot name="quietIce" at={81} len={2} />
      <Shot name="eastGhost" at={83} len={1.5} speed={0.8} />
      <Shot name="giovanni" at={84.5} len={1.5} />
      {/* The 1080p room captures are already cropped and cut to length. */}
      {[756, 757, 758, 759].map((room, i) => (
        <Shot
          key={room}
          name={`league${room}`}
          zone={54 + i}
          at={86 + i * 2}
          len={2}
        />
      ))}
      <Shot name="rival" at={94} len={4} offset={10} speed={1.5} />
      <Shot name="rival" at={98} len={3} offset={16} speed={1.6} />
      <Sequence from={101 * fps} durationInFrames={2 * fps}>
        <Card id={11} len={2} />
      </Sequence>
      <Shot name="eastIsland" at={103} len={2} />
      <AbsoluteFill
        style={{ transform: "scale(1.55)", transformOrigin: "50% 20%" }}
      >
        <Shot name="summitFire" at={105} len={2} />
      </AbsoluteFill>
      <Sequence from={107 * fps} durationInFrames={4 * fps}>
        <Logo />
      </Sequence>
      <Sequence from={111 * fps} durationInFrames={2 * fps}>
        <Year />
      </Sequence>
      <Caption id={27} at={4.25} end={7.5} />
      <Caption id={28} at={14.2} end={18.2} top={36} />

      <Caption id={30} at={65.1} end={68.5} />
      <Caption id={31} at={74.2} end={78.6} top={685} />
      <Caption id={32} at={81} end={83} />
      <Caption id={33} at={83} end={86} top={48} />
      <Caption id={35} at={103} end={105} />
      <Light />
      {[
        [3.8, 1356],
        [16.12, 1352],
        [16.92, 1352],
        [17.71, 1352],
        [19.25, 4],
        [23.68, 7],

        [55, 1356],
        [57, 1352],
        [59, 1352],
        [61, 1352],
        [63, 1352],
        [69.95, 1356],
        [73.2, 137],
        [74.18, 115],
        [81.16, 144],
        [98.15, 9],
        [105.15, 146],
      ].map(([at, id]) => (
        <Sequence
          key={at}
          from={Math.round(at * fps)}
          durationInFrames={Math.round(1.5 * fps)}
          name={"Game sound " + id}
        >
          <Audio
            src={local("fx" + id + ".wav")}
            volume={id === 1352 ? 0.85 : 0.34}
          />
        </Sequence>
      ))}
      <Cue id={1258} at={0} len={5} />
      <Cue id={1046} at={4.5} len={16.8} offset={5.43} />
      <Cue id={1126} at={21} len={21.3} />
      <Cue id={1127} at={42} len={23.25} />
      <Cue id={1069} at={65} len={14.15} />
      <Cue id={1119} at={79} len={22} />
      <Cue id={1124} at={103} len={7.95} />
    </AbsoluteFill>
  );
}

export function TrailerThumbnail() {
  return (
    <AbsoluteFill style={{ background: "#06101f", overflow: "hidden" }}>
      <OffthreadVideo
        src={local("eastPallet.mp4")}
        muted
        trimBefore={11}
        style={{ position: "absolute", width: 3072, left: -310, top: -36 }}
      />
      {/* Oak's overworld sheet, first west-facing pose. */}
      <div
        style={{
          position: "absolute",
          left: 1390,
          top: 424,
          width: 384,
          height: 384,
          overflow: "hidden",
        }}
      >
        <div
          style={{
            position: "absolute",
            background: "#261e28",
            opacity: 0.38,
            borderRadius: "50%",
            width: 180,
            height: 64,
            left: 102,
            top: 310,
          }}
        />
        <Img
          src={local("prof-oak.png")}
          style={{
            position: "absolute",
            width: 1536,
            height: 1536,
            top: -384,
            left: 0,
            imageRendering: "pixelated",
          }}
        />
      </div>
      <AbsoluteFill
        style={{
          background: gold,
          clipPath: "polygon(0 0,52% 0,40% 100%,0 100%)",
        }}
      />
      <AbsoluteFill
        style={{
          background: "radial-gradient(ellipse at 18% 44%,#194771,#050d1a 49%)",
          clipPath: "polygon(0 0,51.4% 0,39.4% 100%,0 100%)",
        }}
      >
        <AbsoluteFill
          style={{
            background:
              "repeating-linear-gradient(transparent 0 5px,#0002 5px 9px)",
          }}
        />
        <div
          style={{
            position: "absolute",
            left: 80,
            top: 98,
            display: "flex",
            flexDirection: "column",
            alignItems: "center",
            width: 678,
          }}
        >
          <Text id={12} h={144} />
          <Text id={13} h={304} />
          <div
            style={{ display: "flex", gap: 22, ...center, marginBottom: 30 }}
          >
            <div style={{ background: gold, width: 54, height: 7 }} />
            <Text id={59} h={144} />
            <div style={{ background: gold, width: 54, height: 7 }}></div>
          </div>
          <div style={{ display: "flex", ...center }}>
            <div
              style={{
                display: "flex",
                padding: "4px 44px",
                background: "#1173bf",
                border: "9px solid " + blue,
                transform: "skew(-10deg)",
              }}
            >
              <Text id={60} h={256} />
            </div>
          </div>
        </div>
      </AbsoluteFill>
    </AbsoluteFill>
  );
}
