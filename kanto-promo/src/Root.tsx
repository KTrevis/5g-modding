import { Shorts } from "./Shorts";
import { Composition } from "remotion";
import { Trailer, TrailerThumbnail } from "./Composition";
export const RemotionRoot = () => (
  <>
    <Composition
      id="Kanto5G"
      component={Trailer}
      width={1920}
      height={1080}
      durationInFrames={113 * 60}
      fps={60}
    />
    <Composition
      fps={30}
      durationInFrames={1}
      id="TrailerThumbnail"
      component={TrailerThumbnail}
      width={1920}
      height={1080}
    />
    <Shorts />
  </>
);
