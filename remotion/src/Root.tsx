import React from "react";
import {Composition} from "remotion";
import {EndingCard, HouseVideo, HouseProps} from "./HouseVideo";

const FPS = 24;

export const RemotionRoot: React.FC = () => (
  <>
    <Composition
      id="HouseVideo"
      component={HouseVideo}
      durationInFrames={2 * FPS + 9 * 10 * FPS + 3 * FPS}
      fps={FPS}
      width={1080}
      height={1920}
      defaultProps={
        {
          house: "Kangba",
          title: "Building a Traditional Tibetan Stone House — Kangba",
          sceneFiles: [
            "scene1.mp4",
            "scene2.mp4",
            "scene3.mp4",
            "scene4.mp4",
            "scene5.mp4",
            "scene6.mp4",
            "scene7.mp4",
            "scene8.mp4",
            "scene9.mp4",
          ],
          logoFile: "logo_watermark.png",
        } satisfies HouseProps
      }
    />
    <Composition
      id="EndingCard"
      component={EndingCard}
      durationInFrames={3 * FPS}
      fps={FPS}
      width={1080}
      height={1920}
      defaultProps={{
        house: "Kangba",
        title: "Building a Traditional Tibetan Stone House — Kangba",
      }}
    />
  </>
);
