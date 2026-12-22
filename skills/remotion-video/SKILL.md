---
name: remotion-video
description: Rakit video vertikal 1080x1920 dengan Remotion — komposisi hook + Scene 1-9 + ending card, overlay judul Inggris, watermark logo, props per rumah, render MP4. Alternatif programatik untuk jalur ffmpeg BrickWhisper.
---

# Remotion Video — Komposisi Vertikal

Jalur alternatif rakit final bila overlay/animasi teks perlu programatik.
Output sama persis standar: **1080×1920, 24 fps, hook 2 dtk + Scene 1–9 +
ending 3 dtk, ±92,6 detik**. Klip scene tetap hasil generate yang sudah
di-trim kepala 0,3 dtk (lihat skill `ffmpeg-video` langkah 1).

## Props per rumah

Satu komposisi, data per video lewat props — ganti rumah tanpa ganti kode:

```ts
export type HouseProps = {
  title: string;          // judul Inggris, mis. "Building a Traditional Tibetan Stone House — Kangba"
  scenes: string[];       // 9 path klip trimmed/scene1..9.mp4 (public/)
  logo: string;           // assets/logo_watermark.png
  endingLogo: string;     // assets/logo.png
};
```

## Komposisi

```tsx
import { AbsoluteFill, Img, Sequence, Video, staticFile, useVideoConfig } from "remotion";

const FPS = 24;
const HOOK = 2 * FPS;        // 48 frame
const SCENE = 9.7 * FPS;     // sesuaikan durasi klip trimmed aktual
const ENDING = 3 * FPS;

export const BrickWhisper: React.FC<HouseProps> = ({ title, scenes, logo, endingLogo }) => {
  const { width, height } = useVideoConfig(); // 1080 x 1920
  return (
    <AbsoluteFill style={{ backgroundColor: "#1a120b" }}>
      {/* Hook: model jadi bergerak dari Scene 9 + judul + watermark */}
      <Sequence durationInFrames={HOOK}>
        <Video src={staticFile(scenes[8])} />
        <div style={{
          position: "absolute", top: 90, width: "100%", textAlign: "center",
          fontFamily: "DejaVu Sans", fontWeight: 700, fontSize: 44, color: "#fff",
          textShadow: "0 2px 6px #000", padding: "0 32px", boxSizing: "border-box",
        }}>{title}</div>
        <Img src={staticFile(logo)} style={{
          position: "absolute", right: 16, bottom: 16, width: 150,
        }} />
      </Sequence>

      {/* Scene 1-9 berurutan; watermark hanya di Scene 9 */}
      {scenes.map((src, i) => (
        <Sequence key={src} from={HOOK + i * SCENE} durationInFrames={SCENE}>
          <Video src={staticFile(src)} />
          {i === 8 && (
            <Img src={staticFile(logo)} style={{
              position: "absolute", right: 16, bottom: 16, width: 150,
            }} />
          )}
        </Sequence>
      ))}

      {/* Ending card logo 3 detik */}
      <Sequence from={HOOK + 9 * SCENE} durationInFrames={ENDING}>
        <AbsoluteFill style={{ justifyContent: "center", alignItems: "center" }}>
          <Img src={staticFile(endingLogo)} style={{ width: 480 }} />
        </AbsoluteFill>
      </Sequence>
    </AbsoluteFill>
  );
};
```

Registrasi root:

```tsx
import { Composition } from "remotion";

export const Root: React.FC = () => (
  <Composition
    id="BrickWhisper"
    component={BrickWhisper}
    width={1080}
    height={1920}
    fps={24}
    durationInFrames={48 + 9 * Math.round(9.7 * 24) + 72}
    defaultProps={{
      title: "Building a Traditional Tibetan Stone House — Kangba",
      scenes: Array.from({ length: 9 }, (_, i) => `kangba/scene${i + 1}.mp4`),
      logo: "logo_watermark.png",
      endingLogo: "logo.png",
    }}
  />
);
```

## Render

```bash
npx remotion render BrickWhisper out/BrickWhisper_Kangba_Final_Hook.mp4 \
  --props='{"title":"Building a Traditional Tibetan Stone House — Kangba"}' \
  --codec=h264 --crf=23
```

## Aturan

- Durasi `SCENE` ambil dari durasi klip trimmed aktual (`ffprobe`), jangan
  tebak — total harus ±92,6 dtk dan audio tidak drift.
- Audio klip ikut lewat `<Video>`; jangan tambah musik/voice-over.
  Ending card senyap (atau klik LEGO terakhir), tanpa jingle.
- Judul overlay terbaca utuh di dalam frame; kepotong → kecilkan font.
- Watermark persis 150 px, kanan bawah, offset 24 px, hook + Scene 9 saja.
- Hasil render tetap lewat verifikasi frame skill `brickwhisper-production`
  sebelum dijadwalkan.

## Optimasi render

- **Render hanya overlay/ending via Remotion**, badan video via ffmpeg
  single-pass (skill ffmpeg-video §6, 4,5× lebih cepat) — Remotion full-video
  me-render ulang tiap frame klip di Chromium, jauh lebih lambat.
- `--concurrency=<core>` (mis. 4 lokal, sesuaikan runner CI); di atas jumlah
  core tidak membantu, RAM per tab Chromium besar.
- Cache: ending card render sekali, simpan file, pakai ulang semua video;
  `node_modules` + browser Chromium di-cache di CI (actions/cache).
- Props per rumah, jangan rebuild bundle per video; satu bundle, banyak render.
- `--codec=h264 --crf=23`, hindari PNG sequence; `--image-format=jpeg` untuk
  frame antara bila perlu.
- GPU/Chromium flags di mesin ber-GPU: `--gl=angle` (atau `swiftshader` di CI
  tanpa GPU); verifikasi hasil frame sama sebelum dipakai produksi.
- Ukur `time npx remotion render ...`, bandingkan concurrency 2/4/8 sekali,
  kunci angka terbaik di workflow.
