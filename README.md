# BrickWhisper — Skill Video

Paket skill produksi video **BrickWhisper**: channel ASMR LEGO rumah tradisional
(TikTok `@brickwhisper`, YouTube Shorts `@BrickWhisperBuilds`, Facebook Page
`facebook.com/BrickWhisper`). Judul video selalu bahasa Inggris; dokumentasi
skill bahasa Indonesia.

## Standar tetap (ringkas)

- Vertikal **1080×1920, 24 fps**, final **±92,6 detik**.
- **Hook 2 detik**: model jadi bergerak (dari klip Scene 9) + judul Inggris
  overlay + watermark logo. Tanpa kartu judul statis.
- **Scene 1–9** berurutan, lalu **kartu logo ending 3 detik**.
- Watermark logo resmi **150 px** lebar, kanan bawah, offset **16 px** —
  **tampil penuh dari awal sampai selesai**: hook, Scene 1–9, dan ending
  (standar James 22 Des 2026).
- Potong **0,3 detik kepala tiap klip** generate (frame pertama = poster
  storyboard, harus hilang).
- Audio: klik/snap LEGO saja. Tanpa talking, tanpa musik, tanpa subtitle.
- Verifikasi **frame saja** — audio tidak bisa didengar/dicek oleh agent,
  nyatakan apa adanya. Cacat yang melanggar standar = keputusan pemilik
  channel (terima / regenerate), jangan diam-diam diposting.

## Daftar skill

| Skill | Isi |
|---|---|
| [`skills/ai-clip-generation/`](skills/ai-clip-generation/SKILL.md) | Generate klip AI ala Muse: image-driven storyboard, template prompt, rantai snapshot, klasifikasi penolakan, alternatif provider |
| [`skills/ffmpeg-video/`](skills/ffmpeg-video/SKILL.md) | Trim, concat, hook, watermark, ending, normalisasi — perintah ffmpeg siap pakai |
| [`skills/remotion-video/`](skills/remotion-video/SKILL.md) | Komposisi Remotion vertikal, overlay judul, watermark, ending, props per rumah |
| [`skills/brickwhisper-production/`](skills/brickwhisper-production/SKILL.md) | Standar produksi tetap, storyboard sumber kebenaran, verifikasi frame |
| [`skills/brickwhisper-publishing/`](skills/brickwhisper-publishing/SKILL.md) | Jadwal TikTok/YouTube/Facebook, pola caption, cek duplikat & copyright |
| [`skills/asmr-audio/`](skills/asmr-audio/SKILL.md) | Audio klik LEGO, loudness, trim sinkron A/V |
| [`skills/thumbnail-cover/`](skills/thumbnail-cover/SKILL.md) | Cover dari frame Scene 9, judul terbaca, logo |

## Alur kerja

1. Storyboard 9 panel = sumber kebenaran model/warna/urutan scene.
2. Generate klip Scene 1–9 berantai (snapshot scene sebelumnya).
3. Rakit final: skill `ffmpeg-video` (jalur utama) atau `remotion-video`.
4. Verifikasi frame seluruh scene: skill `brickwhisper-production`.
5. Cover: skill `thumbnail-cover`.
6. Jadwalkan posting: skill `brickwhisper-publishing`.

## Catatan

- File final upload: **ultrafast crf 28** (HD 1080×1920, terukur 41,1 MB, 36,8 dtk) atau
  superfast crf 25 (±20 MB), batas 35 MB. Single-pass, jangan batch paralel.
- Jangan pernah upload file superseded yang masih mengandung kilatan
  poster/logo di transisi.
