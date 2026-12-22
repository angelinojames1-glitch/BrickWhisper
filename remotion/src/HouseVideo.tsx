import React from "react";
import {
  AbsoluteFill,
  Img,
  OffthreadVideo,
  Sequence,
  staticFile,
  useCurrentFrame,
  interpolate,
} from "remotion";

export type HouseProps = {
  house: string;
  title: string;
  // Nama file di remotion/public/, mis. ["scene1.mp4", ..., "scene9.mp4"].
  sceneFiles: string[];
  logoFile: string; // mis. "logo_watermark.png"
};

const FPS = 24;
const SCENE_FRAMES = 10 * FPS; // klip generate +-10 dtk
const HOOK_FRAMES = 2 * FPS;
const ENDING_FRAMES = 3 * FPS;

const Watermark: React.FC<{logoFile: string}> = ({logoFile}) => (
  <Img
    src={staticFile(logoFile)}
    style={{position: "absolute", right: 24, bottom: 24, width: 225}}
  />
);

const TitleOverlay: React.FC<{title: string}> = ({title}) => (
  <div
    style={{
      position: "absolute",
      top: 90,
      width: "100%",
      textAlign: "center",
      fontFamily: "Arial, sans-serif",
      fontWeight: 700,
      fontSize: 44,
      color: "white",
      textShadow: "0 0 6px black, 0 2px 3px black",
      padding: "0 24px",
      boxSizing: "border-box",
    }}
  >
    {title}
  </div>
);

export const EndingCard: React.FC<{title: string; house: string}> = ({
  title,
  house,
}) => {
  const frame = useCurrentFrame();
  const opacity = interpolate(frame, [0, 12], [0, 1], {
    extrapolateRight: "clamp",
  });
  return (
    <AbsoluteFill
      style={{
        backgroundColor: "#1a120b",
        justifyContent: "center",
        alignItems: "center",
        opacity,
      }}
    >
      <div
        style={{
          fontFamily: "Arial, sans-serif",
          fontWeight: 700,
          fontSize: 64,
          color: "white",
          textAlign: "center",
          padding: "0 32px",
        }}
      >
        BrickWhisper
      </div>
      <div
        style={{
          fontFamily: "Arial, sans-serif",
          fontSize: 34,
          color: "#e8dcc8",
          textAlign: "center",
          padding: "16px 32px 0",
        }}
      >
        {title || house}
      </div>
    </AbsoluteFill>
  );
};

// Komposisi penuh: hook 2 dtk (Scene 9 + judul + watermark), Scene 1-9
// (watermark di Scene 9), ending card 3 dtk. 720x1280, 24 fps, +-92,6 dtk.
// Catatan: trim 0,3 dtk kepala klip dilakukan scripts/assemble.sh; untuk
// render Remotion murni, siapkan sceneFiles yang sudah ter-trim.
export const HouseVideo: React.FC<HouseProps> = ({
  house,
  title,
  sceneFiles,
  logoFile,
}) => {
  const scene9 = sceneFiles[8] ?? sceneFiles[sceneFiles.length - 1];
  return (
    <AbsoluteFill style={{backgroundColor: "black"}}>
      <Sequence durationInFrames={HOOK_FRAMES}>
        <OffthreadVideo src={staticFile(scene9)} />
        <TitleOverlay title={title} />
        <Watermark logoFile={logoFile} />
      </Sequence>
      {sceneFiles.map((file, i) => (
        <Sequence
          key={file}
          from={HOOK_FRAMES + i * SCENE_FRAMES}
          durationInFrames={SCENE_FRAMES}
        >
          <OffthreadVideo src={staticFile(file)} />
          {i === 8 ? <Watermark logoFile={logoFile} /> : null}
        </Sequence>
      ))}
      <Sequence
        from={HOOK_FRAMES + sceneFiles.length * SCENE_FRAMES}
        durationInFrames={ENDING_FRAMES}
      >
        <EndingCard title={title} house={house} />
      </Sequence>
    </AbsoluteFill>
  );
};
