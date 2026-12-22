# Antrean Produksi BrickWhisper

Status per 22 Des 2026. Pipeline assembly/render ada di repo ini
(`.github/workflows/render-video.yml`, `scripts/assemble.sh`, `remotion/`).
**Generate klip AI Scene 1–9 tidak bisa jalan di GitHub Actions** — itu
layanan generate eksternal yang saat ini tertahan gerbang region
(`403 video_not_available`, "Video generation isn't available in your
country or region"). Actions hanya merakit final dari klip yang sudah ada.

## Tertahan generate (gerbang region)

| Seri | Video | Status | Slot |
|---|---|---|---|
| China #46 | Kangba | Scene 1–5 bersih; Scene 6–9 belum generate (bendera doa harus polos) | TikTok 26 Des 2026 19.30 WIB, YouTube 12 Jan 2027 20.00 WIB |
| China #47 | Tulou | Final + versi hook terakit lokal; plakat kecil mirip hanzi di tiang gerbang Scene 9 — keputusan regenerate vs terima di James, belum dijadwalkan | TikTok 27 Des 2026 (ditahan), YouTube 13 Jan 2027 (ditahan) |
| Korea #48–53 | Hanok, Chogajip, Neowajip, Gulpijip, Jeju Choga, Tueokjip | Storyboard 6/6 bersih, produksi belum mulai | TikTok 28 Des 2026–2 Jan 2027 19.30 WIB, YouTube 14–19 Jan 2027 20.00 WIB |
| India #54–59 | Haveli, Nalukettu, Bhunga, Kath-Kuni, Chang Ghar, Toda Hut | Storyboard 6/6 bersih, produksi setelah Korea | TikTok 3–8 Jan 2027 19.30 WIB, YouTube 20–25 Jan 2027 20.00 WIB |

Resume Kangba: generate Scene 6 dari snapshot Scene 5
`e3ede6e4-9895-4ea2-841c-2e4d2db53319:wndwv5`, bendera kain polos
solid-color, absolutely no printing/symbols/patterns/letters. Klip lama
Scene 6–7 bercetak simbol = cacat, jangan dipakai. Tes terakhir ditolak
region 21 Des (chat + terjadwal) dan 22 Des (chat), 0 klip, tanpa retry.

Stok terjadwal: TikTok hook sampai Yaodong 25 Des 2026 (slot Kangba 26 Des
berisiko kosong bila jendela region tidak terbuka); YouTube aman sampai
Yaodong 11 Jan 2027; Facebook Reels Terem–Joglo 22–28 Des 07.00 WIB.

## Cara trigger render di GitHub Actions

1. Siapkan zip berisi `scene1.mp4`..`scene9.mp4` +
   `assets/logo_watermark.png` (+ `assets/logo.png`), upload ke URL yang
   bisa diunduh Actions — atau commit klip ke `inputs/<House>/` di repo.
2. GitHub → tab **Actions** → **Render BrickWhisper video** → **Run
   workflow**: isi `house`, `title` (Inggris), `scenes_url` (bila pakai zip).
3. Hasil: artifact `BrickWhisper-<House>-final` berisi
   `BrickWhisper_<House>_Final_Hook.mp4` (1080×1920, hook 2 dtk + Scene 1–9
   + ending 3 dtk, ±92,6 dtk). Verifikasi frame tetap wajib sebelum upload;
   audio tidak bisa diverifikasi otomatis.

Standar produksi + publishing: lihat `skills/brickwhisper-production/` dan
`skills/brickwhisper-publishing/`. Cadence: TikTok 1×/hari 19.30 WIB,
YouTube Shorts 1×/hari 20.00 WIB, Facebook Reels 1×/hari 07.00 WIB
(= 19.00 ET malam sebelumnya).

## Saran workflow Actions (file workflow tidak bisa dipush via App — edit via web)

- Cache apt ffmpeg + node_modules/Chromium (actions/cache) antar-run.
- `concurrency: render-${{ inputs.house }}` cegah run dobel rumah sama.
- Runner standar 4 core: assemble single-pass ±1 menit; Remotion ending
  `--concurrency=4`.
- Upload artifact hanya final mp4, retention 30 hari (sudah).
